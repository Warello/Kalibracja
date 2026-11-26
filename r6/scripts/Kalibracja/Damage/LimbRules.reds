// KALIBRACJA — kończyny (prośba gracza 2026-11-26)
// 1) Strzał w rękę/nogę nigdy nie zabija: obrażenia przycinane tuż przed odjęciem HP
//    (DamageSystem.ProcessOneShotProtection, ostatni krok przed DealDamages), a powalony NPC
//    nie jest dobijany trafieniem w kończynę (HitReactionComponent.DefeatedRemoveConditions).
//    Krwawienie (DoT) też nie zabija, jeśli V trafiał tego NPC wyłącznie w kończyny.
// 2) Po KalConfig.LimbHitsToDismember() przebiciach tej samej kończyny — urwanie
//    (DismembermentComponent.RequestDismemberment, jak u Adama Smashera w fazie 2).

module Kalibracja.Damage
import Kalibracja.Core.*

@addField(NPCPuppet)
public let kalHitsArmL: Int32;

@addField(NPCPuppet)
public let kalHitsArmR: Int32;

@addField(NPCPuppet)
public let kalHitsLegL: Int32;

@addField(NPCPuppet)
public let kalHitsLegR: Int32;

@addField(NPCPuppet)
public let kalDismembered: Int32;   // bity: 1 = lewa ręka, 2 = prawa ręka, 4 = lewa noga, 8 = prawa noga

@addField(NPCPuppet)
public let kalVitalHit: Bool;       // V trafił w głowę lub tułów

@addField(NPCPuppet)
public let kalLimbWounded: Bool;    // V trafił w kończynę

@addField(NPCPuppet)
public let kalMagnetThisHit: Bool;  // bieżące trafienie przyciągnięte do głowy (KalAimWatch) — nie chronić

public abstract class KalLimbs {

  // 0 = lewa ręka, 1 = prawa ręka, 2 = lewa noga, 3 = prawa noga, -1 = nie kończyna
  public static func Index(z: EHitReactionZone) -> Int32 {
    switch z {
      case EHitReactionZone.ArmLeft:
      case EHitReactionZone.HandLeft:
        return 0;
      case EHitReactionZone.ArmRight:
      case EHitReactionZone.HandRight:
        return 1;
      case EHitReactionZone.LegLeft:
        return 2;
      case EHitReactionZone.LegRight:
        return 3;
    }
    return -1;
  }

  public static func Name(i: Int32) -> String {
    switch i {
      case 0: return "lewa-reka";
      case 1: return "prawa-reka";
      case 2: return "lewa-noga";
      default: return "prawa-noga";
    }
  }

  public static func BodyPart(i: Int32) -> gameDismBodyPart {
    switch i {
      case 0: return gameDismBodyPart.LEFT_ARM;
      case 1: return gameDismBodyPart.RIGHT_ARM;
      case 2: return gameDismBodyPart.LEFT_LEG;
      default: return gameDismBodyPart.RIGHT_LEG;
    }
  }

  public static func Bit(i: Int32) -> Int32 {
    switch i {
      case 0: return 1;
      case 1: return 2;
      case 2: return 4;
      default: return 8;
    }
  }

  public static func HitZone(hitEvent: ref<gameHitEvent>) -> EHitReactionZone {
    let shapes: array<HitShapeData> = hitEvent.hitRepresentationResult.hitShapes;
    let userData: ref<HitShapeUserDataBase>;
    if ArraySize(shapes) > 0 {
      userData = DamageSystemHelper.GetHitShapeUserDataBase(shapes[0]);
      if IsDefined(userData) {
        return HitShapeUserDataBase.GetHitReactionZone(userData);
      }
    }
    return EHitReactionZone.Special;
  }

  // Zapis strefy po rozstrzygnięciu (po magnetyzmie). Wołane z KalHit.Process.
  public static func NoteZone(npc: ref<NPCPuppet>, z: EHitReactionZone) -> Void {
    if KalLimbs.Index(z) >= 0 {
      npc.kalLimbWounded = true;
    } else {
      if KalHit.IsTorso(z) || Equals(z, EHitReactionZone.Head) {
        npc.kalVitalHit = true;
      }
    }
  }

  // Czy to trafienie gracza w NPC ma nie zabić?
  public static func Guarded(hitEvent: ref<gameHitEvent>) -> Bool {
    let attackData: ref<AttackData> = hitEvent.attackData;
    let npc: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
    if !KalConfig.LimbsNeverKill() || !IsDefined(npc) || !IsDefined(attackData) {
      return false;
    }
    if !IsDefined(attackData.GetInstigator() as PlayerPuppet) {
      return false;
    }
    if !ScriptedPuppet.IsAlive(npc) || npc.IsBoss() || npc.IsMechanical() {
      return false;
    }
    if attackData.HasFlag(hitFlag.DamageOverTime) {
      return npc.kalLimbWounded && !npc.kalVitalHit;   // krwawienie z rany kończyny
    }
    if !AttackData.IsRangedOrDirectOrThrown(attackData.GetAttackType()) || AttackData.IsAreaOfEffect(attackData.GetAttackType()) {
      return false;
    }
    if npc.kalMagnetThisHit {
      return false;
    }
    return KalLimbs.Index(KalLimbs.HitZone(hitEvent)) >= 0;
  }

