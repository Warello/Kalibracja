// KALIBRACJA — pancerz V (przygotowanie do budżetu trafień V, decyzja gracza 2026-11-26)
// Na razie tylko pomiary do logu: zrzut pancerza i wszczepów (okno CET) oraz opis każdego trafienia w V.

module Kalibracja.Damage
import Kalibracja.Core.*
import Kalibracja.Calibration.*

public abstract class KalPlayerArmor {

  // Zrzut do logu: staty obronne V i wszczepy założone na V (z ich pancerzem i HP)
  public static func Dump(player: ref<PlayerPuppet>) -> Int32 {
    let game: GameInstance = player.GetGame();
    let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(game);
    let pid: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
    let eq: ref<EquipmentSystem> = GameInstance.GetScriptableSystemsContainer(game).Get(n"EquipmentSystem") as EquipmentSystem;
    let items: array<wref<gameItemData>>;
    let data: wref<gameItemData>;
    let id: ItemID;
    let rec: ref<Item_Record>;
    let name: String;
    let n: Int32 = 0;
    KalLog.Info("PANCERZ V: Armor=" + FloatToStringPrec(stats.GetStatValue(pid, gamedataStatType.Armor), 1)
      + " ArmorEffectivenessMultiplier=" + FloatToStringPrec(stats.GetStatValue(pid, gamedataStatType.ArmorEffectivenessMultiplier), 2)
      + " skutecznosc_pkt=" + FloatToStringPrec(GameInstance.GetStatsDataSystem(game).GetArmorEffectivenessValue(true), 4)
      + " Health=" + FloatToStringPrec(stats.GetStatValue(pid, gamedataStatType.Health), 0)
      + " HP_teraz=" + FloatToStringPrec(GameInstance.GetStatPoolsSystem(game).GetStatPoolValue(pid, gamedataStatPoolType.Health, false), 0));
    if !GameInstance.GetTransactionSystem(game).GetItemList(player, items) {
      return 0;
    }
    for d in items {
      data = d;
      if IsDefined(data) {
        id = data.GetID();
        if RPGManager.IsItemCyberware(id) && IsDefined(eq) && eq.IsEquipped(player, id) {
          rec = TweakDBInterface.GetItemRecord(ItemID.GetTDBID(id));
          name = IsDefined(rec) ? GetLocalizedTextByKey(rec.DisplayName()) : "";
          KalLog.Info("PANCERZ V wszczep: " + name + " | " + TDBID.ToStringDEBUG(ItemID.GetTDBID(id))
            + " | typ=" + EnumValueToString("gamedataItemType", Cast<Int64>(EnumInt(RPGManager.GetItemType(id))))
            + " | Armor=" + FloatToStringPrec(data.GetStatValueByType(gamedataStatType.Armor), 1)
            + " | Health=" + FloatToStringPrec(data.GetStatValueByType(gamedataStatType.Health), 1));
          n += 1;
        }
      }
    }
    KalLog.Info("PANCERZ V: wszczepow=" + ToString(n));
    return n;
  }

