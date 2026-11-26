// KALIBRACJA — perki według decyzji z przeglądu (faza 3, część 2).
//
// Jak to działa:
// - Gra nakłada efekt perka pakietem (GameplayLogicPackage) w PlayerDevelopmentData.ActivateNewPerk — przy zakupie
//   i przy każdym wczytaniu save'a. Dla perków objętych regułami (wszystkie 194) mod tę aktywację pomija
//   i sam nakłada pakiety według KalPerks.DesiredLevel: 0 = perk nie działa, max = działa w pełni.
// - IsNewPerkBought (którym skrypty gry sprawdzają perki) zwraca ten sam poziom, więc perk "kupiony" w save,
//   a zablokowany, nie działa nigdzie; nadany działa wszędzie.
// - Nic nie trafia do save'a: pakiety żyją tylko w bieżącej sesji. Po usunięciu moda gra wraca do kupionych perków.

module Kalibracja.Progression
import Kalibracja.Core.*
import Kalibracja.Calibration.*

public abstract class KalPerks {

  public static func MaxLevel(t: gamedataNewPerkType) -> Int32 {
    let rec: ref<NewPerk_Record> = RPGManager.GetNewPerkRecord(t);
    return IsDefined(rec) ? rec.GetLevelsCount() : 0;
  }

  public static func IsManaged(t: gamedataNewPerkType) -> Bool {
    return KalConfig.PerkRulesEnabled() && NotEquals(KalPerkRules.Rule(t), KalPerkRule.Unmanaged);
  }

  // Docelowy poziom perka według reguł; -1 = perk poza regułami (zachowanie vanilla)
  public static func DesiredLevel(game: GameInstance, t: gamedataNewPerkType) -> Int32 {
    let sys: ref<KalibracjaSystem>;
    if !KalConfig.PerkRulesEnabled() {
      return -1;
    }
    switch KalPerkRules.Rule(t) {
      case KalPerkRule.Block:
        return 0;
      case KalPerkRule.Grant:
      case KalPerkRule.GrantTemp:
        return KalPerks.MaxLevel(t);
      case KalPerkRule.GrantRelic:
        return GetFact(game, n"ep1_tree_unlocked") > 0 ? KalPerks.MaxLevel(t) : 0;
      case KalPerkRule.Bp:
        sys = KalibracjaSystem.Get(game);
        if !IsDefined(sys) {
          return 0;
        }
        return KalPerkRules.BpValue(t, sys) >= KalPerkRules.BpThreshold(t) ? KalPerks.MaxLevel(t) : 0;
    }
    return -1;
  }

  public static func Pct(v: Float) -> String {
    return IntToString(RoundF(ClampF(v, 0.0, 2.0) * 100.0)) + "%";
  }

  // Tekst do dymka perka: jak perk działa w modzie i co go odblokowuje. Pusty = perk poza regułami.
  public static func UnlockInfo(game: GameInstance, t: gamedataNewPerkType) -> String {
    let sys: ref<KalibracjaSystem>;
    let note: String = KalPerkRules.Note(t);
    let v: Float;
    let th: Float;
    if !KalConfig.PerkRulesEnabled() {
      return "";
    }
    switch KalPerkRules.Rule(t) {
      case KalPerkRule.Block:
        return "KALIBRACJA: perk wyłączony — nie działa, nawet kupiony.\n" + note;
      case KalPerkRule.Grant:
        return "KALIBRACJA: działa zawsze, bez punktów.\n" + note;
      case KalPerkRule.GrantTemp:
        return "KALIBRACJA: na razie działa zawsze. Docelowo odblokuje go: " + KalPerkRules.TempTrack(t) + ".";
      case KalPerkRule.GrantRelic:
        return GetFact(game, n"ep1_tree_unlocked") > 0
          ? "KALIBRACJA: działa — drzewo Reliktu odblokowane w fabule."
          : "KALIBRACJA: zadziała po odblokowaniu drzewa Reliktu w fabule Widma Wolności.";
      case KalPerkRule.Bp:
        sys = KalibracjaSystem.Get(game);
        th = KalPerkRules.BpThreshold(t);
        v = IsDefined(sys) ? KalPerkRules.BpValue(t, sys) : 0.0;
        if v >= th {
          return "KALIBRACJA: odblokowany — " + KalPerkRules.BpTrack(t) + " osiągnęła " + KalPerks.Pct(th) + ".";
        }
        return "KALIBRACJA: odblokuje " + KalPerkRules.BpTrack(t) + " przy " + KalPerks.Pct(th) + " (teraz " + KalPerks.Pct(v) + ").";
    }
    return "";
  }

