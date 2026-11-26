// KALIBRACJA — przechwycenie trafienia: model stref + penetracja (P vs A) + naliczanie kalibracji.
// Punkt zaczepienia: DamageSystem.ProcessLocalizedDamage (PreProcess, przed ProcessInstantKill),
// zweryfikowany w fazie 0 (S1). Śmierć przez hitFlag.Kill zachowuje atrybucję, animacje i nietykalność questową.

module Kalibracja.Damage
import Kalibracja.Core.*
import Kalibracja.Calibration.*
import Kalibracja.Milestones.*

public enum KalOutcome {
  Full = 0,      // P > A
  Reduced = 1,   // P = A
  Blocked = 2    // P < A
}

public abstract class KalPenetration {

  // Klasa pancerza A w trafionym miejscu (0–4). -1 = brak danych.
  public static func ArmorClass(npc: ref<NPCPuppet>, userData: ref<HitShapeUserDataBase>) -> Int32 {
    let a: Int32;
    let rarity: gamedataNPCRarity;
    switch userData.m_hitShapeType {
      case EHitShapeType.Flesh: a = 0; break;
      case EHitShapeType.Armor: a = 1; break;
      case EHitShapeType.Cyberware: a = 2; break;
      case EHitShapeType.Metal: a = 3; break;
      default: return -1;
    }
    if Equals(userData.m_hitShapeType, EHitShapeType.Armor) {
      rarity = npc.GetNPCRarity();
      if Equals(rarity, gamedataNPCRarity.Elite) || Equals(rarity, gamedataNPCRarity.Officer) || Equals(rarity, gamedataNPCRarity.MaxTac) {
        a = 2;
      }
    }
    if userData.m_isProtectionLayer {
      a += 1;
    }
    return Min(a, 4);
  }

  public static func Outcome(p: Int32, a: Int32) -> KalOutcome {
    if p > a { return KalOutcome.Full; }
    if p == a { return KalOutcome.Reduced; }
    return KalOutcome.Blocked;
  }
}

// Faza 6: bossowie (rzadkość Boss — też cyberpsycho) i maszyny (mechy, drony, androidy).
public abstract class KalTough {
  public static func Is(npc: ref<NPCPuppet>) -> Bool = npc.IsBoss() || npc.IsMechanical()

  public static func ZoneMult(z: EHitReactionZone) -> Float {
    if Equals(z, EHitReactionZone.Head) { return KalConfig.ToughHeadMult(); }
    if Equals(z, EHitReactionZone.ChestLeft) { return KalConfig.ToughHeartMult(); }
    if KalHit.IsTorso(z) { return KalConfig.ToughTorsoMult(); }
    return KalConfig.ToughLimbMult();
  }

  // Budżet trafień: ile pełnych trafień z karabinu w tułów wytrzymuje cel
  public static func Budget(npc: ref<NPCPuppet>) -> Float {
    if npc.IsBoss() { return KalConfig.BudgetBoss(); }
    if npc.IsMech() { return KalConfig.BudgetMech(); }
    if npc.IsDrone() { return KalConfig.BudgetDrone(); }
    return KalConfig.BudgetAndroid();
  }

  // Waga jednego pocisku (strzelba: strzał dzielony na śruty)
  public static func Weight(weapon: ref<WeaponObject>) -> Float {
    let w: Float;
    let pellets: Float;
    switch RPGManager.GetItemType(weapon.GetItemID()) {
      case gamedataItemType.Wea_SubmachineGun: w = KalConfig.WeightSmg(); break;
      case gamedataItemType.Wea_LightMachineGun:
      case gamedataItemType.Wea_HeavyMachineGun: w = KalConfig.WeightHeavy(); break;
      case gamedataItemType.Wea_Handgun:
      case gamedataItemType.Wea_Revolver: w = KalConfig.WeightPistol(); break;
      case gamedataItemType.Wea_PrecisionRifle: w = KalConfig.WeightPrecision(); break;
      case gamedataItemType.Wea_SniperRifle: w = KalConfig.WeightSniper(); break;
      case gamedataItemType.Wea_Shotgun:
      case gamedataItemType.Wea_ShotgunDual: w = KalConfig.WeightShotgun(); break;
      default: w = KalConfig.WeightRifle();
    }
    pellets = GameInstance.GetStatsSystem(weapon.GetGame()).GetStatValue(Cast<StatsObjectID>(weapon.GetEntityID()), gamedataStatType.ProjectilesPerShot);
    if pellets > 1.0 {
      w /= pellets;
    }
    return w;
  }
}

