// KALIBRACJA — netrunning (faza 4, plan 1.5). Decyzje gracza 2026-11-26: start od zera jak broń palna,
// wspólne „sprzężenie z cyberdeckiem” (c_eff = 0,4·ogólne + 0,6·podścieżka), od razu trzy podścieżki,
// perki netrunnera na progi tych ścieżek (Progression\PerkRules.reds, generator).
//
// Przyrost (zabijanie nic tu nie daje — założenie nr 2):
//   Cele       — hack V ukończony na wrogu (upload COMPLETED); gdy V nie jest namierzany ×1,5; maks. 5 z celu;
//   Urządzenia — hack V wykonany na urządzeniu; przejęcie kontroli ×1,5; maks. 2 z urządzenia;
//   Breach     — ukończony breach (terminal albo NPC), raz na obiekt.
// Efekty (mnożnik = krzywa kalibracji jak przy broni):
//   czas uploadu na NPC ×1,10→0,50 (Cele), na urządzeniu ×1,10→0,40 (Urządzenia)  — GetActivationTime;
//   koszt RAM hacka na NPC ×1,10→0,70 (Cele)                                          — GetCost;
//   breach: bufor +1 od 40%, +2 od 80%; czas ×0,90→1,50 (Breach)                      — statystyki V.
// Na później: wolniejsze namierzanie przez wrogich netrunnerów, zasięg i czas przejęcia urządzeń, kamienie.

module Kalibracja.Netrunning
import Kalibracja.Core.*

public abstract class KalNetFx {

  public static func Sys(game: GameInstance) -> ref<KalibracjaSystem> = KalibracjaSystem.Get(game)

  public static func IsPlayer(o: ref<GameObject>) -> Bool = IsDefined(o) && o.IsPlayer()

  public static func UploadMult(game: GameInstance, onNpc: Bool) -> Float {
    let s: ref<KalibracjaSystem> = KalNetFx.Sys(game);
    if !IsDefined(s) || !KalConfig.CalibrationEnabled() {
      return 1.0;
    }
    if onNpc {
      return KalMath.EffectCurve(KalConfig.NetUploadAt0(), KalConfig.NetUploadAt1(), s.GetNetEffective(KalNetTrack.Targets));
    }
    return KalMath.EffectCurve(KalConfig.NetUploadAt0(), KalConfig.NetDeviceUploadAt1(), s.GetNetEffective(KalNetTrack.Devices));
  }

  public static func CostMult(game: GameInstance) -> Float {
    let s: ref<KalibracjaSystem> = KalNetFx.Sys(game);
    if !IsDefined(s) || !KalConfig.CalibrationEnabled() {
      return 1.0;
    }
    return KalMath.EffectCurve(KalConfig.NetCostAt0(), KalConfig.NetCostAt1(), s.GetNetEffective(KalNetTrack.Targets));
  }

  public static func BreachBuffer(game: GameInstance) -> Float {
    let s: ref<KalibracjaSystem> = KalNetFx.Sys(game);
    let c: Float;
    if !IsDefined(s) || !KalConfig.CalibrationEnabled() {
      return 0.0;
    }
    c = s.GetNetEffective(KalNetTrack.Breach);
    if c >= KalConfig.NetBreachBuffer2() { return 2.0; }
    if c >= KalConfig.NetBreachBuffer1() { return 1.0; }
    return 0.0;
  }

  public static func BreachTimeMult(game: GameInstance) -> Float {
    let s: ref<KalibracjaSystem> = KalNetFx.Sys(game);
    if !IsDefined(s) || !KalConfig.CalibrationEnabled() {
      return 1.0;
    }
    return KalMath.EffectCurve(KalConfig.NetBreachTimeAt0(), KalConfig.NetBreachTimeAt1(), s.GetNetEffective(KalNetTrack.Breach));
  }
}

// ---------- statystyki breachu na V ----------

@addField(PlayerPuppet)
public let kalNetBufferMod: ref<gameStatModifierData>;

@addField(PlayerPuppet)
public let kalNetTimeMod: ref<gameStatModifierData>;

public abstract class KalNetHooks {

  public static func Refresh(game: GameInstance) -> Void {
    let player: ref<PlayerPuppet> = GameInstance.GetPlayerSystem(game).GetLocalPlayerMainGameObject() as PlayerPuppet;
    let stats: ref<StatsSystem>;
    let id: StatsObjectID;
    let buffer: Float;
    let mult: Float;
    let base: Float;
    let delta: Float;
    if !IsDefined(player) {
      return;
    }
    stats = GameInstance.GetStatsSystem(game);
    id = Cast<StatsObjectID>(player.GetEntityID());
    if IsDefined(player.kalNetBufferMod) {
      stats.RemoveModifier(id, player.kalNetBufferMod);
      player.kalNetBufferMod = null;
    }
    if IsDefined(player.kalNetTimeMod) {
      stats.RemoveModifier(id, player.kalNetTimeMod);
      player.kalNetTimeMod = null;
    }
    // bufor: +1 / +2 pola
    buffer = KalNetFx.BreachBuffer(game);
    if buffer > 0.0 {
      player.kalNetBufferMod = RPGManager.CreateStatModifier(gamedataStatType.MinigameBufferExtension, gameStatModifierType.Additive, buffer);
      stats.AddModifier(id, player.kalNetBufferMod);
    }
    // czas: gra mnoży czas przez MinigameTimeLimitExtension, gdy ≠ 0 — doprowadzamy statystykę do base·mult
    mult = KalNetFx.BreachTimeMult(game);
    base = stats.GetStatValue(id, gamedataStatType.MinigameTimeLimitExtension);
    if base == 0.0 {
      base = 1.0;
      delta = mult;
    } else {
      delta = base * mult - base;
    }
    if AbsF(mult - 1.0) > 0.001 {
      player.kalNetTimeMod = RPGManager.CreateStatModifier(gamedataStatType.MinigameTimeLimitExtension, gameStatModifierType.Additive, delta);
      stats.AddModifier(id, player.kalNetTimeMod);
    }
  }
}

