// KALIBRACJA — rany NPC (zweryfikowane w fazie 0: S3c, S4b, S5b)

module Kalibracja.Damage
import Kalibracja.Core.*

@addField(NPCPuppet)
public let kalWounds: Int32;

@addField(NPCPuppet)
public let kalLastKnockdown: Float;

@addField(NPCPuppet)
public let kalCalibHits: Int32;   // ochrona przed farmieniem kalibracji

// Degradacja pancerza: liczba nieprzebitych trafień per grupa stref (co N trafień pancerz -1)
@addField(NPCPuppet)
public let kalBlockedHead: Int32;

@addField(NPCPuppet)
public let kalBlockedTorso: Int32;

@addField(NPCPuppet)
public let kalBlockedLimbs: Int32;

// Bossowie i maszyny: nieprzebite trafienia liczone osobno na każdy kształt (płyta przednia, wyrzutnia, bark…)
@addField(NPCPuppet)
public let kalToughShapes: array<CName>;

@addField(NPCPuppet)
public let kalToughBlocked: array<Int32>;

@addField(NPCPuppet)
public let kalLastConcussion: Float;

public abstract class KalWound {
  public static func LegLeft() -> Int32 = 1
  public static func LegRight() -> Int32 = 2
  public static func Arm() -> Int32 = 4
  public static func Down() -> Int32 = 8
  public static func Concussion() -> Int32 = 16
}

public class KalDisarmCallback extends DelayCallback {
  public let npc: wref<NPCPuppet>;

  public func Call() -> Void {
    let n: ref<NPCPuppet> = this.npc;
    if IsDefined(n) && ScriptedPuppet.IsAlive(n) {
      n.DropWeapons();
    }
  }
}

public abstract class KalNpcWounds {

  public static func Now(npc: ref<NPCPuppet>) -> Float {
    return EngineTime.ToFloat(GameInstance.GetSimTime(npc.GetGame()));
  }

  public static func Has(npc: ref<NPCPuppet>, flag: Int32) -> Bool {
    return (npc.kalWounds & flag) != 0;
  }

  // Powalenie: przewrócenie, a "Defeated" dopiero gdy leży (bez mignięcia T-pose). Zwraca true, jeśli to nowe unieszkodliwienie.
  public static func Down(npc: ref<NPCPuppet>) -> Bool {
    if KalNpcWounds.Has(npc, KalWound.Down()) {
      return false;
    }
    npc.kalWounds = npc.kalWounds | KalWound.Down();
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.Knockdown");
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.Defeated", KalConfig.DefeatDelay());
    return true;
  }

  // Noga. full = pełna penetracja (upadek), inaczej tylko kulenie.
  // Każda noga osobno; ponowne trafienie znów powala (cooldown); obie nogi -> leży.
  public static func Leg(npc: ref<NPCPuppet>, zone: EHitReactionZone, full: Bool) -> Bool {
    let isLeft: Bool = Equals(zone, EHitReactionZone.LegLeft);
    let flag: Int32 = isLeft ? KalWound.LegLeft() : KalWound.LegRight();
    let side: String = isLeft ? "Left" : "Right";
    let both: Int32 = KalWound.LegLeft() | KalWound.LegRight();
    let first: Bool = !KalNpcWounds.Has(npc, flag);
    let now: Float = KalNpcWounds.Now(npc);

    if KalNpcWounds.Has(npc, KalWound.Down()) {
      return false;
    }
    if !full {
      if first {
        npc.kalWounds = npc.kalWounds | flag;
        StatusEffectHelper.ApplyStatusEffect(npc, TDBID.Create("BaseStatusEffect.CrippledLeg" + side));
      }
      return false;
    }
    if now - npc.kalLastKnockdown < KalConfig.LegKnockdownCooldown() {
      return false;
    }
    npc.kalWounds = npc.kalWounds | flag;
    npc.kalLastKnockdown = now;
    if (npc.kalWounds & both) == both {
      return KalNpcWounds.Down(npc);
    }
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.Knockdown");
    if first {
      StatusEffectHelper.ApplyStatusEffect(npc, TDBID.Create("BaseStatusEffect.CrippledLeg" + side), KalConfig.CrippleDelay());
    }
    return first;
  }

  // Ręka/dłoń. disarm = pełna penetracja (wyrzuca broń).
  public static func Arm(npc: ref<NPCPuppet>, zone: EHitReactionZone, disarm: Bool) -> Bool {
    let cb: ref<KalDisarmCallback>;
    if KalNpcWounds.Has(npc, KalWound.Arm()) || KalNpcWounds.Has(npc, KalWound.Down()) {
      return false;
    }
    npc.kalWounds = npc.kalWounds | KalWound.Arm();
    StatusEffectHelper.ApplyStatusEffect(npc, TDBID.Create("BaseStatusEffect.Crippled" + EnumValueToString("EHitReactionZone", Cast<Int64>(EnumInt(zone)))));
    if disarm {
      cb = new KalDisarmCallback();
      cb.npc = npc;
      GameInstance.GetDelaySystem(npc.GetGame()).DelayCallback(cb, KalConfig.DisarmDelay(), true);
      return true;
    }
    return false;
  }

