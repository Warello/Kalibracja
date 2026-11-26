// KALIBRACJA — panel kalibracji w menu Postać → Statystyki (wcześniej zamiast drzewek perków).
// Ekran perków (NewPerksCategoriesGameController, menu "new_perks") i tak jest wyłączany w fazie 3,
// więc jego elementy ukrywamy, a w to miejsce budujemy w kodzie własny panel (ink, czcionki i kolory gry).
// Bez liczb: paski z progami, poziom słowny i nazwa następnego progu.

module Kalibracja.UI
import Kalibracja.Core.*
import Kalibracja.Calibration.*
import Kalibracja.Milestones.*

public abstract class KalUi {
  public static func Font() -> String = "base\\gameplay\\gui\\fonts\\raj\\raj.inkfontfamily"
  public static func Style() -> ResRef = r"base\\gameplay\\gui\\common\\main_colors.inkstyle"

  public static func Text(parent: ref<inkCompoundWidget>, text: String, size: Int32, color: CName, x: Float, y: Float, opt upper: Bool, opt style: CName) -> ref<inkText> {
    let t: ref<inkText> = new inkText();
    t.SetFontFamily(KalUi.Font());
    t.SetFontStyle(IsNameValid(style) ? style : n"Medium");
    t.SetFontSize(size);
    if upper {
      t.SetLetterCase(textLetterCase.UpperCase);
    }
    t.SetStyle(KalUi.Style());
    t.BindProperty(n"tintColor", color);
    t.SetAnchor(inkEAnchor.TopLeft);
    t.SetMargin(inkMargin(x, y, 0.0, 0.0));
    t.SetText(text);
    t.Reparent(parent);
    return t;
  }

  public static func Rect(parent: ref<inkCompoundWidget>, x: Float, y: Float, w: Float, h: Float, color: CName, opacity: Float) -> ref<inkRectangle> {
    let r: ref<inkRectangle> = new inkRectangle();
    r.SetAnchor(inkEAnchor.TopLeft);
    r.SetMargin(inkMargin(x, y, 0.0, 0.0));
    r.SetSize(w, h);
    r.SetStyle(KalUi.Style());
    r.BindProperty(n"tintColor", color);
    r.SetOpacity(opacity);
    r.Reparent(parent);
    return r;
  }

  // Pasek kalibracji: tło, wypełnienie, znaczniki progów poziomów (0.2 / 0.4 / 0.6 / 0.85)
  public static func Bar(parent: ref<inkCompoundWidget>, x: Float, y: Float, w: Float, c: Float, locked: Bool) -> Void {
    let h: Float = 22.0;
    let fill: Float = ClampF(c, 0.0, 1.0) * w;
    KalUi.Rect(parent, x, y, w, h, n"MainColors.PanelDarkRed", locked ? 0.25 : 0.55);
    if !locked && fill > 0.0 {
      KalUi.Rect(parent, x, y, fill, h, n"MainColors.Blue", 0.95);
    }
    KalUi.Rect(parent, x + 0.20 * w, y - 6.0, 3.0, h + 12.0, n"MainColors.Grey", 0.7);
    KalUi.Rect(parent, x + 0.40 * w, y - 6.0, 3.0, h + 12.0, n"MainColors.Grey", 0.7);
    KalUi.Rect(parent, x + 0.60 * w, y - 6.0, 3.0, h + 12.0, n"MainColors.Grey", 0.7);
    KalUi.Rect(parent, x + 0.85 * w, y - 6.0, 3.0, h + 12.0, n"MainColors.Grey", 0.7);
  }

  // Szerokość lewej kolumny — na ekranie Statystyk środek zajmuje model V, więc kolumna kończy się przed nim
  public static func ColumnWidth() -> Float = 1240.0

  // Odstęp między wierszami (zwarty — od fazy 4 kolumna mieści broń palną i netrunning)
  public static func RowPitch() -> Float = 104.0

