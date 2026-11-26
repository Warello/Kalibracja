// KALIBRACJA — opis broni palnej w ekwipunku bez liczb (plan 2.5).
// Zamiast 5 pasków gry z liczbami: 7 wierszy — Przebicie, Celność, Odrzut, Szybkostrzelność,
// Przeładowanie, Zasięg (paski) i Magazynek (słownie). Na paskach, na które działa kalibracja,
// żółty znacznik pokazuje, jak broń zachowa się w rękach V przy obecnej kalibracji.
// Lista szczegółowych statystyk liczbowych jest ukrywana dla broni palnej.

module Kalibracja.UI
import Kalibracja.Core.*
import Kalibracja.Calibration.*

public abstract class KalTip {
  // Zakresy normalizacji — dostrojone do logów "TOOLTIP" z 8 broni (2026-11-25):
  // rozrzut z biodra 0.68 (pistolet) … 2.13 (strzelba); odrzut pojedynczego strzału 0.43 (PM) … 8.2 (strzelba)
  public static func SpreadBest() -> Float = 0.4
  public static func SpreadWorst() -> Float = 2.4
  public static func RecoilBest() -> Float = 0.3
  public static func RecoilWorst() -> Float = 9.0

  // Celność: liniowo w zakresie rozrzutu
  public static func AccuracyPct(spread: Float) -> Float {
    return 1.0 - ClampF((spread - KalTip.SpreadBest()) / (KalTip.SpreadWorst() - KalTip.SpreadBest()), 0.0, 1.0);
  }

  // Kontrola odrzutu: skala logarytmiczna (różnica między PM a strzelbą to ~20×)
  public static func RecoilPct(recoil: Float) -> Float {
    let r: Float = MaxF(recoil, KalTip.RecoilBest());
    return 1.0 - ClampF(LogF(r / KalTip.RecoilBest()) / LogF(KalTip.RecoilWorst() / KalTip.RecoilBest()), 0.0, 1.0);
  }

  public static func BarWidth() -> Float = 360.0
  public static func LabelX() -> Float = 0.0
  public static func BarX() -> Float = 310.0

  public static func PenetrationOfType(t: gamedataItemType) -> Int32 {
    switch t {
      case gamedataItemType.Wea_Handgun:
      case gamedataItemType.Wea_SubmachineGun:
        return 1;
      case gamedataItemType.Wea_Revolver:
      case gamedataItemType.Wea_AssaultRifle:
      case gamedataItemType.Wea_Rifle:
      case gamedataItemType.Wea_PrecisionRifle:
        return 2;
      case gamedataItemType.Wea_SniperRifle:
      case gamedataItemType.Wea_LightMachineGun:
      case gamedataItemType.Wea_HeavyMachineGun:
        return 3;
      case gamedataItemType.Wea_Shotgun:
      case gamedataItemType.Wea_ShotgunDual:
        return 3;   // z bliska; dalej P1 — opisane słownie
    }
    return 0;
  }

  public static func PenetrationWord(p: Int32) -> String {
    switch p {
      case 1: return "lekka";
      case 2: return "średnia";
      case 3: return "wysoka";
      default: return "przeciwpancerna";
    }
  }

  // Pojemność magazynka: konkretna liczba naboi z poprawną polską odmianą
  public static func MagazineWord(n: Float) -> String {
    let k: Int32 = RoundF(n);
    let last: Int32 = k % 10;
    let last2: Int32 = k % 100;
    if k <= 0 { return "-"; }
    if k == 1 { return "1 nabój"; }
    if last >= 2 && last <= 4 && (last2 < 12 || last2 > 14) { return IntToString(k) + " naboje"; }
    return IntToString(k) + " naboi";
  }

  public static func Stat(sm: wref<UIInventoryItemStatsManager>, t: gamedataStatType) -> Float {
    let s: ref<UIInventoryItemStat> = sm.GetAdditionalStatByType(t);
    return IsDefined(s) ? s.Value : 0.0;
  }

  public static func VanillaBar(bars: wref<UIInventoryItemWeaponBars>, t: WeaponBarType) -> ref<UIInventoryItemWeaponBar> {
    let i: Int32 = 0;
    if !IsDefined(bars) {
      return null;
    }
    while i < ArraySize(bars.Values) {
      if Equals(bars.Values[i].Type, t) {
        return bars.Values[i];
      }
      i += 1;
    }
    return null;
  }

  // Wysokość bloku — rezerwowana w układzie opisu (marginesem modułu), bo kanwa sama jej nie zgłasza
  public static func RowPitch() -> Float = 44.0
  public static func TotalHeight() -> Float = 392.0

