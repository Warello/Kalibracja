// KALIBRACJA — kamienie milowe Kiroshi (ścieżka ogólna, plan 1.3). Decyzje gracza 2026-11-25:
//   25% Analiza sylwetki    — skaner (Tab) opisuje pancerz głowy, tułowia i kończyn celu, słowami;
//   50% Mapa słabych punktów — skaner dopisuje, które strefy przebije broń w ręce (wskaźniki na HUD — klamry
//                              wokół głowy — usunięte na prośbę gracza; modelu głowy/serca nie da się podświetlić ze skryptu);
//   75% Kompensacja serii    — perk „Strzelec wyborowy” odblokowany progiem (Progression\PerkRules.reds);
//   90% Pełne sprzężenie     — magnetyzm pocisku: po 0,5 s celowania w głowę trafienie tuż obok (szyja,
//                              góra tułowia) liczy się jako w głowę (Damage\HitInterceptor.reds).
// Progi liczone z ogólnej kalibracji (sprzężenie oko–ręka); suwak debug CET je nadpisuje.

module Kalibracja.Milestones
import Kalibracja.Core.*
import Kalibracja.Calibration.*
import Kalibracja.Damage.*

public abstract class KalMilestone {
  public static func Silhouette() -> Float = 0.25
  public static func WeakPoints() -> Float = 0.50
  public static func Burst() -> Float = 0.75
  public static func Lock() -> Float = 0.90

  public static func Has(game: GameInstance, threshold: Float) -> Bool {
    let sys: ref<KalibracjaSystem> = KalibracjaSystem.Get(game);
    return KalConfig.CalibrationEnabled() && IsDefined(sys) && sys.GetGeneral() >= threshold;
  }

  public static func Now(game: GameInstance) -> Float {
    return EngineTime.ToFloat(GameInstance.GetSimTime(game));
  }
}

// ---------- pancerz stref: to, co Kiroshi wie o celu ----------

// Pancerz zmierzony przy trafieniach (indeks = grupa stref 0 głowa / 1 tułów / 2 kończyny; wartość A+1, 0 = nieznany)
@addField(NPCPuppet)
public let kalArmorSeen: array<Int32>;

public abstract class KalSilhouette {

  public static func GroupZone(g: Int32) -> EHitReactionZone {
    switch g {
      case 0: return EHitReactionZone.Head;
      case 1: return EHitReactionZone.ChestLeft;
      default: return EHitReactionZone.LegLeft;
    }
  }

  public static func Learn(npc: ref<NPCPuppet>, g: Int32, a: Int32) -> Void {
    if !IsDefined(npc) || g < 0 || g > 2 || a < 0 {
      return;
    }
    if ArraySize(npc.kalArmorSeen) < 3 {
      ArrayResize(npc.kalArmorSeen, 3);
    }
    npc.kalArmorSeen[g] = a + 1;
  }

  // Szacunek z sylwetki (typ i ranga celu), zanim padnie pierwszy strzał w daną strefę
  public static func Estimate(npc: ref<NPCPuppet>, g: Int32) -> Int32 {
    let r: gamedataNPCRarity = npc.GetNPCRarity();
    let elite: Bool = Equals(r, gamedataNPCRarity.Elite) || Equals(r, gamedataNPCRarity.Officer) || Equals(r, gamedataNPCRarity.Boss);
    let maxtac: Bool = Equals(r, gamedataNPCRarity.MaxTac);
    if npc.IsMechanical() {
      return 3;
    }
    switch g {
      case 0:
        return maxtac ? 2 : (elite ? 1 : 0);
      case 1:
        if maxtac { return 3; }
        if elite { return 2; }
        return Equals(r, gamedataNPCRarity.Trash) || Equals(r, gamedataNPCRarity.Weak) ? 0 : 1;
      default:
        return maxtac ? 2 : (elite ? 1 : 0);
    }
  }

  // Pancerz strefy teraz (zmierzony albo szacowany), po odstrzelonych płytach
  public static func Armor(npc: ref<NPCPuppet>, g: Int32, out known: Bool) -> Int32 {
    let a: Int32 = -1;
    if ArraySize(npc.kalArmorSeen) >= 3 {
      a = npc.kalArmorSeen[g] - 1;
    }
    known = a >= 0;
    if !known {
      a = KalSilhouette.Estimate(npc, g);
    }
    return Max(0, a - KalNpcWounds.ArmorLoss(npc, KalSilhouette.GroupZone(g)));
  }

  public static func ArmorNow(npc: ref<NPCPuppet>, g: Int32) -> Int32 {
    let known: Bool;
    return KalSilhouette.Armor(npc, g, known);
  }