  public static func Package(t: gamedataNewPerkType, level: Int32) -> TweakDBID {
    let rec: ref<NewPerk_Record> = RPGManager.GetNewPerkRecord(t);
    let pkg: wref<GameplayLogicPackage_Record>;
    if !IsDefined(rec) || level < 0 || level >= rec.GetLevelsCount() {
      return TDBID.None();
    }
    pkg = rec.GetLevelsItem(level).DataPackage();
    return IsDefined(pkg) ? pkg.GetID() : TDBID.None();
  }

  public static func Name(t: gamedataNewPerkType) -> String {
    let rec: ref<NewPerk_Record> = RPGManager.GetNewPerkRecord(t);
    return IsDefined(rec) ? GetLocalizedText(rec.Loc_name_key()) : EnumValueToString("gamedataNewPerkType", Cast<Int64>(EnumInt(t)));
  }

  // Doprowadza nałożone pakiety do stanu docelowego. Wywoływane po wejściu do gry, co kilka zdarzeń kalibracji
  // i po zmianie suwaka debug. Pierwsze wywołanie w sesji nie pokazuje komunikatów (to tylko odtworzenie stanu).
  public static func Refresh(player: ref<PlayerPuppet>) -> Void {
    let game: GameInstance;
    let glps: ref<GameplayLogicPackageSystem>;
    let sys: ref<KalibracjaSystem>;
    let n: Int32 = EnumInt(gamedataNewPerkType.Count);
    let i: Int32 = 0;
    let t: gamedataNewPerkType;
    let want: Int32;
    let cur: Int32;
    let pkg: TweakDBID;
    let added: Int32 = 0;
    let removed: Int32 = 0;
    let unlocked: array<String>;
    let msg: String;
    if !IsDefined(player) || !KalConfig.PerkRulesEnabled() {
      return;
    }
    game = player.GetGame();
    glps = GameInstance.GetGameplayLogicPackageSystem(game);
    sys = KalibracjaSystem.Get(game);
    if ArraySize(player.kalPerkLevels) < n {
      ArrayResize(player.kalPerkLevels, n);
    }
    while i < n {
      t = IntEnum<gamedataNewPerkType>(i);
      want = KalPerks.DesiredLevel(game, t);
      if want >= 0 {
        cur = player.kalPerkLevels[i];
        while cur < want {
          pkg = KalPerks.Package(t, cur);
          if TDBID.IsValid(pkg) {
            glps.ApplyPackage(player, player, pkg);
          }
          cur += 1;
          added += 1;
        }
        while cur > want {
          cur -= 1;
          pkg = KalPerks.Package(t, cur);
          if TDBID.IsValid(pkg) {
            glps.RemovePackage(player, pkg);
          }
          removed += 1;
        }
        if player.kalPerksReady && player.kalPerkLevels[i] == 0 && cur > 0 {
          ArrayPush(unlocked, KalPerks.Name(t));
        }
        player.kalPerkLevels[i] = cur;
      }
      i += 1;
    }
    // jeden komunikat zbiorczy zamiast serii (np. po przesunięciu suwaka debug)
    if ArraySize(unlocked) > 0 && IsDefined(sys) {
      if ArraySize(unlocked) == 1 {
        sys.Notify("Kiroshi: nowa umiejętność — " + unlocked[0]);
      } else {
        msg = unlocked[0] + ", " + unlocked[1];
        if ArraySize(unlocked) > 2 {
          msg += " i jeszcze " + ToString(ArraySize(unlocked) - 2);
        }
        sys.Notify("Kiroshi: nowe umiejętności — " + msg);
      }
    }
    if !player.kalPerksReady || added > 0 || removed > 0 {
      KalLog.Info("PERKI: odświeżenie (pierwsze=" + ToString(!player.kalPerksReady) + ") nałożono poziomów=" + ToString(added) + " zdjęto=" + ToString(removed));
    }
    player.kalPerksReady = true;
  }

