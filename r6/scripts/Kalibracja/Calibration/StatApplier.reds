// KALIBRACJA — nakładanie efektów kalibracji na trzymaną broń (rozrzut, odrzut, sway, ADS, przeładowanie, dobycie).
// Wzorowane na vanilla PlayerWeaponHandlingModifiers: mnożniki (gameStatModifierType.Multiplier)
// dodawane bezpośrednio do statystyk obiektu broni. Nic nie jest zapisywane w save.

module Kalibracja.Calibration
import Kalibracja.Core.*

public enum KalStatGroup {
  Spread = 0,
  Recoil = 1,
  Sway = 2,
  Ads = 3,
  Reload = 4,
  Equip = 5
}

// Zestaw modyfikatorów dla jednego slotu (prawa / lewa ręka — dual-wield z 2.5)
public class KalSlotModifiers extends IScriptable {
  public let mods: array<ref<gameConstantStatModifierData>>;
  public let groups: array<KalStatGroup>;
  public let target: StatsObjectID;     // statystyki przedmiotu (gameItemData) — trwałe, niezależne od obiektu broni w ręce
  public let entityTarget: StatsObjectID;
  public let hasTarget: Bool;

  private func Add(stat: gamedataStatType, g: KalStatGroup) -> Void {
    ArrayPush(this.mods, RPGManager.CreateStatModifier(stat, gameStatModifierType.Multiplier, 1.0) as gameConstantStatModifierData);
    ArrayPush(this.groups, g);
  }

  // Zawsze nowe obiekty modyfikatorów na każde nałożenie (2026-11-26: współdzielone obiekty przenoszone między broniami
  // nie dawały się zdjąć i mnożnik nakładał się przy każdej zmianie broni — przeładowanie 1,42 s -> 1,13 -> 0,64 -> 0,51 -> 0,41).
  public static func Create() -> ref<KalSlotModifiers> {
    let s: ref<KalSlotModifiers> = new KalSlotModifiers();
    s.Add(gamedataStatType.SpreadDefaultX, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadDefaultY, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadAdsDefaultX, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadAdsDefaultY, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadMaxX, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadMaxY, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadAdsMaxX, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadAdsMaxY, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadChangePerShot, KalStatGroup.Spread);
    s.Add(gamedataStatType.SpreadAdsChangePerShot, KalStatGroup.Spread);
    s.Add(gamedataStatType.RecoilKickMin, KalStatGroup.Recoil);
    s.Add(gamedataStatType.RecoilKickMax, KalStatGroup.Recoil);
    s.Add(gamedataStatType.RecoilKickMinADS, KalStatGroup.Recoil);
    s.Add(gamedataStatType.RecoilKickMaxADS, KalStatGroup.Recoil);
    s.Add(gamedataStatType.SwaySideMaximumAngleDistance, KalStatGroup.Sway);
    s.Add(gamedataStatType.SwaySideMinimumAngleDistance, KalStatGroup.Sway);
    s.Add(gamedataStatType.AimInTime, KalStatGroup.Ads);
    s.Add(gamedataStatType.ReloadTime, KalStatGroup.Reload);
    s.Add(gamedataStatType.EmptyReloadTime, KalStatGroup.Reload);
    s.Add(gamedataStatType.EquipDuration, KalStatGroup.Equip);
    return s;
  }

  public func Remove(stats: ref<StatsSystem>) -> Void {
    let i: Int32 = 0;
    if !this.hasTarget {
      return;
    }
    while i < ArraySize(this.mods) {
      stats.RemoveModifier(this.target, this.mods[i]);
      stats.RemoveModifier(this.entityTarget, this.mods[i]);   // na wypadek, gdyby to był inny obiekt statystyk
      i += 1;
    }
    this.hasTarget = false;
  }

  public func Apply(stats: ref<StatsSystem>, player: ref<PlayerPuppet>, weapon: ref<WeaponObject>, c: Float) -> Void {
    let i: Int32 = 0;
    let data: wref<gameItemData> = GameInstance.GetTransactionSystem(player.GetGame()).GetItemData(player, weapon.GetItemID());
    this.entityTarget = Cast<StatsObjectID>(weapon.GetEntityID());
    this.target = IsDefined(data) ? data.GetStatsObjectID() : this.entityTarget;
    while i < ArraySize(this.mods) {
      this.mods[i].value = KalSlotModifiers.ValueFor(this.groups[i], c);
      stats.AddModifier(this.target, this.mods[i]);
      i += 1;
    }
    this.hasTarget = true;
  }

  public static func ValueFor(g: KalStatGroup, c: Float) -> Float {
    switch g {
      case KalStatGroup.Spread: return KalMath.EffectCurve(KalConfig.SpreadAt0(), KalConfig.SpreadAt1(), c);
      case KalStatGroup.Recoil: return KalMath.EffectCurve(KalConfig.RecoilAt0(), KalConfig.RecoilAt1(), c);
      case KalStatGroup.Sway: return KalMath.EffectCurve(KalConfig.SwayAt0(), KalConfig.SwayAt1(), c);
      case KalStatGroup.Ads: return KalMath.EffectCurve(KalConfig.AdsAt0(), KalConfig.AdsAt1(), c);
      case KalStatGroup.Reload: return KalMath.EffectCurve(KalConfig.ReloadAt0(), KalConfig.ReloadAt1(), c);
      case KalStatGroup.Equip: return KalMath.EffectCurve(KalConfig.EquipAt0(), KalConfig.EquipAt1(), c);
      default: return 1.0;
    }
  }
}