  // Wiersz: nazwa i poziom słowny („Wstępna › Dostrojona”) w jednej linii, pod nimi pasek
  public static func Row(parent: ref<inkCompoundWidget>, y: Float, name: String, c: Float, inHand: Bool) -> Void {
    let nextName: String = KalibracjaSystem.NextLevelName(c);
    KalUi.Text(parent, name, 40, inHand ? n"MainColors.Yellow" : n"MainColors.Red", 0.0, y, true, n"Semi-Bold");
    if inHand {
      KalUi.Text(parent, "W RĘCE", 28, n"MainColors.Yellow", 600.0, y + 8.0, true);
    }
    KalUi.Text(parent, KalibracjaSystem.LevelName(c), 36, n"MainColors.Blue", 760.0, y + 2.0, false, n"Semi-Bold");
    if NotEquals(nextName, "") {
      KalUi.Text(parent, "›  " + nextName, 30, n"MainColors.Grey", 1060.0, y + 6.0).SetOpacity(0.75);
    }
    KalUi.Bar(parent, 0.0, y + 54.0, KalUi.ColumnWidth(), c, false);
  }

  // ---------- akordeon: klikalny nagłówek sekcji ----------

  public static func HeaderHeight() -> Float = 70.0

  public static func SectionHeader(parent: ref<inkCompoundWidget>, ctrl: ref<StatsMainGameController>, y: Float,
      idx: Int32, title: String, summary: String, open: Bool) -> Void {
    let hit: ref<inkRectangle> = KalUi.Rect(parent, 0.0, y, KalUi.ColumnWidth(), KalUi.HeaderHeight(), n"MainColors.PanelDarkRed", open ? 0.55 : 0.30);
    let click: ref<KalSectionClick>;
    KalUi.Rect(parent, 0.0, y, 6.0, KalUi.HeaderHeight(), n"MainColors.Red", open ? 1.0 : 0.5);
    KalUi.Text(parent, title, 42, n"MainColors.Red", 28.0, y + 12.0, true, n"Semi-Bold");
    KalUi.Text(parent, summary, 30, n"MainColors.Blue", 560.0, y + 20.0).SetOpacity(open ? 0.6 : 1.0);
    KalUi.Text(parent, open ? "[ – ]" : "[ + ]", 34, n"MainColors.Red", KalUi.ColumnWidth() - 90.0, y + 16.0, false, n"Semi-Bold");
    if IsDefined(ctrl) {
      click = new KalSectionClick();
      click.idx = idx;
      click.ctrl = ctrl;
      click.hit = hit;
      click.open = open;
      hit.SetInteractive(true);
      hit.RegisterToCallback(n"OnRelease", click, n"OnRelease");
      hit.RegisterToCallback(n"OnHoverOver", click, n"OnHoverOver");
      hit.RegisterToCallback(n"OnHoverOut", click, n"OnHoverOut");
      ArrayPush(ctrl.kalClicks, click);
    }
  }

  public static func LockedRow(parent: ref<inkCompoundWidget>, y: Float, name: String) -> Void {
    let t: ref<inkText> = KalUi.Text(parent, name, 40, n"MainColors.Grey", 0.0, y, true, n"Semi-Bold");
    t.SetOpacity(0.55);
    KalUi.Text(parent, "wkrótce", 32, n"MainColors.Grey", 880.0, y + 6.0).SetOpacity(0.55);
    KalUi.Bar(parent, 0.0, y + 62.0, KalUi.ColumnWidth(), 0.0, true);
  }

  // ---------- prawy panel: szczegóły broni w ręce ----------

  // Kategoria względem przeciętnego najemnika (mnożnik 1.0): 0 gorzej … 5 wyjątkowo
  public static func Category(m: Float) -> Int32 {
    if m > 1.03 { return 0; }
    if m >= 0.97 { return 1; }
    if m >= 0.90 { return 2; }
    if m >= 0.75 { return 3; }
    if m >= 0.55 { return 4; }
    return 5;
  }

