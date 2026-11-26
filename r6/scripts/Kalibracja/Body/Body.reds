// KALIBRACJA — faza 5: walka wręcz, skradanie, odruchy (plan 1.6–1.7). Decyzje gracza 2026-11-26:
// wszystkie trzy naraz, wręcz BEZ modelu stref (obrażenia vanilla), jedna ścieżka wręcz, perki WR/SK/OD na progi.
//
// Przyrost:
//   Wręcz     — trafienie wręcz we wroga (maks. 5 z celu), zablokowany atak, deflect;
//   Skradanie — obezwładnienie poza walką (z ukryciem ciała ×1,5), co 3 s w kucaniu poza walką ≤10 m od wroga;
//   Odruchy   — pocisk wroga chybił V (najwyżej 1/s), przeżyte trafienie od wroga (najwyżej 1 na 2 s).
// Efekty (krzywa kalibracji):
//   Wręcz     — StaminaCostReduction V (koszt ×1,05→0,65), AttackSpeed trzymanej broni białej ×0,95→1,20;
//   Skradanie — Visibility V ×1,05→0,60;
//   Odruchy   — TBHsBaseCoefficient V (gra czyta go z celu) ×1/0,75 gdy V się rusza = celność wrogów ×0,75.
// Na później: okno deflectu, promień hałasu, czas obezwładnienia, „Ostrzeżenie Kiroshi”.

module Kalibracja.Body
import Kalibracja.Core.*

public abstract class KalBody {

  public static func Sys(game: GameInstance) -> ref<KalibracjaSystem> = KalibracjaSystem.Get(game)

  public static func C(game: GameInstance, t: KalBodyTrack) -> Float {
    let s: ref<KalibracjaSystem> = KalBody.Sys(game);
    return IsDefined(s) ? s.GetBody(t) : 0.0;
  }

  public static func Gain(game: GameInstance, t: KalBodyTrack, b: Float, ctx: Float, why: String) -> Void {
    let s: ref<KalibracjaSystem> = KalBody.Sys(game);
    if IsDefined(s) {
      s.AddBodyGain(t, b, ctx, why);
    }
  }

  public static func Now(game: GameInstance) -> Float = EngineTime.ToFloat(GameInstance.GetSimTime(game))
}

// ---------- stan na V (nie trafia do save'a) ----------

@addField(PlayerPuppet) public let kalBodyLoop: Bool;
@addField(PlayerPuppet) public let kalBodyLogged: Bool;
@addField(PlayerPuppet) public let kalLastMissGain: Float;
@addField(PlayerPuppet) public let kalLastHitGain: Float;
@addField(PlayerPuppet) public let kalHiddenAcc: Float;
@addField(PlayerPuppet) public let kalLastPos: Vector4;
@addField(PlayerPuppet) public let kalStaminaMod: ref<gameStatModifierData>;
@addField(PlayerPuppet) public let kalVisibilityMod: ref<gameStatModifierData>;
@addField(PlayerPuppet) public let kalTbhMod: ref<gameStatModifierData>;
@addField(PlayerPuppet) public let kalMeleeMod: ref<gameStatModifierData>;
@addField(PlayerPuppet) public let kalMeleeWeapon: EntityID;
@addField(PlayerPuppet) public let kalMeleeHasMod: Bool;
@addField(PlayerPuppet) public let kalBodyApplied: array<Float>;   // 0 wręcz, 1 skradanie, 2 odruchy (ruch: 3)

@addField(NPCPuppet) public let kalMeleeHits: Int32;

// ---------- pętla co 0,5 s: efekty, ruch, ukrycie ----------

public class KalBodyTick extends DelayCallback {
  public let player: wref<PlayerPuppet>;

  public func Call() -> Void {
    let p: ref<PlayerPuppet> = this.player;
    if !IsDefined(p) {
      return;
    }
    KalBodyFx.Tick(p);
    GameInstance.GetDelaySystem(p.GetGame()).DelayCallback(this, 0.5, false);
  }
}

public abstract class KalBodyFx {