// Budżet trafień — ostatni etap przed zadaniem obrażeń (po pancerzu, odpornościach i skalowaniu poziomu gry):
// obrażenia trafienia = maks. HP × udział zapisany w KalHit.Process. Ukryty poziom gry przestaje mieć znaczenie.
@wrapMethod(DamageSystem)
private final func ProcessOneShotProtection(hitEvent: ref<gameHitEvent>) -> Void {
  let npc: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
  let player: ref<PlayerPuppet> = hitEvent.target as PlayerPuppet;
  let share: Float = 0.0;
  let total: Float;
  let want: Float;
  wrappedMethod(hitEvent);
  if hitEvent.projectionPipeline {
    return;
  }
  if IsDefined(npc) {
    share = npc.kalBudgetShare;
    npc.kalBudgetShare = 0.0;
  } else {
    if IsDefined(player) {
      share = player.kalBudgetShare;   // budżet trafień V (Damage\PlayerArmor.reds)
      player.kalBudgetShare = 0.0;
    }
  }
  // efekty (krwawienie, ogień, prąd, trucizna) na bossach i maszynach też z budżetu (decyzja gracza 2026-11-26:
  // przy kalibracji 1,0 umiejętności dokładały Royce'owi i Odzie ok. 30% HP poza budżetem)
  if share <= 0.0 && IsDefined(npc) && KalConfig.ToughHitBudgetEnabled() && KalTough.Is(npc) && AttackData.IsDoT(hitEvent.attackData) {
    share = KalConfig.ToughDotWeight() / MaxF(1.0, KalTough.Budget(npc));
    KalToughDot.Note(npc, hitEvent, share);
  }
  if share <= 0.0 {
    return;
  }
  total = hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health);
  want = GameInstance.GetStatsSystem(hitEvent.target.GetGame()).GetStatValue(Cast<StatsObjectID>(hitEvent.target.GetEntityID()), gamedataStatType.Health) * share;
  if total > 0.0 && want > 0.0 {
    hitEvent.attackComputed.MultAttackValue(want / total);
  }
}

@addField(NPCPuppet)
public let kalBudgetShare: Float;

public abstract class KalHit {

  public static func ZoneStr(z: EHitReactionZone) -> String =
    EnumValueToString("EHitReactionZone", Cast<Int64>(EnumInt(z)))

  public static func IsTorso(z: EHitReactionZone) -> Bool =
    Equals(z, EHitReactionZone.ChestLeft) || Equals(z, EHitReactionZone.ChestRight) || Equals(z, EHitReactionZone.Abdomen)

  public static func IsLeg(z: EHitReactionZone) -> Bool =
    Equals(z, EHitReactionZone.LegLeft) || Equals(z, EHitReactionZone.LegRight)

  public static func IsArm(z: EHitReactionZone) -> Bool =
    Equals(z, EHitReactionZone.ArmLeft) || Equals(z, EHitReactionZone.ArmRight)
    || Equals(z, EHitReactionZone.HandLeft) || Equals(z, EHitReactionZone.HandRight)

  public static func DistanceMult(d: Float) -> Float {
    if d > 50.0 { return 1.6; }
    if d > 25.0 { return 1.3; }
    return 1.0;
  }