  public static func CategoryText(cat: Int32) -> String {
    switch cat {
      case 0: return "gorzej niż przeciętny najemnik";
      case 1: return "jak przeciętny najemnik";
      case 2: return "nieco lepiej";
      case 3: return "wyraźnie lepiej";
      case 4: return "znacznie lepiej";
      default: return "wyjątkowo";
    }
  }

  public static func Pips(parent: ref<inkCompoundWidget>, x: Float, y: Float, filled: Int32) -> Void {
    let i: Int32 = 0;
    while i < 5 {
      KalUi.Rect(parent, x + Cast<Float>(i) * 58.0, y, 46.0, 14.0, i < filled ? n"MainColors.Blue" : n"MainColors.PanelDarkRed", i < filled ? 0.95 : 0.6);
      i += 1;
    }
  }

  public static func EffectRow(parent: ref<inkCompoundWidget>, x: Float, y: Float, label: String, g: KalStatGroup, c: Float) -> Void {
    let cat: Int32 = KalUi.Category(KalSlotModifiers.ValueFor(g, c));
    KalUi.Text(parent, label, 40, n"MainColors.Red", x, y, false, n"Semi-Bold");
    KalUi.Pips(parent, x + 560.0, y + 18.0, cat);
    KalUi.Text(parent, KalUi.CategoryText(cat), 34, cat == 0 ? n"MainColors.Grey" : n"MainColors.Blue", x, y + 46.0);
  }

  public static func MilestoneRow(parent: ref<inkCompoundWidget>, x: Float, y: Float, threshold: Float, name: String, desc: String, c: Float) -> Void {
    let active: Bool = c >= threshold;
    let t: ref<inkText> = KalUi.Text(parent, name, 40, active ? n"MainColors.Blue" : n"MainColors.Grey", x, y, false, n"Semi-Bold");
    if !active {
      t.SetOpacity(0.7);
    }
    KalUi.Text(parent, active ? "aktywny" : "przy progu: " + KalibracjaSystem.LevelName(threshold), 30, active ? n"MainColors.Blue" : n"MainColors.Grey", x + 640.0, y + 8.0, true);
    KalUi.Text(parent, desc, 32, n"MainColors.Grey", x, y + 48.0).SetOpacity(active ? 1.0 : 0.7);
  }