  // Kolor według wartości: słaba = czerwień, średnia = żółty, dobra = cyjan
  public static func ValueColor(pct: Float) -> CName {
    if pct < 0.34 { return n"MainColors.Red"; }
    if pct < 0.67 { return n"MainColors.Yellow"; }
    return n"MainColors.Blue";
  }

  // Wersja HDR koloru (jak podświetlona zakładka menu) — jaśniejsza od zwykłej, łapie bloom interfejsu
  public static func ActiveColor(pct: Float) -> CName {
    if pct < 0.34 { return n"MainColors.ActiveRed"; }
    if pct < 0.67 { return n"MainColors.ActiveYellow"; }
    return n"MainColors.ActiveBlue";
  }

  public static func Blur(w: ref<inkWidget>, dim: inkEBlurDimension, samples: Int32, intensity: Float) -> Void {
    let e: ref<inkBoxBlurEffect> = new inkBoxBlurEffect();
    e.effectName = n"KalGlow";
    e.isEnabled = true;
    e.samples = Cast<Uint8>(samples);
    e.intensity = intensity;
    e.blurDimension = dim;
    w.AddEffect(e);
  }

  // Miękka poświata: pasek wewnątrz większej kanwy (margines na rozmycie), kanwa rozmyta w obu osiach
  public static func Glow(parent: ref<inkCompoundWidget>, x: Float, mid: Float, w: Float, color: CName) -> Void {
    let pad: Float = 14.0;
    let c: ref<inkCanvas> = new inkCanvas();
    c.SetAnchor(inkEAnchor.TopLeft);
    c.SetMargin(inkMargin(x - pad, mid - pad, 0.0, 0.0));
    c.SetSize(w + 2.0 * pad, 2.0 * pad);
    c.Reparent(parent);
    KalUi.Rect(c, pad, pad - 4.0, w, 8.0, color, 0.7);
    KalTip.Blur(c, inkEBlurDimension.Vertical, 12, 1.0);
    KalTip.Blur(c, inkEBlurDimension.Horizontal, 8, 1.0);
  }

  // Trójkąt wskazujący w dół, z cienkich prostokątów (ink nie ma prymitywu trójkąta): szczyt na (cx, tipY)
  public static func Triangle(parent: ref<inkCompoundWidget>, cx: Float, tipY: Float, color: CName) -> Void {
    let half: Float = 7.0;
    let step: Float = 1.6;
    let y: Float = tipY - 7.0 * step;
    while half >= 1.0 {
      KalUi.Rect(parent, cx - half, y, 2.0 * half, step + 0.4, color, 1.0);
      y += step;
      half -= 1.0;
    }
  }

  // Jeden wiersz w stylu podkreślenia aktywnej zakładki menu (EKWIPUNEK): gruba, jednolita, świecąca
  // linia; reszta skali = cienka, przygaszona linia jak pod nieaktywną zakładką, oddzielona szczeliną.
  // Znacznik V = żółty trójkąt nad linią (marker < 0 = brak)
  public static func Row(parent: ref<inkCompoundWidget>, y: Float, label: String, pct: Float, marker: Float) -> Void {
    let w: Float = KalTip.BarWidth();
    let x: Float = KalTip.BarX();
    let p: Float = ClampF(pct, 0.0, 1.0);
    let fill: Float = MaxF(p, 0.04) * w;   // minimalny "kikut", żeby pasek przy zerze nie znikał
    let mid: Float = y + 22.0;        // środek linii w pionie
    let gap: Float = 8.0;             // szczelina między wypełnieniem a resztą skali
    let color: CName = KalTip.ValueColor(p);
    let trackX: Float;
    KalUi.Text(parent, label, 30, n"MainColors.Red", KalTip.LabelX(), y, false, n"Semi-Bold");
    // niewypełniona część skali — cienka, przygaszona
    trackX = fill > 0.0 ? fill + gap : 0.0;
    if trackX < w {
      KalUi.Rect(parent, x + trackX, mid - 1.0, w - trackX, 2.0, color, 0.28);
    }
    if fill > 0.0 {
      // rozmyta poświata pod spodem + jednolita linia w kolorze HDR
      KalTip.Glow(parent, x, mid, fill, color);
      KalUi.Rect(parent, x, mid - 2.5, fill, 5.0, KalTip.ActiveColor(p), 1.0);
    }
    if marker >= 0.0 {
      KalTip.Triangle(parent, x + ClampF(marker, 0.0, 1.0) * w, mid - 6.0, n"MainColors.ActiveYellow");
    }
  }