public class KalStatApplier extends IScriptable {
  private let m_sets: array<ref<KalSlotModifiers>>;   // wszystko, co mod nałożył — zdejmowane w całości przy każdym odświeżeniu

  public static func Create() -> ref<KalStatApplier> {
    return new KalStatApplier();
  }

  // Nakłada (lub zdejmuje) mnożniki na bronie w obu rękach zgodnie z aktualną kalibracją.
  public func Refresh(player: ref<PlayerPuppet>) -> Void {
    let game: GameInstance = player.GetGame();
    let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(game);
    let sys: ref<KalibracjaSystem> = KalibracjaSystem.Get(game);
    if !IsDefined(sys) {
      return;
    }
    for s in this.m_sets {
      s.Remove(stats);
    }
    ArrayClear(this.m_sets);
    this.RefreshSlot(player, stats, sys, t"AttachmentSlots.WeaponRight");
    this.RefreshSlot(player, stats, sys, t"AttachmentSlots.WeaponLeft");
  }

  private func RefreshSlot(player: ref<PlayerPuppet>, stats: ref<StatsSystem>, sys: ref<KalibracjaSystem>, slot: TweakDBID) -> Void {
    let weapon: ref<WeaponObject> = GameInstance.GetTransactionSystem(player.GetGame()).GetItemInSlot(player, slot) as WeaponObject;
    let cls: KalWeaponClass = KalWeapons.ClassOf(weapon);
    let set: ref<KalSlotModifiers>;
    let c: Float;
    if !KalConfig.CalibrationEnabled() || !IsDefined(weapon) || Equals(cls, KalWeaponClass.None) {
      return;
    }
    c = sys.GetEffective(cls);
    set = KalSlotModifiers.Create();
    set.Apply(stats, player, weapon, c);
    ArrayPush(this.m_sets, set);
    sys.MarkApplied(cls);
    KalLog.Info("Kalibracja: mnozniki na " + TDBID.ToStringDEBUG(ItemID.GetTDBID(weapon.GetItemID()))
      + " klasa=" + KalWeapons.ClassName(cls) + " c_eff=" + FloatToStringPrec(c, 4)
      + " rozrzut x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Spread, c), 3)
      + " odrzut x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Recoil, c), 3)
      + " sway x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Sway, c), 3)
      + " przeladowanie=" + FloatToStringPrec(stats.GetStatValue(Cast<StatsObjectID>(weapon.GetEntityID()), gamedataStatType.ReloadTime), 2) + "s"
      + " pusty=" + FloatToStringPrec(stats.GetStatValue(Cast<StatsObjectID>(weapon.GetEntityID()), gamedataStatType.EmptyReloadTime), 2) + "s");
  }
}

public class KalRefreshCallback extends DelayCallback {
  public let player: wref<PlayerPuppet>;

  public func Call() -> Void {
    let p: ref<PlayerPuppet> = this.player;
    if IsDefined(p) {
      KalPlayer.Applier(p).Refresh(p);
    }
  }
}

@addField(PlayerPuppet)
public let kalApplier: ref<KalStatApplier>;

public abstract class KalPlayer {
  public static func Applier(player: ref<PlayerPuppet>) -> ref<KalStatApplier> {
    if !IsDefined(player.kalApplier) {
      player.kalApplier = KalStatApplier.Create();
    }
    return player.kalApplier;
  }

  public static func ScheduleRefresh(player: ref<PlayerPuppet>, delay: Float) -> Void {
    let cb: ref<KalRefreshCallback> = new KalRefreshCallback();
    cb.player = player;
    GameInstance.GetDelaySystem(player.GetGame()).DelayCallback(cb, delay, false);
  }
}

// Zmiana broni w ręce -> odśwież mnożniki (z małym opóźnieniem, aż obiekt broni się pojawi)
@wrapMethod(PlayerPuppet)
protected cb func OnItemAddedToSlot(evt: ref<ItemAddedToSlot>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  let slot: TweakDBID = evt.GetSlotID();
  if slot == t"AttachmentSlots.WeaponRight" || slot == t"AttachmentSlots.WeaponLeft" {
    KalPlayer.ScheduleRefresh(this, 0.2);
  }
  return result;
}

@wrapMethod(PlayerPuppet)
protected cb func OnItemRemovedFromSlot(evt: ref<ItemRemovedFromSlot>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  let slot: TweakDBID = evt.GetSlotID();
  if slot == t"AttachmentSlots.WeaponRight" || slot == t"AttachmentSlots.WeaponLeft" {
    KalPlayer.ScheduleRefresh(this, 0.2);
  }
  return result;
}