  public static func Mod(stats: ref<StatsSystem>, id: StatsObjectID, old: ref<gameStatModifierData>, stat: gamedataStatType,
      type: gameStatModifierType, value: Float, apply: Bool) -> ref<gameStatModifierData> {
    let m: ref<gameStatModifierData>;
    if IsDefined(old) {
      stats.RemoveModifier(id, old);
    }
    if !apply {
      return null;
    }
    m = RPGManager.CreateStatModifier(stat, type, value);
    stats.AddModifier(id, m);
    return m;
  }

  public static func Tick(player: ref<PlayerPuppet>) -> Void {
    let game: GameInstance = player.GetGame();
    let stats: ref<StatsSystem> = GameInstance.GetStatsSystem(game);
    let id: StatsObjectID = Cast<StatsObjectID>(player.GetEntityID());
    let cMelee: Float = KalBody.C(game, KalBodyTrack.Melee);
    let cStealth: Float = KalBody.C(game, KalBodyTrack.Stealth);
    let cReflex: Float = KalBody.C(game, KalBodyTrack.Reflex);
    let pos: Vector4 = player.GetWorldPosition();
    let speed: Float = Vector4.Distance2D(pos, player.kalLastPos) / 0.5;
    let moving: Bool;
    let staminaMult: Float;
    let weapon: ref<WeaponObject>;
    let wid: StatsObjectID;
    let changed: Bool;
    if !KalConfig.CalibrationEnabled() {
      return;
    }
    player.kalLastPos = pos;
    moving = speed >= KalBodyCfg.MovingSpeed() && speed < 40.0;   // >40 m/s = teleport/jazda
    if ArraySize(player.kalBodyApplied) < 4 {
      ArrayResize(player.kalBodyApplied, 4);
      player.kalBodyApplied[0] = -1.0;
      player.kalBodyApplied[1] = -1.0;
      player.kalBodyApplied[2] = -1.0;
      player.kalBodyApplied[3] = -1.0;
    }
    // wręcz: koszt staminy (redukcja = 1 − mnożnik, tylko dodatnia)
    if AbsF(cMelee - player.kalBodyApplied[0]) > 0.002 {
      staminaMult = KalMath.EffectCurve(KalBodyCfg.StaminaAt0(), KalBodyCfg.StaminaAt1(), cMelee);
      player.kalStaminaMod = KalBodyFx.Mod(stats, id, player.kalStaminaMod, gamedataStatType.StaminaCostReduction,
        gameStatModifierType.Additive, 1.0 - staminaMult, staminaMult < 1.0);
    }
    // wręcz: szybkość ataku trzymanej broni białej
    weapon = GameObject.GetActiveWeapon(player);
    if IsDefined(weapon) && WeaponObject.IsMelee(weapon.GetItemID()) {
      wid = Cast<StatsObjectID>(weapon.GetEntityID());
      changed = !player.kalMeleeHasMod || player.kalMeleeWeapon != weapon.GetEntityID() || AbsF(cMelee - player.kalBodyApplied[0]) > 0.002;
      if changed {
        if player.kalMeleeHasMod && IsDefined(player.kalMeleeMod) {
          stats.RemoveModifier(Cast<StatsObjectID>(player.kalMeleeWeapon), player.kalMeleeMod);
        }
        player.kalMeleeMod = RPGManager.CreateStatModifier(gamedataStatType.AttackSpeed, gameStatModifierType.Multiplier,
          KalMath.EffectCurve(KalBodyCfg.AttackSpeedAt0(), KalBodyCfg.AttackSpeedAt1(), cMelee));
        stats.AddModifier(wid, player.kalMeleeMod);
        player.kalMeleeWeapon = weapon.GetEntityID();
        player.kalMeleeHasMod = true;
      }
    } else {
      if player.kalMeleeHasMod && IsDefined(player.kalMeleeMod) {
        stats.RemoveModifier(Cast<StatsObjectID>(player.kalMeleeWeapon), player.kalMeleeMod);
      }
      player.kalMeleeHasMod = false;
    }
    player.kalBodyApplied[0] = cMelee;
    // skradanie: widoczność
    if AbsF(cStealth - player.kalBodyApplied[1]) > 0.002 {
      player.kalVisibilityMod = KalBodyFx.Mod(stats, id, player.kalVisibilityMod, gamedataStatType.Visibility,
        gameStatModifierType.Multiplier, KalMath.EffectCurve(KalBodyCfg.VisibilityAt0(), KalBodyCfg.VisibilityAt1(), cStealth), true);
      player.kalBodyApplied[1] = cStealth;
    }
    // odruchy: celność wrogów przeciw V w ruchu (większy TBH celu = rzadsze trafienia)
    if AbsF(cReflex - player.kalBodyApplied[2]) > 0.002 || (moving ? 1.0 : 0.0) != player.kalBodyApplied[3] {
      player.kalTbhMod = KalBodyFx.Mod(stats, id, player.kalTbhMod, gamedataStatType.TBHsBaseCoefficient,
        gameStatModifierType.Multiplier, 1.0 / KalMath.EffectCurve(KalBodyCfg.EnemyAccAt0(), KalBodyCfg.EnemyAccAt1(), cReflex), moving);
      player.kalBodyApplied[2] = cReflex;
      player.kalBodyApplied[3] = moving ? 1.0 : 0.0;
    }
    // diagnostyka: wartości statystyk po pierwszym nałożeniu (czy mnożniki mają na czym działać)
    if !player.kalBodyLogged {
      player.kalBodyLogged = true;
      KalLog.Info("CIALO staty: StaminaCostReduction=" + FloatToStringPrec(stats.GetStatValue(id, gamedataStatType.StaminaCostReduction), 3)
        + " Visibility=" + FloatToStringPrec(stats.GetStatValue(id, gamedataStatType.Visibility), 3)
        + " TBHsBaseCoefficient=" + FloatToStringPrec(stats.GetStatValue(id, gamedataStatType.TBHsBaseCoefficient), 3)
        + " ruch=" + ToString(moving));
    }
    // skradanie: czas w ukryciu blisko wroga
    KalBodyFx.HiddenTick(player);
  }