  // Przycina obrażenia tak, żeby zostało co najmniej LimbMinHealthPct % maks. HP.
  public static func ClampDamage(hitEvent: ref<gameHitEvent>) -> Void {
    let npc: ref<NPCPuppet> = hitEvent.target as NPCPuppet;
    let id: StatsObjectID = Cast<StatsObjectID>(npc.GetEntityID());
    let hp: Float = GameInstance.GetStatPoolsSystem(npc.GetGame()).GetStatPoolValue(id, gamedataStatPoolType.Health, false);
    let maxHp: Float = GameInstance.GetStatsSystem(npc.GetGame()).GetStatValue(id, gamedataStatType.Health);
    let floor: Float = MaxF(1.0, maxHp * KalConfig.LimbMinHealthPct() / 100.0);
    let allowed: Float = MaxF(0.0, hp - floor);
    let total: Float = hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health);
    let damages: array<Float>;
    let ratio: Float;
    let i: Int32;
    if total <= 0.0 || total <= allowed {
      return;
    }
    ratio = allowed / total;
    damages = hitEvent.attackComputed.GetAttackValues();
    i = 0;
    while i < ArraySize(damages) {
      damages[i] *= ratio;
      i += 1;
    }
    hitEvent.attackComputed.SetAttackValues(damages);
    KalLog.Info("KONCZYNA: obrazenia przyciete " + FloatToStringPrec(total, 1) + " -> " + FloatToStringPrec(allowed, 1)
      + " (HP " + FloatToStringPrec(hp, 1) + "/" + FloatToStringPrec(maxHp, 1) + ")"
      + (hitEvent.attackData.HasFlag(hitFlag.DamageOverTime) ? " [DoT]" : ""));
  }

  // Rejestruje przebicie kończyny. Zwraca true, jeśli właśnie ją urwano.
  public static func RegisterHit(npc: ref<NPCPuppet>, z: EHitReactionZone, hitPos: Vector4) -> Bool {
    let i: Int32 = KalLimbs.Index(z);
    let n: Int32;
    let bit: Int32;
    if !KalConfig.LimbDismemberEnabled() || i < 0 || !ScriptedPuppet.IsAlive(npc) {
      return false;
    }
    bit = KalLimbs.Bit(i);
    if (npc.kalDismembered & bit) != 0 {
      return false;
    }
    switch i {
      case 0: npc.kalHitsArmL += 1; n = npc.kalHitsArmL; break;
      case 1: npc.kalHitsArmR += 1; n = npc.kalHitsArmR; break;
      case 2: npc.kalHitsLegL += 1; n = npc.kalHitsLegL; break;
      default: npc.kalHitsLegR += 1; n = npc.kalHitsLegR; break;
    }
    if n < KalConfig.LimbHitsToDismember() {
      return false;
    }
    npc.kalDismembered = npc.kalDismembered | bit;
    DismembermentComponent.RequestDismemberment(npc, KalLimbs.BodyPart(i), gameDismWoundType.COARSE, hitPos);
    KalLimbs.AfterDismember(npc, i);
    KalLog.Info("KONCZYNA URWANA: " + KalLimbs.Name(i) + " po " + ToString(n) + " przebiciach, cel=" + TDBID.ToStringDEBUG(npc.GetRecordID()));
    return true;
  }

  // Żywy NPC bez kończyny: bez nogi leży, bez ręki puszcza broń; bez obu rąk leży.
  public static func AfterDismember(npc: ref<NPCPuppet>, i: Int32) -> Void {
    let cb: ref<KalDisarmCallback>;
    let bothArms: Int32 = 1 | 2;
    if i >= 2 {
      npc.kalWounds = npc.kalWounds | (i == 2 ? KalWound.LegLeft() : KalWound.LegRight());
      KalNpcWounds.Down(npc);
      return;
    }
    npc.kalWounds = npc.kalWounds | KalWound.Arm();
    StatusEffectHelper.ApplyStatusEffect(npc, i == 0 ? t"BaseStatusEffect.CrippledArmLeft" : t"BaseStatusEffect.CrippledArmRight");
    cb = new KalDisarmCallback();
    cb.npc = npc;
    GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(cb, KalConfig.DisarmDelay(), true);
    if (npc.kalDismembered & bothArms) == bothArms {
      KalNpcWounds.Down(npc);
    }
  }
}

// Ostatni krok przed odjęciem HP — tu obrażenia są już ostateczne.
@wrapMethod(DamageSystem)
private final func ProcessOneShotProtection(hitEvent: ref<gameHitEvent>) -> Void {
  wrappedMethod(hitEvent);
  if !hitEvent.projectionPipeline && KalLimbs.Guarded(hitEvent) {
    KalLimbs.ClampDamage(hitEvent);
  }
}

// Vanilla dobija powalonego (Defeated) NPC kolejnym trafieniem — dla strzału w kończynę blokujemy to.
@wrapMethod(HitReactionComponent)
protected final func DefeatedRemoveConditions(npc: ref<NPCPuppet>) -> Bool {
  let attackData: ref<AttackData> = this.m_attackData;
  if KalConfig.LimbsNeverKill() && IsDefined(attackData) && !npc.IsAboutToDie()
    && IsDefined(attackData.GetInstigator() as PlayerPuppet)
    && AttackData.IsRangedOrDirectOrThrown(attackData.GetAttackType()) && !AttackData.IsAreaOfEffect(attackData.GetAttackType())
    && !npc.kalMagnetThisHit
    && HitShapeUserDataBase.IsHitReactionZoneLimb(this.GetHitShapeUserData()) {
    this.UpdateDefeated();
    return false;
  }
  return wrappedMethod(npc);
}