  public static func Schedule(player: ref<PlayerPuppet>, delay: Float) -> Void {
    let cb: ref<KalPerkRefreshCallback>;
    if !IsDefined(player) {
      return;
    }
    cb = new KalPerkRefreshCallback();
    cb.player = player;
    GameInstance.GetDelaySystem(player.GetGame()).DelayCallback(cb, delay, false);
  }

  public static func RefreshLocal(game: GameInstance) -> Void {
    let player: ref<PlayerPuppet> = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
    KalPerks.Refresh(player);
  }
}

public class KalPerkRefreshCallback extends DelayCallback {
  public let player: wref<PlayerPuppet>;

  public func Call() -> Void {
    KalPerks.Refresh(this.player);
  }
}

// Poziomy pakietów nałożonych przez mod w tej sesji (indeks = gamedataNewPerkType). Nowy obiekt gracza
// po wczytaniu zaczyna od zera — tak samo jak pakiety w systemie gry.
@addField(PlayerPuppet)
public let kalPerkLevels: array<Int32>;

@addField(PlayerPuppet)
public let kalPerksReady: Bool;

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  if KalConfig.PerkRulesEnabled() && !this.IsReplacer() {
    KalPerks.Schedule(this, 1.0);
  }
  return result;
}

// ---------- system perków gry ----------

@wrapMethod(PlayerDevelopmentData)
private final const func ActivateNewPerk(perkType: gamedataNewPerkType, perkLevel: Int32) -> Void {
  if KalPerks.IsManaged(perkType) {
    return;   // pakiety tego perka nakłada KalPerks.Refresh
  }
  wrappedMethod(perkType, perkLevel);
}

@wrapMethod(PlayerDevelopmentData)
private final const func DeactivateNewPerk(perkType: gamedataNewPerkType, perkLevel: Int32) -> Void {
  if KalPerks.IsManaged(perkType) {
    return;
  }
  wrappedMethod(perkType, perkLevel);
}

// Kupowanie perków objętych regułami nic by nie dało (poziom wyznacza mod), a zabrałoby punkt — blokujemy.
// Ekran perków pokazuje stan według reguł: nadane jako wykupione, zablokowane jako niewykupione.
@wrapMethod(PlayerDevelopmentData)
public final func BuyNewPerk(perkType: gamedataNewPerkType, opt forceBuy: Bool) -> Bool {
  if KalPerks.IsManaged(perkType) {
    return false;
  }
  return wrappedMethod(perkType, forceBuy);
}

// Sprzedaż ("Zwróć") perka z reguł oddałaby punkt, a perk i tak działałby dalej — blokujemy.
// ForceSellNewPerk (respec, skrypty fabularne) zostaje bez zmian.
@wrapMethod(PlayerDevelopmentData)
public final func SellNewPerk(perkType: gamedataNewPerkType, out perkLevelSold: Int32) -> Bool {
  if KalPerks.IsManaged(perkType) {
    perkLevelSold = 0;
    return false;
  }
  return wrappedMethod(perkType, perkLevelSold);
}

@wrapMethod(PlayerDevelopmentData)
public final const func IsNewPerkBought(perkType: gamedataNewPerkType) -> Int32 {
  let want: Int32;
  if IsDefined(this.m_owner) && KalPerks.IsManaged(perkType) {
    want = KalPerks.DesiredLevel(this.m_owner.GetGame(), perkType);
    if want >= 0 {
      return want;
    }
  }
  return wrappedMethod(perkType);
}