  public static func Word(a: Int32) -> String {
    switch a {
      case 0: return "bez osłony";
      case 1: return "lekka osłona";
      case 2: return "ciężki pancerz";
      case 3: return "płyta / metal";
      default: return "pancerz wspomagany";
    }
  }

  public static func GroupName(g: Int32) -> String {
    switch g {
      case 0: return "Głowa";
      case 1: return "Tułów";
      default: return "Kończyny";
    }
  }

  // Słowny stan celu do skanera (zamiast paska HP nad głową) — bez Kamieni Kiroshi, zawsze.
  public static func WoundStatus(npc: ref<NPCPuppet>) -> String {
    let fem: Bool = Equals(npc.GetResolvedGenderName(), n"Female");
    let pct: Float = GameInstance.GetStatPoolsSystem(npc.GetGame()).GetStatPoolValue(Cast<StatsObjectID>(npc.GetEntityID()), gamedataStatPoolType.Health, true);
    let both: Int32 = KalWound.LegLeft() | KalWound.LegRight();
    let s: String;
    let lvl: Int32;
    let now: Float = KalNpcWounds.Now(npc);
    // Maszyny (mechy, drony, androidy): uszkodzenia zamiast ran, tylko z HP
    if npc.IsMechanical() {
      if !ScriptedPuppet.IsAlive(npc) || ScriptedPuppet.IsDefeated(npc) {
        return "STAN: zniszczony";
      }
      if pct >= 95.0 { return "STAN: bez uszkodzeń"; }
      if pct >= 70.0 { return "STAN: lekko uszkodzony"; }
      if pct >= 40.0 { return "STAN: uszkodzony"; }
      return pct >= 15.0 ? "STAN: ciężko uszkodzony" : "STAN: bliski zniszczenia";
    }
    if !ScriptedPuppet.IsAlive(npc) {
      return "STAN: " + (fem ? "martwa" : "martwy");
    }
    if ScriptedPuppet.IsDefeated(npc) {
      return "STAN: " + (fem ? "nieprzytomna" : "nieprzytomny");
    }
    // Ogólne słowo = gorsza z dwóch ocen: HP i rany (trafienie w kończynę prawie nie zabiera HP).
    // 0 bez ran, 1 draśnięty, 2 ranny, 3 ciężko ranny, 4 umierający, 5 unieszkodliwiony
    if pct >= 95.0 {
      lvl = 0;
    } else {
      if pct >= 70.0 {
        lvl = 1;
      } else {
        if pct >= 40.0 {
          lvl = 2;
        } else {
          lvl = pct >= 15.0 ? 3 : 4;
        }
      }
    }
    if (npc.kalWounds & (both | KalWound.Arm() | KalWound.Concussion())) != 0 {
      lvl = Max(lvl, 2);
    }
    if KalNpcWounds.Has(npc, KalWound.Down()) {
      lvl = 5;
    }
    switch lvl {
      case 0: s = "bez ran"; break;
      case 1: s = fem ? "draśnięta" : "draśnięty"; break;
      case 2: s = fem ? "ranna" : "ranny"; break;
      case 3: s = fem ? "ciężko ranna" : "ciężko ranny"; break;
      case 4: s = fem ? "umierająca" : "umierający"; break;
      default: s = fem ? "unieszkodliwiona" : "unieszkodliwiony";
    }
    // Rany opisane skutkiem
    if (npc.kalWounds & both) == both {
      s += " · nie ustoi na nogach";
    } else {
      if KalNpcWounds.Has(npc, KalWound.LegLeft()) {
        s += " · kuleje na lewą nogę";
      }
      if KalNpcWounds.Has(npc, KalWound.LegRight()) {
        s += " · kuleje na prawą nogę";
      }
    }
    if KalNpcWounds.Has(npc, KalWound.Arm()) {
      s += IsDefined(GameObject.GetActiveWeapon(npc)) ? " · ranna ręka" : (fem ? " · rozbrojona" : " · rozbrojony");
    }
    if KalNpcWounds.Has(npc, KalWound.Concussion()) && now - npc.kalLastConcussion < 8.0 {
      s += fem ? " · ogłuszona" : " · ogłuszony";
    }
    if !KalNpcWounds.Has(npc, KalWound.Down()) && StatusEffectSystem.ObjectHasStatusEffect(npc, t"BaseStatusEffect.Knockdown") {
      s += " · leży";
    }
    return "STAN: " + s;
  }