  // Głowa przy penetracji równej pancerzowi / nieprzebitym pancerzu: wstrząs (przewrócenie), z cooldownem.
  // Zwraca true, jeśli wstrząs faktycznie zadziałał.
  public static func Concussion(npc: ref<NPCPuppet>) -> Bool {
    let now: Float = KalNpcWounds.Now(npc);
    if KalNpcWounds.Has(npc, KalWound.Down()) || now - npc.kalLastConcussion < KalConfig.ConcussionCooldown() {
      return false;
    }
    npc.kalLastConcussion = now;
    npc.kalLastKnockdown = now;
    npc.kalWounds = npc.kalWounds | KalWound.Concussion();
    StatusEffectHelper.ApplyStatusEffect(npc, t"BaseStatusEffect.Knockdown");
    return true;
  }

  // ---------- degradacja pancerza ----------

  // 0 = głowa, 1 = tułów, 2 = kończyny
  public static func ZoneGroup(z: EHitReactionZone) -> Int32 {
    if Equals(z, EHitReactionZone.Head) {
      return 0;
    }
    if Equals(z, EHitReactionZone.ChestLeft) || Equals(z, EHitReactionZone.ChestRight) || Equals(z, EHitReactionZone.Abdomen) {
      return 1;
    }
    return 2;
  }

  // Bossowie i maszyny (KalTough) tracą płyty wolniej — szybkostrzelna broń nie rozbiera mecha w sekundę
  public static func HitsPerArmorLoss(npc: ref<NPCPuppet>) -> Int32 {
    if npc.IsBoss() || npc.IsMechanical() {
      return Max(1, KalConfig.ToughBlockedHitsPerArmorLoss());
    }
    return Max(1, KalConfig.BlockedHitsPerArmorLoss());
  }

  public static func ArmorLoss(npc: ref<NPCPuppet>, z: EHitReactionZone) -> Int32 {
    let n: Int32;
    switch KalNpcWounds.ZoneGroup(z) {
      case 0: n = npc.kalBlockedHead; break;
      case 1: n = npc.kalBlockedTorso; break;
      default: n = npc.kalBlockedLimbs; break;
    }
    return n / KalNpcWounds.HitsPerArmorLoss(npc);
  }

  public static func ShapeLoss(npc: ref<NPCPuppet>, shape: CName) -> Int32 {
    let i: Int32 = ArrayFindFirst(npc.kalToughShapes, shape);
    if i < 0 || i >= ArraySize(npc.kalToughBlocked) {
      return 0;
    }
    return npc.kalToughBlocked[i] / KalNpcWounds.ShapePointsPerLoss();
  }

  // Punkty zużycia płyty: zatrzymane trafienie = ToughReducedHitsPerArmorLoss pkt, częściowe = ToughBlockedHitsPerArmorLoss pkt,
  // płyta pęka co (zatrzymane × częściowe) pkt — czyli co 6 zatrzymanych albo co 12 częściowych (lub mieszanka).
  public static func ShapePointsPerLoss() -> Int32 {
    return Max(1, KalConfig.ToughBlockedHitsPerArmorLoss()) * Max(1, KalConfig.ToughReducedHitsPerArmorLoss());
  }

  // Jak RegisterBlocked, ale dla jednego kształtu bossa/maszyny (zatrzymane albo częściowe trafienie). Zwraca true, gdy właśnie pękła płyta.
  public static func RegisterBlockedShape(npc: ref<NPCPuppet>, shape: CName, partial: Bool) -> Bool {
    let before: Int32;
    let per: Int32 = KalNpcWounds.ShapePointsPerLoss();
    let i: Int32 = ArrayFindFirst(npc.kalToughShapes, shape);
    if i < 0 {
      ArrayPush(npc.kalToughShapes, shape);
      ArrayPush(npc.kalToughBlocked, 0);
      i = ArraySize(npc.kalToughShapes) - 1;
    }
    before = npc.kalToughBlocked[i];
    npc.kalToughBlocked[i] += partial ? Max(1, KalConfig.ToughBlockedHitsPerArmorLoss()) : Max(1, KalConfig.ToughReducedHitsPerArmorLoss());
    return npc.kalToughBlocked[i] / per > before / per;
  }

  // Rejestruje nieprzebite trafienie. Zwraca true, gdy właśnie odstrzelono płytę (pancerz -1).
  public static func RegisterBlocked(npc: ref<NPCPuppet>, z: EHitReactionZone) -> Bool {
    let n: Int32;
    switch KalNpcWounds.ZoneGroup(z) {
      case 0: npc.kalBlockedHead += 1; n = npc.kalBlockedHead; break;
      case 1: npc.kalBlockedTorso += 1; n = npc.kalBlockedTorso; break;
      default: npc.kalBlockedLimbs += 1; n = npc.kalBlockedLimbs; break;
    }
    return n % KalNpcWounds.HitsPerArmorLoss(npc) == 0;
  }
}