  public static func DetailPanel(panel: ref<inkCompoundWidget>, player: ref<PlayerPuppet>, sys: ref<KalibracjaSystem>) -> Void {
    let x: Float = 2420.0;
    let y: Float = 250.0;
    let weapon: ref<WeaponObject>;
    let cls: KalWeaponClass = KalWeaponClass.None;
    let record: ref<Item_Record>;
    let c: Float;
    let g: Float;
    if IsDefined(player) {
      weapon = GameObject.GetActiveWeapon(player);
      cls = KalWeapons.ClassOf(weapon);
    }

    KalUi.Text(panel, "W ręce", 40, n"MainColors.Red", x, y, true);
    if Equals(cls, KalWeaponClass.None) {
      KalUi.Text(panel, "Brak broni palnej w ręce.", 46, n"MainColors.Grey", x, y + 60.0, false, n"Semi-Bold");
      KalUi.Text(panel, "Wyjmij broń, żeby zobaczyć, jak kalibracja", 34, n"MainColors.Grey", x, y + 124.0);
      KalUi.Text(panel, "wpływa na jej prowadzenie.", 34, n"MainColors.Grey", x, y + 166.0);
    } else {
      record = TweakDBInterface.GetItemRecord(ItemID.GetTDBID(weapon.GetItemID()));
      c = sys.GetEffective(cls);
      KalUi.Text(panel, IsDefined(record) ? GetLocalizedItemNameByCName(record.DisplayName()) : KalWeapons.ClassName(cls), 56, n"MainColors.Yellow", x, y + 54.0, false, n"Semi-Bold");
      KalUi.Text(panel, KalWeapons.ClassName(cls) + "  ·  " + KalibracjaSystem.LevelName(c), 38, n"MainColors.Blue", x, y + 128.0);

      KalUi.Rect(panel, x, y + 210.0, 1000.0, 2.0, n"MainColors.Red", 0.5);
      KalUi.Text(panel, "Wpływ kalibracji", 36, n"MainColors.Red", x, y + 222.0, true);
      KalUi.EffectRow(panel, x, y + 290.0, "Rozrzut", KalStatGroup.Spread, c);
      KalUi.EffectRow(panel, x, y + 390.0, "Odrzut", KalStatGroup.Recoil, c);
      KalUi.EffectRow(panel, x, y + 490.0, "Stabilność celowania", KalStatGroup.Sway, c);
      KalUi.EffectRow(panel, x, y + 590.0, "Wejście w celownik", KalStatGroup.Ads, c);
      KalUi.EffectRow(panel, x, y + 690.0, "Przeładowanie", KalStatGroup.Reload, c);
      KalUi.EffectRow(panel, x, y + 790.0, "Dobycie broni", KalStatGroup.Equip, c);
    }

    // kamienie milowe Kiroshi (ścieżka ogólna) — plan 1.3
    g = sys.GetGeneral();
    y = 1180.0;
    KalUi.Rect(panel, x, y, 1000.0, 2.0, n"MainColors.Red", 0.5);
    KalUi.Text(panel, "Kamienie milowe Kiroshi", 36, n"MainColors.Red", x, y + 12.0, true);
    KalUi.MilestoneRow(panel, x, y + 80.0, KalMilestone.Silhouette(), "Analiza sylwetki", "skaner opisuje pancerz głowy, tułowia i kończyn celu", g);
    KalUi.MilestoneRow(panel, x, y + 180.0, KalMilestone.WeakPoints(), "Mapa słabych punktów", "skaner wskazuje strefy, które przebije broń w ręce", g);
    KalUi.MilestoneRow(panel, x, y + 280.0, KalMilestone.Burst(), "Kompensacja serii", "odrzut w ogniu ciągłym narasta wolniej", g);
    KalUi.MilestoneRow(panel, x, y + 380.0, KalMilestone.Lock(), "Pełne sprzężenie", "po 0,5 s celowania w głowę pocisk przyciąga się do niej", g);
  }