  public static func Build(container: ref<inkCompoundWidget>, itemType: gamedataItemType, sm: wref<UIInventoryItemStatsManager>) -> ref<inkCanvas> {
    let canvas: ref<inkCanvas> = new inkCanvas();
    let cls: KalWeaponClass = KalWeapons.ClassOfType(itemType);
    let sys: ref<KalibracjaSystem> = KalibracjaSystem.Get(GetGameInstance());
    let c: Float = IsDefined(sys) ? sys.GetEffective(cls) : 0.3;
    let bars: wref<UIInventoryItemWeaponBars> = sm.GetWeaponBars();
    let p: Int32 = KalTip.PenetrationOfType(itemType);
    let isTech: Bool = false;
    let isShotgun: Bool = Equals(itemType, gamedataItemType.Wea_Shotgun) || Equals(itemType, gamedataItemType.Wea_ShotgunDual);
    let record: ref<WeaponItem_Record>;
    let itemData: wref<gameItemData> = sm.GetGameItemData();
    let spread: Float = KalTip.Stat(sm, gamedataStatType.SpreadDefaultX);
    let recoil: Float = KalTip.Stat(sm, gamedataStatType.RecoilKickMax);
    let mag: Float = KalTip.Stat(sm, gamedataStatType.MagazineCapacity);
    let reloadBar: ref<UIInventoryItemWeaponBar> = KalTip.VanillaBar(bars, WeaponBarType.ReloadSpeed);
    let speedBar: ref<UIInventoryItemWeaponBar> = KalTip.VanillaBar(bars, WeaponBarType.AttackSpeed);
    let rangeBar: ref<UIInventoryItemWeaponBar> = KalTip.VanillaBar(bars, WeaponBarType.Range);
    let accPct: Float;
    let accV: Float;
    let recPct: Float;
    let recV: Float;
    let relPct: Float = IsDefined(reloadBar) ? reloadBar.Percentage : 0.0;
    let relV: Float = -1.0;
    let y: Float = 0.0;
    let penNote: String;

    if IsDefined(itemData) {
      record = TweakDBInterface.GetWeaponItemRecord(ItemID.GetTDBID(itemData.GetID()));
      isTech = IsDefined(record) && IsDefined(record.Evolution()) && Equals(record.Evolution().Type(), gamedataWeaponEvolution.Tech);
    }

    accPct = KalTip.AccuracyPct(spread);
    accV = KalTip.AccuracyPct(spread * KalSlotModifiers.ValueFor(KalStatGroup.Spread, c));
    recPct = KalTip.RecoilPct(recoil);
    recV = KalTip.RecoilPct(recoil * KalSlotModifiers.ValueFor(KalStatGroup.Recoil, c));
    if IsDefined(reloadBar) && reloadBar.MaxValue > 0.0 {
      relV = (reloadBar.MaxValue - reloadBar.Value * KalSlotModifiers.ValueFor(KalStatGroup.Reload, c)) / reloadBar.MaxValue;
    }

    canvas.SetName(n"KalibracjaTooltipBars");
    canvas.SetSize(700.0, KalTip.TotalHeight());
    canvas.Reparent(container);

    penNote = KalTip.PenetrationWord(p);
    if isShotgun {
      penNote = "wysoka z bliska, lekka z dala";
    }
    if isTech {
      penNote += " · +1 po naładowaniu";
    }
    KalTip.Row(canvas, y, "Przebicie", Cast<Float>(p) / 4.0, -1.0);
    KalUi.Text(canvas, penNote, 26, n"MainColors.Grey", KalTip.BarX(), y + 32.0);
    y += 72.0;
    KalTip.Row(canvas, y, "Celność", accPct, accV);
    y += KalTip.RowPitch();
    KalTip.Row(canvas, y, "Odrzut (kontrola)", recPct, recV);
    y += KalTip.RowPitch();
    KalTip.Row(canvas, y, "Szybkostrzelność", IsDefined(speedBar) ? speedBar.Percentage : 0.0, -1.0);
    y += KalTip.RowPitch();
    KalTip.Row(canvas, y, "Przeładowanie", relPct, relV);
    y += KalTip.RowPitch();
    KalTip.Row(canvas, y, "Zasięg", IsDefined(rangeBar) ? rangeBar.Percentage : 0.0, -1.0);
    y += KalTip.RowPitch();
    KalUi.Text(canvas, "Magazynek", 30, n"MainColors.Red", KalTip.LabelX(), y, false, n"Semi-Bold");
    KalUi.Text(canvas, KalTip.MagazineWord(mag), 30, n"MainColors.Blue", KalTip.BarX(), y);
    y += 50.0;
    KalTip.Triangle(canvas, KalTip.LabelX() + 8.0, y + 24.0, n"MainColors.ActiveYellow");
    KalUi.Text(canvas, "w rękach V (" + KalibracjaSystem.LevelName(c) + ")", 26, n"MainColors.Grey", KalTip.LabelX() + 24.0, y + 2.0);

    KalLog.Info("TOOLTIP " + EnumValueToString("gamedataItemType", Cast<Int64>(EnumInt(itemType)))
      + " spread=" + FloatToStringPrec(spread, 3) + " recoilMax=" + FloatToStringPrec(recoil, 3)
      + " mag=" + FloatToStringPrec(mag, 0) + " tech=" + ToString(isTech)
      + " speedPct=" + FloatToStringPrec(IsDefined(speedBar) ? speedBar.Percentage : -1.0, 2)
      + " reloadPct=" + FloatToStringPrec(relPct, 2)
      + " rangePct=" + FloatToStringPrec(IsDefined(rangeBar) ? rangeBar.Percentage : -1.0, 2));
    return canvas;
  }
}