  public static func IsCrouched(player: ref<PlayerPuppet>) -> Bool {
    let psm: ref<IBlackboard> = player.GetPlayerStateMachineBlackboard();
    let s: Int32;
    if !IsDefined(psm) {
      return false;
    }
    s = psm.GetInt(GetAllBlackboardDefs().PlayerStateMachine.Locomotion);
    return s == EnumInt(gamePSMLocomotionStates.Crouch) || s == EnumInt(gamePSMLocomotionStates.CrouchSprint);
  }

  public static func HiddenTick(player: ref<PlayerPuppet>) -> Void {
    let npc: ref<NPCPuppet>;
    if player.IsInCombat() || !KalBodyFx.IsCrouched(player) {
      player.kalHiddenAcc = 0.0;
      return;
    }
    npc = GameInstance.GetTargetingSystem(player.GetGame()).GetLookAtObject(player, false, false) as NPCPuppet;
    if !IsDefined(npc) || !ScriptedPuppet.IsAlive(npc) || ScriptedPuppet.IsDefeated(npc) || !npc.IsHostile()
        || Vector4.Distance(player.GetWorldPosition(), npc.GetWorldPosition()) > KalBodyCfg.HiddenRadius() {
      return;
    }
    player.kalHiddenAcc += 0.5;
    if player.kalHiddenAcc >= 3.0 {
      player.kalHiddenAcc = 0.0;
      KalBody.Gain(player.GetGame(), KalBodyTrack.Stealth, KalBodyCfg.GainHidden(), 1.0, "ukrycie");
    }
  }
}

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  let cb: ref<KalBodyTick>;
  if !this.IsReplacer() && !this.kalBodyLoop {
    this.kalBodyLoop = true;
    cb = new KalBodyTick();
    cb.player = this;
    GameInstance.GetDelaySystem(this.GetGame()).DelayCallback(cb, 2.0, false);
  }
  return result;
}

// ---------- przyrost: wręcz (trafienia V), blok/deflect i przeżyte trafienia (trafienia w V) ----------

public abstract class KalBodyHits {