  // Opis do skanera
  public static func Describe(player: ref<PlayerPuppet>, npc: ref<NPCPuppet>) -> String {
    let s: String = "KIROSHI · ANALIZA SYLWETKI";
    let g: Int32 = 0;
    let a: Int32;
    let known: Bool;
    let weapon: ref<WeaponObject> = GameObject.GetActiveWeapon(player);
    let p: Int32 = KalWeapons.Penetration(weapon, null, Vector4.Distance(player.GetWorldPosition(), npc.GetWorldPosition()));
    let yes: String = "";
    let no: String = "";
    while g < 3 {
      a = KalSilhouette.Armor(npc, g, known);
      s += "\n" + KalSilhouette.GroupName(g) + ": " + KalSilhouette.Word(a)
        + (known ? "" : " (szacunek)")
        + (KalNpcWounds.ArmorLoss(npc, KalSilhouette.GroupZone(g)) > 0 ? ", płyta pęknięta" : "");
      if p > 0 {
        if p > a {
          yes += (StrLen(yes) > 0 ? ", " : "") + StrLower(KalSilhouette.GroupName(g));
        } else {
          no += (StrLen(no) > 0 ? ", " : "") + StrLower(KalSilhouette.GroupName(g));
        }
      }
      g += 1;
    }
    // Mapa słabych punktów (50%): co przebije broń w ręce
    if p > 0 && KalMilestone.Has(player.GetGame(), KalMilestone.WeakPoints()) {
      s += "\nSŁABE PUNKTY · broń w ręce przebija: " + (StrLen(yes) > 0 ? yes : "nic");
      if StrLen(no) > 0 {
        s += "; nie przebija: " + no;
      }
    }
    return s;
  }
}

// ---------- głowa pod celownikiem ----------

public abstract class KalAim {

  public static func HeadPos(npc: ref<NPCPuppet>, out pos: Vector4) -> Bool {
    let t: WorldTransform;
    let slots: ref<SlotComponent> = npc.GetSlotComponent();
    if IsDefined(slots) && slots.GetSlotTransform(n"Head", t) {
      pos = WorldPosition.ToVector4(WorldTransform.GetWorldPosition(t));
      return true;
    }
    return false;
  }

  // Wróg, w którego celuje V (żywy, nie powalony, nie boss) — albo null
  public static func Target(player: ref<PlayerPuppet>) -> ref<NPCPuppet> {
    let npc: ref<NPCPuppet> = GameInstance.GetTargetingSystem(player.GetGame()).GetLookAtObject(player, true, false) as NPCPuppet;
    if !IsDefined(npc) || !ScriptedPuppet.IsAlive(npc) || ScriptedPuppet.IsDefeated(npc) || npc.IsBoss() || npc.IsMechanical() {
      return null;
    }
    return npc;
  }

  // 0 = głowa, 1 = tułów, -1 = coś innego (z odległości punktu pod celownikiem od głowy)
  public static func AimGroup(player: ref<PlayerPuppet>, npc: ref<NPCPuppet>) -> Int32 {
    let head: Vector4;
    let look: Vector4;
    let dz: Float;
    let flat: Float;
    if !KalAim.HeadPos(npc, head) {
      return -1;
    }
    look = GameInstance.GetTargetingSystem(player.GetGame()).GetLookAtPosition(player, true, false);
    if Vector4.Distance(look, head) <= 0.22 {
      return 0;
    }
    dz = head.Z - look.Z;
    flat = Vector4.Distance2D(look, head);
    if dz >= 0.22 && dz <= 0.75 && flat <= 0.35 {
      return 1;
    }
    return -1;
  }
}

// ---------- pętla celownika: licznik celowania w głowę (dla magnetyzmu pocisku, bez wskaźników na HUD) ----------
// Wskaźniki (klamry wokół głowy, „SŁABY PUNKT”, „SPRZĘŻENIE”) usunięte 2026-11-25 na prośbę gracza:
// bez podświetlenia samego modelu głowy/serca nie mają sensu, a tego nie da się zrobić ze skryptu.

@addField(PlayerPuppet)
public let kalAimNpc: wref<NPCPuppet>;

@addField(PlayerPuppet)
public let kalHeadSince: Float;

@addField(PlayerPuppet)
public let kalAimLoop: Bool;

public class KalAimTick extends DelayCallback {
  public let player: wref<PlayerPuppet>;

  public func Call() -> Void {
    let p: ref<PlayerPuppet> = this.player;
    if !IsDefined(p) {
      return;
    }
    KalAimWatch.Tick(p);
    GameInstance.GetDelaySystem(p.GetGame()).DelayCallback(this, 0.05, false);
  }
}

public abstract class KalAimWatch {

  public static func LockTime() -> Float = 0.5

  public static func Start(player: ref<PlayerPuppet>) -> Void {
    let cb: ref<KalAimTick>;
    if player.kalAimLoop {
      return;
    }
    player.kalAimLoop = true;
    player.kalHeadSince = -1.0;
    cb = new KalAimTick();
    cb.player = player;
    GameInstance.GetDelaySystem(player.GetGame()).DelayCallback(cb, 1.0, false);
  }