@addField(NewItemTooltipWeaponBarsModule)
private let kalCanvas: wref<inkCanvas>;

@addField(NewItemTooltipWeaponBarsModule)
private let kalOrigMargin: inkMargin;

@addField(NewItemTooltipWeaponBarsModule)
private let kalHasOrigMargin: Bool;

@addMethod(NewItemTooltipWeaponBarsModule)
private func KalApply(itemType: gamedataItemType, sm: wref<UIInventoryItemStatsManager>) -> Void {
  let i: Int32 = 0;
  let root: ref<inkWidget> = this.GetRootWidget();
  let container: ref<inkCompoundWidget> = inkWidgetRef.Get(this.m_wrapper) as inkCompoundWidget;
  let m: inkMargin;
  if IsDefined(this.kalCanvas) && IsDefined(container) {
    container.RemoveChild(this.kalCanvas);
  }
  if !this.kalHasOrigMargin && IsDefined(root) {
    this.kalOrigMargin = root.GetMargin();
    this.kalHasOrigMargin = true;
  }
  if !KalConfig.WeaponTooltipBars() || Equals(KalWeapons.ClassOfType(itemType), KalWeaponClass.None) || !IsDefined(sm) || !IsDefined(container) {
    if this.kalHasOrigMargin && IsDefined(root) {
      root.SetMargin(this.kalOrigMargin);
    }
    return;
  }
  while i < ArraySize(this.m_bars) {
    inkWidgetRef.SetVisible(this.m_bars[i], false);
    i += 1;
  }
  this.kalCanvas = KalTip.Build(container, itemType, sm);
  // Kanwa nie zgłasza swojej wysokości układowi opisu — rezerwujemy ją dolnym marginesem modułu,
  // żeby kolejne sekcje (modyfikacje, cena) nie nachodziły na paski.
  if IsDefined(root) {
    m = this.kalOrigMargin;
    m.bottom = this.kalOrigMargin.bottom + KalTip.TotalHeight();
    root.SetMargin(m);
  }
}

@wrapMethod(NewItemTooltipWeaponBarsModule)
public func Update(data: ref<MinimalItemTooltipData>) -> Void {
  wrappedMethod(data);
  this.KalApply(data.itemType, data.GetStatsManager());
}

@wrapMethod(NewItemTooltipWeaponBarsModule)
public final func NEW_Update(data: wref<UIInventoryItem>, comparisonData: wref<UIInventoryItemComparisonManager>) -> Void {
  wrappedMethod(data, comparisonData);
  this.KalApply(data.GetItemType(), data.GetStatsManager());
}

// Szczegółowe statystyki liczbowe — ukryte dla broni palnej
@wrapMethod(NewItemTooltipDetailsStatsModule)
public func Update(data: ref<MinimalItemTooltipData>) -> Void {
  wrappedMethod(data);
  if KalConfig.WeaponTooltipBars() && NotEquals(KalWeapons.ClassOfType(data.itemType), KalWeaponClass.None) {
    this.GetRootWidget().SetVisible(false);
  } else {
    this.GetRootWidget().SetVisible(true);
  }
}

@wrapMethod(NewItemTooltipDetailsStatsModule)
public func NEW_Update(data: wref<UIInventoryItem>) -> Void {
  wrappedMethod(data);
  if KalConfig.WeaponTooltipBars() && NotEquals(KalWeapons.ClassOfType(data.GetItemType()), KalWeaponClass.None) {
    this.GetRootWidget().SetVisible(false);
  } else {
    this.GetRootWidget().SetVisible(true);
  }
}