  public static func Process(hitEvent: ref<gameHitEvent>) -> Void {
    let attackData: ref<AttackData> = hitEvent.attackData;
    let attackType: gamedataAttackType;
    let instigator: ref<GameObject>;
    let player: ref<PlayerPuppet>;
    let npc: ref<NPCPuppet>;
    let now: Float;
    if hitEvent.projectionPipeline || !IsDefined(attackData) {
      return;
    }
    attackType = attackData.GetAttackType();
    instigator = attackData.GetInstigator();
    // V uderza wręcz
    player = instigator as PlayerPuppet;
    npc = hitEvent.target as NPCPuppet;
    if IsDefined(player) && IsDefined(npc) && AttackData.IsMelee(attackType) {
      if ScriptedPuppet.IsAlive(npc) && !ScriptedPuppet.IsDefeated(npc) && npc.IsHostile() && npc.kalMeleeHits < KalBodyCfg.MaxMeleeHitsPerTarget() {
        npc.kalMeleeHits += 1;
        KalBody.Gain(player.GetGame(), KalBodyTrack.Melee, KalBodyCfg.GainMeleeHit(), 1.0, "trafienie");
      }
      return;
    }
    // wróg trafia V
    player = hitEvent.target as PlayerPuppet;
    npc = instigator as NPCPuppet;
    if !IsDefined(player) || !IsDefined(npc) {
      return;
    }
    if AttackData.IsMelee(attackType) && attackData.WasDeflected() {
      KalBody.Gain(player.GetGame(), KalBodyTrack.Melee, KalBodyCfg.GainDeflect(), 1.0, "deflect");
      return;
    }
    if AttackData.IsMelee(attackType) && attackData.WasBlocked() {
      KalBody.Gain(player.GetGame(), KalBodyTrack.Melee, KalBodyCfg.GainBlock(), 1.0, "blok");
      return;
    }
    now = KalBody.Now(player.GetGame());
    if now - player.kalLastHitGain >= 2.0 && ScriptedPuppet.IsAlive(player) {
      player.kalLastHitGain = now;
      KalBody.Gain(player.GetGame(), KalBodyTrack.Reflex, KalBodyCfg.GainSurvivedHit(), 1.0, "przezyte trafienie");
    }
  }
}

@wrapMethod(DamageSystem)
private final func ProcessLocalizedDamage(hitEvent: ref<gameHitEvent>) -> Void {
  wrappedMethod(hitEvent);
  KalBodyHits.Process(hitEvent);
}

// ---------- przyrost: odruchy — pocisk wroga chybił V ----------

@wrapMethod(TargetShootComponent)
private final func HandleMissed(weaponOwner: wref<GameObject>, weapon: wref<WeaponObject>, shootAtPoint: Vector4, maxSpread: Float) -> Vector4 {
  let result: Vector4 = wrappedMethod(weaponOwner, weapon, shootAtPoint, maxSpread);
  let player: ref<PlayerPuppet> = this.GetGameObject() as PlayerPuppet;
  let shooter: ref<NPCPuppet> = weaponOwner as NPCPuppet;
  let now: Float;
  if IsDefined(player) && IsDefined(shooter) && shooter.IsHostile() {
    now = KalBody.Now(player.GetGame());
    if now - player.kalLastMissGain >= 1.0 {
      player.kalLastMissGain = now;
      KalBody.Gain(player.GetGame(), KalBodyTrack.Reflex, KalBodyCfg.GainMissed(), 1.0, "chybiony ostrzal");
    }
  }
  return result;
}

// ---------- przyrost: skradanie — obezwładnienia ----------

public abstract class KalTakedown {
  public static func Done(owner: ref<GameObject>, target: ref<GameObject>, dispose: Bool) -> Void {
    let player: ref<PlayerPuppet> = owner as PlayerPuppet;
    let npc: ref<NPCPuppet> = target as NPCPuppet;
    if !IsDefined(player) || !IsDefined(npc) || player.IsInCombat() || !npc.IsHostile() {
      return;
    }
    KalBody.Gain(player.GetGame(), KalBodyTrack.Stealth, KalBodyCfg.GainTakedown(), dispose ? KalBodyCfg.DisposeMult() : 1.0,
      dispose ? "obezwladnienie+ukrycie" : "obezwladnienie");
  }
}

@wrapMethod(TakedownExecuteTakedownEvents)
public func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  KalTakedown.Done(scriptInterface.executionOwner, this.stateMachineInitData.target, false);
}

@wrapMethod(TakedownExecuteTakedownAndDisposeEvents)
public func OnEnter(stateContext: ref<StateContext>, scriptInterface: ref<StateGameScriptInterface>) -> Void {
  wrappedMethod(stateContext, scriptInterface);
  KalTakedown.Done(scriptInterface.executionOwner, this.stateMachineInitData.target, true);
}