  // Główna logika. Zwraca opis do logu.
  public static func Process(hitEvent: ref<gameHitEvent>) -> Void {
    let attackData: ref<AttackData> = hitEvent.attackData;
    let player: ref<PlayerPuppet> = attackData.GetInstigator() as PlayerPuppet;
    let npc: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
    let weapon: ref<WeaponObject> = attackData.GetWeapon();
    let hitShapes: array<HitShapeData> = hitEvent.hitRepresentationResult.hitShapes;
    let userData: ref<HitShapeUserDataBase>;
    let zone: EHitReactionZone;
    let dist: Float;
    let p: Int32;
    let a: Int32;
    let outcome: KalOutcome;
    let lethal: Bool = false;
    let neutralized: Bool = false;
    let effect: String = "";
    let wasHostile: Bool;
    let sys: ref<KalibracjaSystem>;
    let cls: KalWeaponClass;
    let shapeName: String = "-";
    let shape: CName;
    let playerPos: Vector4;
    let magnet: Bool = false;
    let tough: Bool;
    let mult: Float;
    let hpStr: String = "";

    if hitEvent.projectionPipeline || !IsDefined(player) || !IsDefined(npc) || !IsDefined(weapon) {
      return;
    }
    if !AttackData.IsRangedOrDirectOrThrown(attackData.GetAttackType()) || AttackData.IsAreaOfEffect(attackData.GetAttackType()) {
      return;
    }
    if !ScriptedPuppet.IsAlive(npc) {
      return;
    }
    // Faza 6: bossowie i maszyny — wspólna reguła (skalowanie obrażeń, bez ran). Słabe punkty vanilla to osobne obiekty: zostają vanilla.
    tough = KalTough.Is(npc);
    if tough && !KalConfig.ToughModelEnabled() {
      return;
    }
    if ArraySize(hitShapes) > 0 {
      userData = DamageSystemHelper.GetHitShapeUserDataBase(hitShapes[0]);
      shape = hitShapes[0].hitShapeName;
      shapeName = NameToString(shape);
    }
    if !IsDefined(userData) {
      return;
    }

    zone = HitShapeUserDataBase.GetHitReactionZone(userData);
    playerPos = player.GetWorldPosition();
    dist = Vector4.Distance(playerPos, hitEvent.hitPosition);
    p = KalWeapons.Penetration(weapon, attackData, dist);
    a = KalPenetration.ArmorClass(npc, userData);
    if p <= 0 || a < 0 {
      return;
    }
    // Bossowie mają własne kształty (np. Smasher: „HeadReinforced” zgłasza strefę Abdomen) — głowę bierzemy z nazwy kształtu
    if tough && StrContains(shapeName, "Head") {
      zone = EHitReactionZone.Head;
    }
    // Mechy: kształty bywają oznaczone jako „Flesh” (q113: Belly A0) — kadłub mecha to zawsze co najmniej płyta
    if tough && npc.IsMech() {
      a = Max(a, KalConfig.ToughMechMinArmor());
    }
    if tough && npc.IsBoss() && !Equals(zone, EHitReactionZone.Head) {
      a = Max(a, KalConfig.ToughBossMinArmor());
    }
    // Kiroshi zapamiętuje zmierzony pancerz strefy (skaner — Analiza sylwetki)
    KalSilhouette.Learn(npc, KalNpcWounds.ZoneGroup(zone), a);
    // Pełne sprzężenie (90%): po 0,5 s celowania w głowę trafienie tuż obok przyciąga się do głowy
    if !tough && !Equals(zone, EHitReactionZone.Head) && KalAimWatch.MagnetToHead(player, npc, hitEvent.hitPosition) {
      zone = EHitReactionZone.Head;
      a = KalSilhouette.ArmorNow(npc, 0);
      magnet = true;
    } else if tough {
      a = Max(0, a - KalNpcWounds.ShapeLoss(npc, shape));  // boss/maszyna: płyta pęka tylko tam, gdzie trafiasz (decyzja gracza 2026-11-26)
    } else {
      a = Max(0, a - KalNpcWounds.ArmorLoss(npc, zone));   // odstrzelone płyty
    }
    npc.kalMagnetThisHit = magnet;
    KalLimbs.NoteZone(npc, zone);
    outcome = KalPenetration.Outcome(p, a);
    wasHostile = npc.IsHostile() && !ScriptedPuppet.IsDefeated(npc);

    // ---------- bossowie i maszyny: tylko skalowanie obrażeń ----------
    if tough {
      KalToughHealing.Ensure(npc);   // leczenie celu osłabione (Damage\ToughHealing.reds)
      mult = KalTough.ZoneMult(zone);
      if Equals(zone, EHitReactionZone.Head) && npc.IsCharacterCyberpsycho() {
        mult = KalConfig.CyberpsychoHeadMult();
      }
      switch outcome {
        case KalOutcome.Reduced: mult *= KalConfig.ToughReducedMult(); break;
        case KalOutcome.Blocked: mult *= KalConfig.ToughBlockedMult(); break;
        default: break;
      }
      effect = (npc.IsBoss() ? "BOSS" : "MASZYNA") + " x" + FloatToStringPrec(mult, 2);
      if KalConfig.ToughHitBudgetEnabled() {
        // obrażenia ustawi ProcessOneShotProtection: udział maks. HP na to trafienie
        npc.kalBudgetShare = KalTough.Weight(weapon) * mult / MaxF(1.0, KalTough.Budget(npc));
        effect += " budzet=" + FloatToStringPrec(KalTough.Budget(npc), 0) + " waga=" + FloatToStringPrec(KalTough.Weight(weapon), 2)
          + " -> " + FloatToStringPrec(npc.kalBudgetShare * 100.0, 2) + "%HP";
      } else {
        hitEvent.attackComputed.MultAttackValue(mult);
      }
      // płytę zdzierają zatrzymane i (wolniej) częściowe trafienia — bez tego broń P1 nigdy nie zejdzie poniżej A1
      if !Equals(outcome, KalOutcome.Full) && KalNpcWounds.RegisterBlockedShape(npc, shape, Equals(outcome, KalOutcome.Reduced)) {
        effect += "+PLYTA-ODSTRZELONA";
      }
    }

    // ---------- model obrażeń ----------
    if !tough && KalConfig.DamageModelEnabled() && !ScriptedPuppet.IsDefeated(npc) {
      switch outcome {
        case KalOutcome.Full:
          if Equals(zone, EHitReactionZone.Head) || Equals(zone, EHitReactionZone.ChestLeft) || (p >= 3 && KalHit.IsTorso(zone)) {
            attackData.AddFlag(hitFlag.Kill, n"Kalibracja");
            lethal = true;
            neutralized = true;
            effect = "SMIERC";
            // satysfakcjonujący headshot: słyszalny „ping” (prośba gracza 2026-11-25)
            if Equals(zone, EHitReactionZone.Head) && wasHostile {
              sys = KalibracjaSystem.Get(player.GetGame());
              if IsDefined(sys) {
                sys.PlayHeadshotPing();
              }
            }
          } else {
            if KalHit.IsTorso(zone) {
              neutralized = KalNpcWounds.Down(npc);
              effect = "powalony";
            } else {
              if KalHit.IsLeg(zone) {
                neutralized = KalNpcWounds.Leg(npc, zone, true);
                effect = "noga";
              } else {
                if KalHit.IsArm(zone) {
                  neutralized = KalNpcWounds.Arm(npc, zone, true);
                  effect = "reka+rozbrojenie";
                }
              }
            }
            if NotEquals(effect, "") {
              hitEvent.attackComputed.MultAttackValue(KalConfig.NonLethalDamageMult());
            }
          }
          break;
        case KalOutcome.Reduced:
          if Equals(zone, EHitReactionZone.Head) {
            KalNpcWounds.Concussion(npc);
            effect = "wstrzas";
          } else {
            if Equals(zone, EHitReactionZone.ChestLeft) {
              neutralized = KalNpcWounds.Down(npc);
              effect = "ciezka-rana";
            } else {
              if KalHit.IsLeg(zone) {
                KalNpcWounds.Leg(npc, zone, false);
                effect = "kuleje";
              } else {
                if KalHit.IsArm(zone) {
                  KalNpcWounds.Arm(npc, zone, false);
                  effect = "ranna-reka";
                } else {
                  effect = "stagger";
                }
              }
            }
          }
          break;
        case KalOutcome.Blocked:
          hitEvent.attackComputed.MultAttackValue(KalConfig.BlockedDamageMult());
          effect = "nie-przebil";
          if Equals(zone, EHitReactionZone.Head) && KalNpcWounds.Concussion(npc) {
            effect += "+ogluszony";
          }
          if KalNpcWounds.RegisterBlocked(npc, zone) {
            effect += "+PLYTA-ODSTRZELONA";
          }
          break;
      }
    }

    // ---------- urywanie kończyn (liczą się tylko przebicia) ----------
    if !tough && NotEquals(outcome, KalOutcome.Blocked) && KalLimbs.RegisterHit(npc, zone, hitEvent.hitPosition) {
      effect += "+KONCZYNA-URWANA";
      neutralized = true;
    }

    // ---------- kalibracja ----------
    cls = KalWeapons.ClassOf(weapon);
    sys = KalibracjaSystem.Get(player.GetGame());
    if IsDefined(sys) && wasHostile && NotEquals(cls, KalWeaponClass.None) && npc.kalCalibHits < KalConfig.MaxHitEventsPerTarget() {
      npc.kalCalibHits += 1;
      sys.AddGain(cls, (Equals(zone, EHitReactionZone.Head) || Equals(zone, EHitReactionZone.ChestLeft)) ? KalConfig.GainLethalZoneHit() : KalConfig.GainHit(), KalHit.DistanceMult(dist));
    }
    if IsDefined(sys) && wasHostile && neutralized && NotEquals(cls, KalWeaponClass.None) {
      sys.AddGain(cls, KalConfig.GainNeutralization(), KalHit.DistanceMult(dist));
    }
    if IsDefined(sys) && sys.NeedsReapply(cls) {
      KalPlayer.ScheduleRefresh(player, 0.0);
    }

    // boss/maszyna: obrażenia tego trafienia (po mnożniku) i HP przed nim — do liczenia, ile strzałów trzeba
    if tough {
      hpStr = " dmg=" + FloatToStringPrec(hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health), 1)
        + " hp=" + FloatToStringPrec(GameInstance.GetStatPoolsSystem(npc.GetGame()).GetStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, false), 0)
        + "/" + FloatToStringPrec(GameInstance.GetStatsSystem(npc.GetGame()).GetStatValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatType.Health), 0);
    }
    KalLog.Info("HIT cel=" + TDBID.ToStringDEBUG(npc.GetRecordID())
      + " strefa=" + KalHit.ZoneStr(zone) + "/" + shapeName
      + " P" + ToString(p) + " vs A" + ToString(a)
      + " => " + (Equals(outcome, KalOutcome.Full) ? "PRZEBIL" : (Equals(outcome, KalOutcome.Reduced) ? "CZESCIOWO" : "ZATRZYMANY"))
      + " efekt=" + effect
      + (magnet ? " [MAGNETYZM->glowa]" : "")
      + (neutralized ? " [unieszkodliwiony]" : "")
      + " dyst=" + FloatToStringPrec(dist, 1)
      + hpStr
      + (wasHostile ? "" : " (nie-wrogi: bez kalibracji)"));
  }
}

@wrapMethod(DamageSystem)
private final func ProcessLocalizedDamage(hitEvent: ref<gameHitEvent>) -> Void {
  let npc: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
  if IsDefined(npc) {
    npc.kalMagnetThisHit = false;
    npc.kalBudgetShare = 0.0;
  }
  wrappedMethod(hitEvent);
  KalHit.Process(hitEvent);
  KalPlayerArmor.LogHit(hitEvent);   // pomiar: trafienia w V (Damage\PlayerArmor.reds)
}