  // Licznik celowania w głowę dla magnetyzmu pocisku (kamień 90%). Podświetlenie głowy (HOLO) usunięte 2026-11-26
  // na prośbę gracza („nie jest potrzebne”); plik odłożony w _Kalibracja\wylaczone\WeakPointHolo.reds.off.
  public static func Tick(player: ref<PlayerPuppet>) -> Void {
    let game: GameInstance = player.GetGame();
    let weapon: ref<WeaponObject>;
    let npc: ref<NPCPuppet>;
    let group: Int32 = -1;
    if !KalMilestone.Has(game, KalMilestone.Lock()) {
      player.kalHeadSince = -1.0;
      return;
    }
    weapon = GameObject.GetActiveWeapon(player);
    if NotEquals(KalWeapons.ClassOf(weapon), KalWeaponClass.None) {
      npc = KalAim.Target(player);
    }
    if IsDefined(npc) {
      group = KalAim.AimGroup(player, npc);
    }
    if group == 0 {
      if !IsDefined(player.kalAimNpc) || player.kalAimNpc != npc || player.kalHeadSince < 0.0 {
        player.kalAimNpc = npc;
        player.kalHeadSince = KalMilestone.Now(game);
      }
    } else {
      player.kalHeadSince = -1.0;
    }
  }

  // Magnetyzm pocisku (kamień 90%): czy trafienie w `hitPos` przyciągnąć do głowy
  public static func MagnetToHead(player: ref<PlayerPuppet>, npc: ref<NPCPuppet>, hitPos: Vector4) -> Bool {
    let head: Vector4;
    if !KalMilestone.Has(player.GetGame(), KalMilestone.Lock()) {
      return false;
    }
    if !IsDefined(player.kalAimNpc) || player.kalAimNpc != npc || player.kalHeadSince < 0.0 {
      return false;
    }
    if KalMilestone.Now(player.GetGame()) - player.kalHeadSince < KalAimWatch.LockTime() {
      return false;
    }
    return KalAim.HeadPos(npc, head) && Vector4.Distance(hitPos, head) <= 0.45;
  }
}

@wrapMethod(PlayerPuppet)
protected cb func OnGameAttached() -> Bool {
  let result: Bool = wrappedMethod();
  if !this.IsReplacer() {
    KalAimWatch.Start(this);
  }
  return result;
}

// ---------- skaner: Analiza sylwetki (kamień 25%) ----------

@addField(ScannerNPCBodyGameController)
private let kalSilhouette: wref<inkText>;

@addMethod(ScannerNPCBodyGameController)
private func KalUpdateSilhouette() -> Void {
  let player: ref<PlayerPuppet> = this.GetPlayerControlledObject() as PlayerPuppet;
  let id: EntityID;
  let npc: ref<NPCPuppet>;
  let parent: wref<inkCompoundWidget>;
  let t: ref<inkText>;
  let txt: String;
  if !IsDefined(player) {
    return;
  }
  id = GameInstance.GetBlackboardSystem(player.GetGame()).Get(GetAllBlackboardDefs().UI_Scanner).GetEntityID(GetAllBlackboardDefs().UI_Scanner.ScannedObject);
  npc = GameInstance.FindEntityByID(player.GetGame(), id) as NPCPuppet;
  if !IsDefined(this.kalSilhouette) {
    parent = inkWidgetRef.Get(this.m_factionText).GetParentWidget() as inkCompoundWidget;
    if !IsDefined(parent) {
      return;
    }
    t = new inkText();
    t.SetName(n"KalibracjaSylwetka");
    t.SetFontFamily("base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily");
    t.SetFontStyle(n"Medium");
    t.SetFontSize(30);
    t.SetStyle(r"base\\gameplay\\gui\\common\\main_colors.inkstyle");
    t.BindProperty(n"tintColor", n"MainColors.Blue");
    t.SetWrapping(true, 620.0);
    t.SetMargin(inkMargin(0.0, 16.0, 0.0, 0.0));
    t.Reparent(parent);
    this.kalSilhouette = t;
  }
  txt = "";
  if IsDefined(npc) && KalConfig.ScannerWoundStatus() {
    txt = KalSilhouette.WoundStatus(npc);
  }
  if IsDefined(npc) && KalMilestone.Has(player.GetGame(), KalMilestone.Silhouette()) {
    txt += (StrLen(txt) > 0 ? "\n" : "") + KalSilhouette.Describe(player, npc);
  }
  this.kalSilhouette.SetText(txt);
  this.kalSilhouette.SetVisible(StrLen(txt) > 0);
}

@wrapMethod(ScannerNPCBodyGameController)
protected cb func OnFactionChanged(value: Variant) -> Bool {
  let result: Bool = wrappedMethod(value);
  this.KalUpdateSilhouette();
  return result;
}
