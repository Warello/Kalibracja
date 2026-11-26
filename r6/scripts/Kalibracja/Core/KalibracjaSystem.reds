// KALIBRACJA — system stanu: wartości kalibracji (zapisywane w save), przyrost, komunikaty.
// Kalibracja należy do V (nie do wszczepu). Zapisywane są wyłącznie liczby — mnożniki
// statystyk są nakładane w trakcie gry (StatApplier), więc po usunięciu moda gra wraca do vanilli.

module Kalibracja.Core
import Kalibracja.Calibration.*
import Kalibracja.Progression.*
import Kalibracja.Netrunning.*

public class KalibracjaSystem extends ScriptableSystem {

  private persistent let m_initialized: Bool;
  private persistent let m_general: Float;     // sprzężenie oko–ręka (Kiroshi + wszczep dłoni)
  private persistent let m_pistol: Float;
  private persistent let m_smg: Float;
  private persistent let m_rifle: Float;
  private persistent let m_precision: Float;
  private persistent let m_shotgun: Float;
  private persistent let m_heavy: Float;
  private persistent let m_events: Int32;

  // netrunning (faza 4): sprzężenie z cyberdeckiem + podścieżki
  private persistent let m_netInitialized: Bool;
  private persistent let m_netGeneral: Float;
  private persistent let m_netTargets: Float;
  private persistent let m_netDevices: Float;
  private persistent let m_netBreach: Float;
  private persistent let m_netEvents: Int32;

  // faza 5: walka wręcz, skradanie, odruchy
  private persistent let m_bodyInitialized: Bool;
  private persistent let m_melee: Float;
  private persistent let m_stealth: Float;
  private persistent let m_reflex: Float;
  private persistent let m_bodyEvents: Int32;

  // ostatnio nałożona c_eff per klasa (nie zapisywane) — do decyzji o odświeżeniu mnożników
  private let m_lastApplied: array<Float>;

  // tryb debug (NIE zapisywany): nadpisuje c_eff wszystkich klas, prawdziwa kalibracja się nie zmienia
  private let m_dbgOverride: Bool;
  private let m_dbgValue: Float;