  // Buduje cały panel w podanym kontenerze
  public static func Build(root: ref<inkCompoundWidget>, player: ref<PlayerPuppet>, ctrl: ref<StatsMainGameController>) -> ref<inkCanvas> {
    let panel: ref<inkCanvas> = new inkCanvas();
    let open: Int32;
    let sys: ref<KalibracjaSystem>;
    let inHand: KalWeaponClass = KalWeaponClass.None;
    let y: Float;
    let i: Int32;
    let classes: array<KalWeaponClass>;
    panel.SetName(n"KalibracjaPanel");
    panel.SetAnchor(inkEAnchor.TopLeft);
    panel.SetMargin(inkMargin(260.0, 300.0, 0.0, 0.0));
    panel.SetSize(3460.0, 1800.0);
    panel.Reparent(root);

    if IsDefined(player) {
      sys = KalibracjaSystem.Get(player.GetGame());
      inHand = KalWeapons.ClassOf(GameObject.GetActiveWeapon(player));
    }

    KalUi.Text(panel, "Kalibracja", 96, n"MainColors.Red", 0.0, 0.0, true, n"Semi-Bold");
    KalUi.Text(panel, "Sprzężenie Kiroshi i wszczepu dłoni z układem nerwowym V.\nRośnie tylko od tego, co faktycznie robisz.", 36, n"MainColors.Grey", 0.0, 112.0);
    if !IsDefined(sys) {
      KalUi.Text(panel, "System kalibracji niedostępny — wczytaj grę.", 40, n"MainColors.Grey", 0.0, 220.0);
      return panel;
    }
    if sys.DebugIsOverride() {
      KalUi.Text(panel, "Tryb testowy: kalibracja nadpisana z okna CET", 30, n"MainColors.Yellow", 620.0, 40.0, true);
    }

    // prawy panel: broń w ręce i kamienie milowe
    KalUi.DetailPanel(panel, player, sys);

    // lewa kolumna: rozwijane sekcje (akordeon, prośba gracza 2026-11-26) — jedna rozwinięta naraz
    open = sys.PanelSection();
    y = 236.0;
    // --- broń palna ---
    KalUi.SectionHeader(panel, ctrl, y, 0, "Broń palna", "oko–ręka: " + KalibracjaSystem.LevelName(sys.GetGeneral()), open == 0);
    y += KalUi.HeaderHeight();
    if open == 0 {
      y += 12.0;
      KalUi.Row(panel, y, "Sprzężenie oko–ręka (ogólne)", sys.GetGeneral(), false);
      y += KalUi.RowPitch() + 10.0;
      ArrayPush(classes, KalWeaponClass.Pistol);
      ArrayPush(classes, KalWeaponClass.Smg);
      ArrayPush(classes, KalWeaponClass.Rifle);
      ArrayPush(classes, KalWeaponClass.Precision);
      ArrayPush(classes, KalWeaponClass.Shotgun);
      ArrayPush(classes, KalWeaponClass.Heavy);
      i = 0;
      while i < ArraySize(classes) {
        KalUi.Row(panel, y, KalWeapons.ClassName(classes[i]), sys.GetClassDisplay(classes[i]), Equals(classes[i], inHand));
        y += KalUi.RowPitch();
        i += 1;
      }
    }
    y += 14.0;
    // --- netrunning (faza 4) ---
    KalUi.SectionHeader(panel, ctrl, y, 1, "Netrunning", "cyberdeck: " + KalibracjaSystem.LevelName(sys.GetNetGeneral()), open == 1);
    y += KalUi.HeaderHeight();
    if open == 1 {
      y += 12.0;
      KalUi.Row(panel, y, "Sprzężenie z cyberdeckiem", sys.GetNetGeneral(), false);
      y += KalUi.RowPitch() + 10.0;
      KalUi.Row(panel, y, "Cele", sys.GetNetDisplay(KalNetTrack.Targets), false);
      y += KalUi.RowPitch();
      KalUi.Row(panel, y, "Urządzenia", sys.GetNetDisplay(KalNetTrack.Devices), false);
      y += KalUi.RowPitch();
      KalUi.Row(panel, y, "Breach", sys.GetNetDisplay(KalNetTrack.Breach), false);
      y += KalUi.RowPitch();
    }
    y += 14.0;
    // --- ciało (faza 5) ---
    KalUi.SectionHeader(panel, ctrl, y, 2, "Ciało", "wręcz · skradanie · odruchy", open == 2);
    y += KalUi.HeaderHeight();
    if open == 2 {
      y += 12.0;
      KalUi.Row(panel, y, "Walka wręcz", sys.GetBody(KalBodyTrack.Melee), false);
      y += KalUi.RowPitch();
      KalUi.Row(panel, y, "Skradanie", sys.GetBody(KalBodyTrack.Stealth), false);
      y += KalUi.RowPitch();
      KalUi.Row(panel, y, "Odruchy", sys.GetBody(KalBodyTrack.Reflex), false);
    }    return panel;
  }
}


// ---------- Postać → Statystyki: panel kalibracji zamiast statystyk vanilla ----------
// (od 2026-11-25 na prośbę gracza; ekran perków wrócił do vanilli i pokazuje stan perków według reguł moda)

@addField(StatsMainGameController)
private let kalPanel: wref<inkCanvas>;

// obsługa kliknięć nagłówków sekcji (trzymane tu, żeby nie zniknęły)
@addField(StatsMainGameController)
public let kalClicks: array<ref<KalSectionClick>>;

