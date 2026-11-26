// KALIBRACJA — osłabione leczenie bossów i maszyn (prośba gracza 2026-11-26)
// Budżet trafień mówi, ile trafień kosztuje cel. Leczenie z gry (Oda: 5 leczeń przy 70/55/40/25/10% HP, do tego regeneracja)
// po cichu ten koszt podnosiło. Każdy przyrost HP celu z budżetem traci KalConfig.ToughHealCut() (50%).
// Nasłuch zakłada KalHit.Process przy pierwszym trafieniu celu (bossowie i maszyny).

module Kalibracja.Damage
import Kalibracja.Core.*

public class KalHealDamper extends ScriptStatPoolsListener {
  public let npc: wref<NPCPuppet>;
  public let pending: Float;      // % maks. HP do odjęcia (zbierane, odejmowane po chwili)
  public let scheduled: Bool;
  public let healAcc: Float;      // % leczenia od ostatniego wpisu do logu
  public let cutAcc: Float;

  public func OnStatPoolValueChanged(oldValue: Float, newValue: Float, percToPoints: Float) -> Void {
    let gain: Float = newValue - oldValue;   // w % maks. HP
    let cut: Float;
    let cb: ref<KalHealDamperCall>;
    // Pierwsze powiadomienie po rejestracji przychodzi jako 0 -> bieżące HP (to nie leczenie). 2026-11-26 zostało
    // potraktowane jako „+100%” i Oda zaczynał walkę z połową HP.
    if oldValue <= 0.01 || gain <= 0.0 || !IsDefined(this.npc) || ScriptedPuppet.IsDefeated(this.npc) {
      return;
    }
    cut = gain * KalConfig.ToughHealCut();
    if cut <= 0.0 {
      return;
    }
    this.pending += cut;
    this.healAcc += gain;
    this.cutAcc += cut;
    // odejmujemy poza wywołaniem nasłuchu (bez zmiany puli w trakcie jej własnego powiadomienia)
    if !this.scheduled {
      this.scheduled = true;
      cb = new KalHealDamperCall();
      cb.damper = this;
      GameInstance.GetDelaySystem(this.npc.GetGame()).DelayCallback(cb, 0.05, false);
    }
  }

  public func Apply() -> Void {
    let cut: Float = this.pending;
    let npc: ref<NPCPuppet> = this.npc;
    this.pending = 0.0;
    this.scheduled = false;
    if cut <= 0.0 || !IsDefined(npc) || ScriptedPuppet.IsDefeated(npc) {
      return;
    }
    GameInstance.GetStatPoolsSystem(npc.GetGame()).RequestChangingStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()),
      gamedataStatPoolType.Health, -cut, null, false, true);
    // duże leczenia od razu, drobną regenerację zbiorczo co 5% HP
    if this.healAcc >= 5.0 {
      KalLog.Info("LECZENIE cel=" + TDBID.ToStringDEBUG(npc.GetRecordID()) + " +" + FloatToStringPrec(this.healAcc, 1)
        + "%HP, oslabione o " + FloatToStringPrec(this.cutAcc, 1) + "%HP -> zostaje +" + FloatToStringPrec(this.healAcc - this.cutAcc, 1) + "%HP");
      this.healAcc = 0.0;
      this.cutAcc = 0.0;
    }
  }
}

public class KalHealDamperCall extends DelayCallback {
  public let damper: ref<KalHealDamper>;

  public func Call() -> Void {
    if IsDefined(this.damper) {
      this.damper.Apply();
    }
  }
}

public abstract class KalToughHealing {
  public static func Ensure(npc: ref<NPCPuppet>) -> Void {
    let l: ref<KalHealDamper>;
    if IsDefined(npc.kalHealDamper) || KalConfig.ToughHealCut() <= 0.0 {
      return;
    }
    l = new KalHealDamper();
    l.npc = npc;
    npc.kalHealDamper = l;
    GameInstance.GetStatPoolsSystem(npc.GetGame()).RequestRegisteringListener(Cast<StatsObjectID>(npc.GetEntityID()),
      gamedataStatPoolType.Health, l);
  }
}

@addField(NPCPuppet)
public let kalHealDamper: ref<KalHealDamper>;

// Efekty na bossach i maszynach liczone z budżetu (HitInterceptor: ProcessOneShotProtection). Tu tylko log zbiorczy.
public abstract class KalToughDot {
  public static func Note(npc: ref<NPCPuppet>, hitEvent: ref<gameHitEvent>, share: Float) -> Void {
    let maxHp: Float;
    npc.kalDotTicks += 1;
    npc.kalDotVanilla += hitEvent.attackComputed.GetTotalAttackValue(gamedataStatPoolType.Health);
    npc.kalDotShare += share;
    if npc.kalDotTicks >= 10 {
      maxHp = GameInstance.GetStatsSystem(npc.GetGame()).GetStatValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatType.Health);
      KalLog.Info("EFEKT cel=" + TDBID.ToStringDEBUG(npc.GetRecordID())
        + " typ=" + EnumValueToString("gamedataDamageType", Cast<Int64>(EnumInt(hitEvent.attackComputed.GetDominatingDamageType())))
        + " tikow=10 gra=" + FloatToStringPrec(npc.kalDotVanilla, 0) + "HP ("
        + FloatToStringPrec(100.0 * npc.kalDotVanilla / MaxF(1.0, maxHp), 1) + "%) -> budzet="
        + FloatToStringPrec(npc.kalDotShare * maxHp, 0) + "HP (" + FloatToStringPrec(100.0 * npc.kalDotShare, 2) + "%)");
      npc.kalDotTicks = 0;
      npc.kalDotVanilla = 0.0;
      npc.kalDotShare = 0.0;
    }
  }
}

@addField(NPCPuppet)
public let kalDotTicks: Int32;

@addField(NPCPuppet)
public let kalDotVanilla: Float;

@addField(NPCPuppet)
public let kalDotShare: Float;