  public static func Get(game: GameInstance) -> ref<KalibracjaSystem> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"Kalibracja.Core.KalibracjaSystem") as KalibracjaSystem;
  }

  private func OnAttach() -> Void {
    this.m_pingIdx = 1;   // dźwięk headshota wybrany przez gracza: nr 2 (w_feedback_kill_npc_head)
    this.EnsureInit();
    KalLog.Info("Kalibracja: system uruchomiony " + this.Dump());
  }

  private func OnRestored(saveVersion: Int32, gameVersion: Int32) -> Void {
    this.EnsureInit();
    KalLog.Info("Kalibracja: wczytano save " + this.Dump());
  }

  private func EnsureInit() -> Void {
    let s: Float;
    if !this.m_initialized {
      s = KalConfig.StartCalibration();
      this.m_general = s;
      this.m_pistol = s;
      this.m_smg = s;
      this.m_rifle = s;
      this.m_precision = s;
      this.m_shotgun = s;
      this.m_heavy = s;
      this.m_initialized = true;
    }
    // netrunning startuje od zera jak broń palna (decyzja gracza), także na istniejących zapisach
    if !this.m_netInitialized {
      s = KalConfig.StartCalibration();
      this.m_netGeneral = s;
      this.m_netTargets = s;
      this.m_netDevices = s;
      this.m_netBreach = s;
      this.m_netInitialized = true;
    }
    if !this.m_bodyInitialized {
      s = KalConfig.StartCalibration();
      this.m_melee = s;
      this.m_stealth = s;
      this.m_reflex = s;
      this.m_bodyInitialized = true;
    }
    if ArraySize(this.m_lastApplied) == 0 {
      ArrayResize(this.m_lastApplied, 7);
    }
  }

  // ---------- odczyt ----------

  public func GetClass(c: KalWeaponClass) -> Float {
    switch c {
      case KalWeaponClass.Pistol: return this.m_pistol;
      case KalWeaponClass.Smg: return this.m_smg;
      case KalWeaponClass.Rifle: return this.m_rifle;
      case KalWeaponClass.Precision: return this.m_precision;
      case KalWeaponClass.Shotgun: return this.m_shotgun;
      case KalWeaponClass.Heavy: return this.m_heavy;
      default: return 0.0;
    }
  }

  public func GetGeneral() -> Float {
    if this.m_dbgOverride {
      return this.m_dbgValue;
    }
    return this.m_general;
  }

  // Wartość do wyświetlenia dla klasy: sama ścieżka klasy (nadpisana w trybie testowym)
  public func GetClassDisplay(c: KalWeaponClass) -> Float {
    if this.m_dbgOverride {
      return this.m_dbgValue;
    }
    return this.GetClass(c);
  }

  public static func NextLevelName(c: Float) -> String {
    if c < 0.20 { return "Wstępna"; }
    if c < 0.40 { return "Dostrojona"; }
    if c < 0.60 { return "Zsynchronizowana"; }
    if c < 0.85 { return "Pełne sprzężenie"; }
    return "";
  }

  public func GetEffective(c: KalWeaponClass) -> Float {
    let w: Float = KalConfig.GeneralWeight();
    if Equals(c, KalWeaponClass.None) {
      return 0.0;
    }
    if this.m_dbgOverride {
      return this.m_dbgValue;
    }
    return w * this.m_general + (1.0 - w) * this.GetClass(c);
  }

  // ---------- netrunning (faza 4) ----------

  public func GetNet(t: KalNetTrack) -> Float {
    switch t {
      case KalNetTrack.Targets: return this.m_netTargets;
      case KalNetTrack.Devices: return this.m_netDevices;
      case KalNetTrack.Breach: return this.m_netBreach;
      default: return 0.0;
    }
  }

  // Sprzężenie z cyberdeckiem (ogólne); w trybie testowym nadpisane
  public func GetNetGeneral() -> Float {
    return this.m_dbgOverride ? this.m_dbgValue : this.m_netGeneral;
  }

  public func GetNetDisplay(t: KalNetTrack) -> Float {
    return this.m_dbgOverride ? this.m_dbgValue : this.GetNet(t);
  }

  public func GetNetEffective(t: KalNetTrack) -> Float {
    let w: Float = KalConfig.GeneralWeight();
    if Equals(t, KalNetTrack.None) {
      return 0.0;
    }
    if this.m_dbgOverride {
      return this.m_dbgValue;
    }
    return w * this.m_netGeneral + (1.0 - w) * this.GetNet(t);
  }

  public static func NetTrackName(t: KalNetTrack) -> String {
    switch t {
      case KalNetTrack.Targets: return "cele";
      case KalNetTrack.Devices: return "urządzenia";
      case KalNetTrack.Breach: return "breach";
      default: return "-";
    }
  }

  public func AddNetGain(t: KalNetTrack, b: Float, ctx: Float) -> Void {
    let before: Float;
    let after: Float;
    let m: Float = MinF(ctx, KalConfig.ContextMultCap());
    if !KalConfig.CalibrationEnabled() || Equals(t, KalNetTrack.None) || b <= 0.0 {
      return;
    }
    before = this.GetNetEffective(t);
    this.m_netGeneral += b * m * (1.0 - this.m_netGeneral);
    switch t {
      case KalNetTrack.Targets: this.m_netTargets += b * m * (1.0 - this.m_netTargets); break;
      case KalNetTrack.Devices: this.m_netDevices += b * m * (1.0 - this.m_netDevices); break;
      case KalNetTrack.Breach: this.m_netBreach += b * m * (1.0 - this.m_netBreach); break;
    }
    this.m_netEvents += 1;
    after = this.GetNetEffective(t);
    if NotEquals(KalibracjaSystem.LevelName(before), KalibracjaSystem.LevelName(after)) {
      this.Notify("Cyberdeck: sprzężenie — " + KalibracjaSystem.NetTrackName(t) + ": " + KalibracjaSystem.LevelName(after));
    }
    KalLog.Info("NET +" + KalibracjaSystem.NetTrackName(t) + " b=" + FloatToStringPrec(b * m, 4) + " " + this.DumpNet());
    // efekty breachu (statystyki V) i progi perków netrunnera
    KalNetHooks.Refresh(this.GetGameInstance());
    if this.m_netEvents % 5 == 0 {
      KalPerks.RefreshLocal(this.GetGameInstance());
    }
  }

  // ---------- faza 5: walka wręcz, skradanie, odruchy ----------

  public func GetBody(t: KalBodyTrack) -> Float {
    if this.m_dbgOverride {
      return this.m_dbgValue;
    }
    switch t {
      case KalBodyTrack.Melee: return this.m_melee;
      case KalBodyTrack.Stealth: return this.m_stealth;
      case KalBodyTrack.Reflex: return this.m_reflex;
      default: return 0.0;
    }
  }

  public static func BodyTrackName(t: KalBodyTrack) -> String {
    switch t {
      case KalBodyTrack.Melee: return "walka wręcz";
      case KalBodyTrack.Stealth: return "skradanie";
      case KalBodyTrack.Reflex: return "odruchy";
      default: return "-";
    }
  }

  public func AddBodyGain(t: KalBodyTrack, b: Float, ctx: Float, why: String) -> Void {
    let before: Float;
    let after: Float;
    let m: Float = MinF(ctx, KalConfig.ContextMultCap());
    if !KalConfig.CalibrationEnabled() || Equals(t, KalBodyTrack.None) || b <= 0.0 {
      return;
    }
    before = this.GetBody(t);
    switch t {
      case KalBodyTrack.Melee: this.m_melee += b * m * (1.0 - this.m_melee); break;
      case KalBodyTrack.Stealth: this.m_stealth += b * m * (1.0 - this.m_stealth); break;
      case KalBodyTrack.Reflex: this.m_reflex += b * m * (1.0 - this.m_reflex); break;
    }
    this.m_bodyEvents += 1;
    after = this.GetBody(t);
    if NotEquals(KalibracjaSystem.LevelName(before), KalibracjaSystem.LevelName(after)) {
      this.Notify("Kalibracja — " + KalibracjaSystem.BodyTrackName(t) + ": " + KalibracjaSystem.LevelName(after));
    }
    KalLog.Info("CIALO +" + KalibracjaSystem.BodyTrackName(t) + " (" + why + ") b=" + FloatToStringPrec(b * m, 4) + " " + this.DumpBody());
    if this.m_bodyEvents % 5 == 0 {
      KalPerks.RefreshLocal(this.GetGameInstance());   // progi perków WR/SK/OD
    }
  }

  public func DumpBody() -> String {
    return "wrecz=" + FloatToStringPrec(this.m_melee, 4)
      + " skradanie=" + FloatToStringPrec(this.m_stealth, 4)
      + " odruchy=" + FloatToStringPrec(this.m_reflex, 4)
      + " zdarzen=" + ToString(this.m_bodyEvents);
  }

  public func DumpNet() -> String {
    return "cyberdeck=" + FloatToStringPrec(this.m_netGeneral, 4)
      + " cele=" + FloatToStringPrec(this.m_netTargets, 4)
      + " urz=" + FloatToStringPrec(this.m_netDevices, 4)
      + " breach=" + FloatToStringPrec(this.m_netBreach, 4)
      + " zdarzen=" + ToString(this.m_netEvents);
  }

  // ---------- debug (wywoływane z okna CET: bin\x64\plugins\cyber_engine_tweaks\mods\KalibracjaDebug) ----------

  public func DebugSetOverride(enabled: Bool, value: Float) -> Void {
    let player: ref<PlayerPuppet>;
    this.m_dbgOverride = enabled;
    this.m_dbgValue = ClampF(value, 0.0, KalConfig.DebugMaxCalibration());
    player = GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject() as PlayerPuppet;
    if IsDefined(player) {
      KalPlayer.Applier(player).Refresh(player);
      KalPerks.Refresh(player);   // progi perków 🔁 broni palnej i netrunningu
      KalNetHooks.Refresh(this.GetGameInstance());
    }
  }

  public func DebugIsOverride() -> Bool = this.m_dbgOverride

  // ---------- panel kalibracji: rozwinięta sekcja (0 broń palna, 1 netrunning, 2 ciało, -1 żadna; nie w save) ----------

  private let m_panelSection: Int32;

  public func PanelSection() -> Int32 = this.m_panelSection

  public func SetPanelSection(i: Int32) -> Void {
    this.m_panelSection = i;
  }

  // ---------- dźwięk headshota (wybór w oknie CET) ----------

  private let m_pingIdx: Int32 = 1;

  public func PingIndex() -> Int32 = this.m_pingIdx

  public func DebugSetPing(i: Int32) -> Void {
    this.m_pingIdx = Clamp(i, 0, KalPing.Count() - 1);
  }

  public func DebugPingName(i: Int32) -> String = NameToString(KalPing.Name(i))

  public func DebugPlayPing(i: Int32) -> Void {
    let player: ref<GameObject> = GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject();
    if IsDefined(player) {
      GameObject.PlaySoundEvent(player, KalPing.Name(i));
    }
  }

  // Gracz wybrał nr 2 (w_feedback_kill_npc_head) i poprosił „trochę głośniej”. Głośności zdarzenia dźwiękowego
  // nie da się ustawić ze skryptu, więc nakładamy je dwa razy (dwie instancje = wyraźnie głośniej).
  public func PlayHeadshotPing() -> Void {
    let i: Int32 = 0;
    if KalConfig.HeadshotPing() {
      while i < KalConfig.HeadshotPingLayers() {
        this.DebugPlayPing(this.m_pingIdx);
        i += 1;
      }
    }
  }

  public func DebugDumpPerks() -> Int32 {
    let player: ref<PlayerPuppet> = GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject() as PlayerPuppet;
    if !IsDefined(player) {
      return 0;
    }
    return KalPerkDump.Run(player);
  }

  public func DebugInfo() -> String {
    let player: ref<PlayerPuppet> = GameInstance.GetPlayerSystem(this.GetGameInstance()).GetLocalPlayerMainGameObject() as PlayerPuppet;
    let weapon: ref<WeaponObject>;
    let cls: KalWeaponClass = KalWeaponClass.None;
    let c: Float;
    let s: String = "Prawdziwa kalibracja (save):\n" + this.Dump() + "\n\n";
    if IsDefined(player) {
      weapon = GameObject.GetActiveWeapon(player);
      cls = KalWeapons.ClassOf(weapon);
    }
    if Equals(cls, KalWeaponClass.None) {
      return s + "W ręce: brak broni palnej";
    }
    c = this.GetEffective(cls);
    return s + "W ręce: " + TDBID.ToStringDEBUG(ItemID.GetTDBID(weapon.GetItemID())) + " (" + KalWeapons.ClassName(cls) + ")\n"
      + "c_eff = " + FloatToStringPrec(c, 3) + (this.m_dbgOverride ? "  [NADPISANE]" : "") + "  poziom: " + KalibracjaSystem.LevelName(c) + "\n"
      + "rozrzut x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Spread, c), 2)
      + "   odrzut x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Recoil, c), 2)
      + "   sway x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Sway, c), 2) + "\n"
      + "celowanie x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Ads, c), 2)
      + "   przeladowanie x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Reload, c), 2)
      + "   dobycie x" + FloatToStringPrec(KalSlotModifiers.ValueFor(KalStatGroup.Equip, c), 2);
  }

  public func Dump() -> String {
    return "ogolna=" + FloatToStringPrec(this.m_general, 4)
      + " pist=" + FloatToStringPrec(this.m_pistol, 4)
      + " pm=" + FloatToStringPrec(this.m_smg, 4)
      + " karab=" + FloatToStringPrec(this.m_rifle, 4)
      + " prec=" + FloatToStringPrec(this.m_precision, 4)
      + " strz=" + FloatToStringPrec(this.m_shotgun, 4)
      + " ciezka=" + FloatToStringPrec(this.m_heavy, 4)
      + " zdarzen=" + ToString(this.m_events)
      + " | " + this.DumpNet()
      + " | " + this.DumpBody();
  }

  public static func LevelName(c: Float) -> String {
    if c < 0.20 { return "Niekalibrowany"; }
    if c < 0.40 { return "Wstępna"; }
    if c < 0.60 { return "Dostrojona"; }
    if c < 0.85 { return "Zsynchronizowana"; }
    return "Pełne sprzężenie";
  }

  // ---------- przyrost ----------

  // b = bazowy przyrost zdarzenia, ctx = mnożnik kontekstu (dystans itd.)
  public func AddGain(c: KalWeaponClass, b: Float, ctx: Float) -> Void {
    let before: Float;
    let after: Float;
    let m: Float = MinF(ctx, KalConfig.ContextMultCap());
    if !KalConfig.CalibrationEnabled() || Equals(c, KalWeaponClass.None) || b <= 0.0 {
      return;
    }
    before = this.GetEffective(c);
    this.m_general += b * m * (1.0 - this.m_general);
    switch c {
      case KalWeaponClass.Pistol: this.m_pistol += b * m * (1.0 - this.m_pistol); break;
      case KalWeaponClass.Smg: this.m_smg += b * m * (1.0 - this.m_smg); break;
      case KalWeaponClass.Rifle: this.m_rifle += b * m * (1.0 - this.m_rifle); break;
      case KalWeaponClass.Precision: this.m_precision += b * m * (1.0 - this.m_precision); break;
      case KalWeaponClass.Shotgun: this.m_shotgun += b * m * (1.0 - this.m_shotgun); break;
      case KalWeaponClass.Heavy: this.m_heavy += b * m * (1.0 - this.m_heavy); break;
    }
    this.m_events += 1;
    after = this.GetEffective(c);

    if NotEquals(KalibracjaSystem.LevelName(before), KalibracjaSystem.LevelName(after)) {
      this.Notify("Kiroshi: sprzężenie — " + KalWeapons.ClassName(c) + ": " + KalibracjaSystem.LevelName(after));
    }
    if this.m_events % 25 == 0 {
      KalLog.Info("Kalibracja stan " + this.Dump());
    }
    if this.m_events % 10 == 0 {
      KalPerks.RefreshLocal(this.GetGameInstance());   // czy kalibracja przekroczyła próg perka 🔁
    }
  }

  // ---------- odświeżanie mnożników ----------

  public func NeedsReapply(c: KalWeaponClass) -> Bool {
    let idx: Int32 = EnumInt(c);
    if idx <= 0 || idx >= ArraySize(this.m_lastApplied) {
      return false;
    }
    return AbsF(this.GetEffective(c) - this.m_lastApplied[idx]) >= KalConfig.ReapplyThreshold();
  }

  public func MarkApplied(c: KalWeaponClass) -> Void {
    let idx: Int32 = EnumInt(c);
    if idx > 0 && idx < ArraySize(this.m_lastApplied) {
      this.m_lastApplied[idx] = this.GetEffective(c);
    }
  }

  // ---------- komunikat na ekranie ----------

  public func Notify(text: String) -> Void {
    let msg: SimpleScreenMessage;
    if !KalConfig.Notifications() {
      return;
    }
    msg.isShown = true;
    msg.duration = 4.0;
    msg.message = text;
    GameInstance.GetBlackboardSystem(this.GetGameInstance()).Get(GetAllBlackboardDefs().UI_Notifications)
      .SetVariant(GetAllBlackboardDefs().UI_Notifications.WarningMessage, ToVariant(msg), true);
    KalLog.Info("Komunikat: " + text);
  }
}