public class KalSectionClick extends IScriptable {
  public let idx: Int32;
  public let open: Bool;
  public let ctrl: wref<StatsMainGameController>;
  public let hit: wref<inkRectangle>;

  protected cb func OnRelease(e: ref<inkPointerEvent>) -> Bool {
    let sys: ref<KalibracjaSystem>;
    let ctrl: ref<StatsMainGameController> = this.ctrl;
    if !e.IsAction(n"click") || !IsDefined(ctrl) {
      return false;
    }
    sys = KalibracjaSystem.Get(ctrl.GetPlayerControlledObject().GetGame());
    if IsDefined(sys) {
      sys.SetPanelSection(sys.PanelSection() == this.idx ? -1 : this.idx);   // ponowny klik zwija
      ctrl.KalRebuildPanel();
    }
    return true;
  }

  protected cb func OnHoverOver(e: ref<inkPointerEvent>) -> Bool {
    if IsDefined(this.hit) { this.hit.SetOpacity(0.75); }
    return false;
  }

  protected cb func OnHoverOut(e: ref<inkPointerEvent>) -> Bool {
    if IsDefined(this.hit) { this.hit.SetOpacity(this.open ? 0.55 : 0.30); }
    return false;
  }
}

@addMethod(StatsMainGameController)
public func KalRebuildPanel() -> Void {
  this.KalBuildPanel();
}

@addMethod(StatsMainGameController)
private func KalHideVanilla() -> Void {
  let root: wref<inkWidget> = inkWidgetRef.Get(this.m_MainViewRoot);
  let hints: wref<inkWidget> = inkWidgetRef.Get(this.m_buttonHintsManagerRef);
  // cały widok, o ile nie zawiera podpowiedzi klawiszy (Zamknij); inaczej element po elemencie
  if IsDefined(root) && !KalHideLevel.Contains(root, hints) {
    root.SetVisible(false);
  } else {
    inkWidgetRef.SetVisible(this.m_statsList, false);
    inkWidgetRef.SetVisible(this.m_levelControllerRef, false);
    inkWidgetRef.SetVisible(this.m_streetCredControllerRef, false);
    inkWidgetRef.SetVisible(this.m_detailListControllerRef, false);
    inkWidgetRef.SetVisible(this.m_statsStreetCredRewardRef, false);
    inkWidgetRef.SetVisible(this.m_statsPlayTimeControllerdRef, false);
    inkWidgetRef.SetVisible(this.m_btnInventory, false);
  }
  inkWidgetRef.SetVisible(this.m_rightPanelFluff1, false);
  inkWidgetRef.SetVisible(this.m_rightPanelFluff2, false);
}

@addMethod(StatsMainGameController)
private func KalBuildPanel() -> Void {
  let player: ref<PlayerPuppet> = GameInstance.GetPlayerSystem(this.GetPlayerControlledObject().GetGame()).GetLocalPlayerMainGameObject() as PlayerPuppet;
  if IsDefined(this.kalPanel) {
    this.GetRootCompoundWidget().RemoveChild(this.kalPanel);
  }
  ArrayClear(this.kalClicks);
  this.kalPanel = KalUi.Build(this.GetRootCompoundWidget(), player, this);
}

@wrapMethod(StatsMainGameController)
protected cb func OnInitialize() -> Bool {
  let result: Bool = wrappedMethod();
  if KalConfig.CalibrationScreen() {
    this.KalHideVanilla();
    this.KalBuildPanel();
  }
  return result;
}

// Ekran perków: vanilla, tylko bez poziomu postaci (level wyłączony)
@wrapMethod(NewPerksCategoriesGameController)
protected cb func OnInitialize() -> Bool {
  let result: Bool = wrappedMethod();
  if KalConfig.LevelingDisabled() {
    inkWidgetRef.SetVisible(this.m_playerLevel, false);
  }
  return result;
}