public class KalNetRefreshCallback extends DelayCallback {
  public let game: GameInstance;
  public func Call() -> Void {
    KalNetHooks.Refresh(this.game);
  }
}

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  let cb: ref<KalNetRefreshCallback>;
  if !this.IsReplacer() {
    cb = new KalNetRefreshCallback();
    cb.game = this.GetGame();
    GameInstance.GetDelaySystem(this.GetGame()).DelayCallback(cb, 1.5, false);
  }
  return result;
}

// ---------- efekty: czas uploadu i koszt RAM ----------

@wrapMethod(BaseScriptableAction)
public func GetActivationTime() -> Float {
  let t: Float = wrappedMethod();
  let executor: ref<GameObject> = this.GetExecutor();
  let target: ref<NPCPuppet>;
  if t > 0.0 && KalNetFx.IsPlayer(executor) {
    target = GameInstance.FindEntityByID(executor.GetGame(), this.GetRequesterID()) as NPCPuppet;
    t *= KalNetFx.UploadMult(executor.GetGame(), IsDefined(target));
  }
  return t;
}

@wrapMethod(BaseScriptableAction)
public func GetCost() -> Int32 {
  let c: Int32 = wrappedMethod();
  let executor: ref<GameObject> = this.GetExecutor();
  if c > 0 && KalNetFx.IsPlayer(executor)
      && IsDefined(GameInstance.FindEntityByID(executor.GetGame(), this.GetRequesterID()) as NPCPuppet) {
    c = Max(1, RoundF(Cast<Float>(c) * KalNetFx.CostMult(executor.GetGame())));
  }
  return c;
}

// ---------- przyrost: Cele ----------

@addField(NPCPuppet)
public let kalNetHits: Int32;

@addField(GameObject)
public let kalNetBreached: Bool;

@wrapMethod(ScriptedPuppet)
protected cb func OnUploadProgressStateChanged(evt: ref<UploadProgramProgressEvent>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  let npc: ref<NPCPuppet>;
  let player: ref<PlayerPuppet>;
  let sys: ref<KalibracjaSystem>;
  if Equals(evt.progressBarContext, EProgressBarContext.QuickHack) && Equals(evt.progressBarType, EProgressBarType.UPLOAD)
      && Equals(evt.state, EUploadProgramState.COMPLETED) && IsDefined(evt.action) {
    npc = this as NPCPuppet;
    player = evt.action.GetExecutor() as PlayerPuppet;
    if IsDefined(npc) && IsDefined(player) && npc.IsHostile() && npc.kalNetHits < KalConfig.MaxNetEventsPerTarget() {
      npc.kalNetHits += 1;
      sys = KalibracjaSystem.Get(player.GetGame());
      if IsDefined(sys) {
        sys.AddNetGain(KalNetTrack.Targets, KalConfig.GainNetHack(), player.IsBeingRevealed() ? 1.0 : KalConfig.NetUndetectedMult());
      }
    }
  }
  return result;
}

// ---------- przyrost: Urządzenia ----------

@addField(Device)
public let kalNetHits: Int32;

@wrapMethod(Device)
protected cb func OnPerformedAction(evt: ref<PerformedAction>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  let action: ref<ScriptableDeviceAction> = evt.m_action as ScriptableDeviceAction;
  let player: ref<PlayerPuppet>;
  let sys: ref<KalibracjaSystem>;
  let takeover: Bool;
  if IsDefined(action) && action.IsQuickHack() && this.kalNetHits < KalConfig.MaxNetEventsPerDevice() {
    player = action.GetExecutor() as PlayerPuppet;
    if IsDefined(player) {
      this.kalNetHits += 1;
      takeover = StrContains(NameToString(action.GetClassName()), "TakeOver") || StrContains(TDBID.ToStringDEBUG(action.GetObjectActionID()), "TakeControl");
      sys = KalibracjaSystem.Get(player.GetGame());
      if IsDefined(sys) {
        sys.AddNetGain(KalNetTrack.Devices, KalConfig.GainNetDevice(), takeover ? KalConfig.NetTakeoverMult() : 1.0);
      }
    }
  }
  return result;
}

// ---------- przyrost: Breach ----------

public abstract class KalNetBreach {
  public static func Done(obj: ref<GameObject>, state: HackingMinigameState) -> Void {
    let sys: ref<KalibracjaSystem>;
    if !IsDefined(obj) || !Equals(state, HackingMinigameState.Succeeded) || obj.kalNetBreached {
      return;
    }
    obj.kalNetBreached = true;
    sys = KalibracjaSystem.Get(obj.GetGame());
    if IsDefined(sys) {
      sys.AddNetGain(KalNetTrack.Breach, KalConfig.GainNetBreach(), 1.0);
    }
  }
}

@wrapMethod(Device)
protected cb func OnAccessPointMiniGameStatus(evt: ref<AccessPointMiniGameStatus>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  KalNetBreach.Done(this, evt.minigameState);
  return result;
}

@wrapMethod(ScriptedPuppet)
protected cb func OnAccessPointMiniGameStatus(evt: ref<AccessPointMiniGameStatus>) -> Bool {
  let result: Bool = wrappedMethod(evt);
  KalNetBreach.Done(this, evt.minigameState);
  return result;
}