  // Klasa pancerza V z sumy punktów pancerza (tułów; kończyny o 1 niżej, głowa A0)
  public static func ArmorClass(player: ref<PlayerPuppet>) -> Int32 {
    let pts: Float = GameInstance.GetStatsSystem(player.GetGame()).GetStatValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatType.Armor);
    if pts >= KalConfig.PlayerArmorA3() { return 3; }
    if pts >= KalConfig.PlayerArmorA2() { return 2; }
    if pts >= KalConfig.PlayerArmorA1() { return 1; }
    return 0;
  }

  // Trafienie w V: losuje strefę, liczy P kontra A i zapisuje udział maks. HP (ustawia go ProcessOneShotProtection).
  // Zwraca opis do logu albo "" gdy trafienie zostaje vanilla.
  public static func Prepare(hitEvent: ref<gameHitEvent>, player: ref<PlayerPuppet>, weapon: ref<WeaponObject>, p: Int32) -> String {
    let attackData: ref<AttackData> = hitEvent.attackData;
    let roll: Float;
    let zone: String;
    let a: Int32;
    let mult: Float;
    let outcome: KalOutcome;
    if !KalConfig.PlayerHitBudgetEnabled() || !IsDefined(weapon) || p <= 0 {
      return "";
    }
    if !AttackData.IsRangedOrDirectOrThrown(attackData.GetAttackType()) || AttackData.IsAreaOfEffect(attackData.GetAttackType()) {
      return "";
    }
    if Equals(KalWeapons.ClassOf(weapon), KalWeaponClass.None) {
      return "";   // broń biała, rzucana, cyberware — vanilla
    }
    a = KalPlayerArmor.ArmorClass(player);
    roll = RandF();
    if roll < KalConfig.PlayerHeadChance() {
      zone = "glowa";
      a = 0;
      mult = KalConfig.PlayerHeadMult();
    } else {
      if roll < KalConfig.PlayerHeadChance() + KalConfig.PlayerLimbChance() {
        zone = "konczyna";
        a = Max(0, a - 1);
        mult = KalConfig.PlayerLimbMult();
      } else {
        zone = "tulow";
        mult = 1.0;
      }
    }
    outcome = KalPenetration.Outcome(p, a);
    switch outcome {
      case KalOutcome.Reduced: mult *= KalConfig.ToughReducedMult(); break;
      case KalOutcome.Blocked: mult *= KalConfig.ToughBlockedMult(); break;
      default: break;
    }
    player.kalBudgetShare = KalTough.Weight(weapon) * mult / MaxF(1.0, KalConfig.BudgetPlayer());
    return " | BUDZET V: " + zone + " P" + ToString(p) + " vs A" + ToString(a)
      + " => " + (Equals(outcome, KalOutcome.Full) ? "PRZEBIL" : (Equals(outcome, KalOutcome.Reduced) ? "CZESCIOWO" : "ZATRZYMANY"))
      + " x" + FloatToStringPrec(mult, 2) + " -> " + FloatToStringPrec(player.kalBudgetShare * 100.0, 1) + "%HP";
  }

  // Każde trafienie w V: kto, czym (P), czy gra podała kształt/strefę, obrażenia i HP; przy pociskach — budżet trafień V
  public static func LogHit(hitEvent: ref<gameHitEvent>) -> Void {
    let player: ref<PlayerPuppet> = hitEvent.target as PlayerPuppet;
    let attackData: ref<AttackData> = hitEvent.attackData;
    let src: ref<GameObject>;
    let weapon: ref<WeaponObject>;
    let shapes: array<HitShapeData> = hitEvent.hitRepresentationResult.hitShapes;
    let userData: ref<HitShapeUserDataBase>;
    let where: String = "BRAK";
    let srcName: String = "?";
    let budget: String;
    let p: Int32 = -1;
    let dist: Float = 0.0;
    if !IsDefined(player) || !IsDefined(attackData) || hitEvent.projectionPipeline {
      return;
    }
    player.kalBudgetShare = 0.0;
    src = attackData.GetInstigator();
    if IsDefined(src) && src.IsPlayer() {
      return;
    }
    if IsDefined(src) && IsDefined(src as ScriptedPuppet) {
      srcName = TDBID.ToStringDEBUG((src as ScriptedPuppet).GetRecordID());
      dist = Vector4.Distance(src.GetWorldPosition(), player.GetWorldPosition());
    }
    weapon = attackData.GetWeapon();
    if IsDefined(weapon) {
      p = KalWeapons.Penetration(weapon, attackData, dist);
    }
    if ArraySize(shapes) > 0 {
      userData = DamageSystemHelper.GetHitShapeUserDataBase(shapes[0]);
      where = NameToString(shapes[0].hitShapeName);
      if IsDefined(userData) {
        where = KalHit.ZoneStr(HitShapeUserDataBase.GetHitReactionZone(userData)) + "/" + where
          + " typ=" + EnumValueToString("EHitShapeType", Cast<Int64>(EnumInt(userData.m_hitShapeType)));
      }
    }
    budget = KalPlayerArmor.Prepare(hitEvent, player, weapon, p);
    if !KalConfig.Debug() {
      return;
    }
    KalLog.Info("TRAFIONO V od=" + srcName
      + " atak=" + EnumValueToString("gamedataAttackType", Cast<Int64>(EnumInt(attackData.GetAttackType())))
      + " bron=" + (IsDefined(weapon) ? EnumValueToString("gamedataItemType", Cast<Int64>(EnumInt(RPGManager.GetItemType(weapon.GetItemID())))) : "brak")
      + " P" + ToString(p)
      + " ksztalty=" + ToString(ArraySize(shapes)) + " strefa=" + where
      + " dmg=" + FloatToStringPrec(hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health), 1)
      + " hp=" + FloatToStringPrec(GameInstance.GetStatPoolsSystem(player.GetGame()).GetStatPoolValue(Cast<StatsObjectID>(player.GetEntityID()), gamedataStatPoolType.Health, false), 0)
      + " dyst=" + FloatToStringPrec(dist, 1)
      + budget);
  }
}

@addField(PlayerPuppet)
public let kalBudgetShare: Float;
