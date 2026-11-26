// KALIBRACJA — dymek perka na drzewku: dopisek, jak perk działa w modzie i co go odblokowuje
// (wyłączony / działa zawsze / tymczasowo, docelowo ścieżka X / próg kalibracji broni palnej / drzewo Reliktu).
// Tekst pochodzi z KalPerks.UnlockInfo; dopisek ląduje pod opisami poziomów perka.

module Kalibracja.UI
import Kalibracja.Core.*
import Kalibracja.Progression.*

@addField(PerkDisplayTooltipController)
private let kalUnlockText: wref<inkText>;

@addMethod(PerkDisplayTooltipController)
private func KalShowUnlockInfo(t: gamedataNewPerkType) -> Void {
  let anchor: wref<inkWidget> = inkWidgetRef.Get(this.m_levelsDescriptions[0].m_wrapper);
  let parent: wref<inkCompoundWidget>;
  let info: String;
  let text: ref<inkText>;
  if !IsDefined(anchor) {
    return;
  }
  info = KalPerks.UnlockInfo(GetGameInstance(), t);
  if !IsDefined(this.kalUnlockText) {
    parent = anchor.GetParentWidget() as inkCompoundWidget;
    if !IsDefined(parent) {
      return;
    }
    text = new inkText();
    text.SetName(n"KalibracjaUnlockInfo");
    text.SetFontFamily(KalUi.Font());
    text.SetFontStyle(n"Medium");
    text.SetFontSize(32);
    text.SetStyle(KalUi.Style());
    text.BindProperty(n"tintColor", n"MainColors.Blue");
    text.SetWrapping(true, 740.0);
    text.SetMargin(inkMargin(0.0, 24.0, 0.0, 0.0));
    text.Reparent(parent);
    this.kalUnlockText = text;
  }
  this.kalUnlockText.SetText(info);
  this.kalUnlockText.SetVisible(NotEquals(info, ""));
  // kupno i zwrot perków z reguł są zablokowane — bez podpowiedzi "Odblokuj" / "Zwróć"
  if KalPerks.IsManaged(t) {
    inkWidgetRef.SetVisible(this.m_inputHints, false);
  }
}

@wrapMethod(PerkDisplayTooltipController)
public func SetData(tooltipData: ref<ATooltipData>) -> Void {
  let perk: ref<NewPerkTooltipData>;
  wrappedMethod(tooltipData);
  perk = tooltipData as NewPerkTooltipData;
  if IsDefined(perk) {
    this.KalShowUnlockInfo(perk.perkType);
  } else {
    if IsDefined(this.kalUnlockText) {
      this.kalUnlockText.SetVisible(false);
    }
  }
}

// ---------- licznik punktów atutów w nagłówku drzewka ----------
// Wszystkie perki są objęte regułami (kupno i zwrot zablokowane), więc punkty atutów i punkty Reliktu
// nic nie znaczą — chowamy je. Punkty atrybutów zostają.

@addMethod(NewPerkTabsController)
private func KalHidePerkPoints() -> Void {
  if KalConfig.PerkRulesEnabled() {
    inkWidgetRef.SetVisible(this.m_perkPointsWrapper, false);
    inkWidgetRef.SetVisible(this.m_espionagePointsWrapper, false);
  }
}

@wrapMethod(NewPerkTabsController)
public final func SetData(dataManager: wref<PlayerDevelopmentDataManager>, initData: wref<NewPerksScreenInitData>, opt isEspionageUnlocked: Bool) -> Void {
  wrappedMethod(dataManager, initData, isEspionageUnlocked);
  this.KalHidePerkPoints();
}

@wrapMethod(NewPerkTabsController)
public final func SetValues(attributePointsVal: Int32, perkPointsVal: Int32, espionagePointsVal: Int32) -> Void {
  wrappedMethod(attributePointsVal, perkPointsVal, espionagePointsVal);
  this.KalHidePerkPoints();
}

// ---------- kolory węzłów na drzewku ----------
// żółty    = perk działa (nadany albo odblokowany progiem) — stan gry "w pełni wykupiony";
// czerwony = perk do zdobycia (próg kalibracji jeszcze nieosiągnięty, drzewo Reliktu jeszcze zamknięte) —
//            stan "wymaganie niespełnione" z kłódką;
// szary    = perk wyłączony z gry (❌) — stan domyślny, przemnożony przez kolor "przeciwny do złota"
//            (złoto × niebieskawy = szary) i przygaszony; bez reakcji na kursor (bez dymka i kliknięcia).
// Wymaganie atrybutu nie ma znaczenia dla perków z reguł, więc nie pokazujemy go.

public abstract class KalPerkNode {
  // Każdy element: jego własny kolor zamieniony na szarość o tej samej jasności i przygaszony —
  // ciemne tło zostaje ciemne, jasna ikona staje się jaśniejszą szarością (kontrast zachowany).
  public static func Grey(w: ref<inkWidget>) -> Void {
    let c: ref<inkCompoundWidget> = w as inkCompoundWidget;
    let i: Int32 = 0;
    let col: HDRColor;
    let lum: Float;
    if !IsDefined(w) {
      return;
    }
    col = w.GetTintColor();
    lum = (0.30 * col.Red + 0.59 * col.Green + 0.11 * col.Blue) * 0.55;
    w.SetTintColor(new HDRColor(lum, lum, lum, col.Alpha));
    if IsDefined(c) {
      while i < c.GetNumChildren() {
        KalPerkNode.Grey(c.GetWidgetByIndex(i));
        i += 1;
      }
    }
  }
}

@addField(NewPerksPerkItemLogicController)
private let kalLogged: Bool;

@addField(NewPerksPerkItemLogicController)
private let kalGreyed: Bool;

@addMethod(NewPerksPerkItemLogicController)
private func KalIsBlocked() -> Bool {
  return IsDefined(this.m_initData) && KalPerks.IsManaged(this.m_initData.perkType)
    && Equals(KalPerkRules.Rule(this.m_initData.perkType), KalPerkRule.Block);
}

@addMethod(NewPerksPerkItemLogicController)
private func KalState(name: CName, hoverName: CName) -> Void {
  this.GetRootWidget().SetState(this.m_hovered ? hoverName : name);
}

@wrapMethod(NewPerksPerkItemLogicController)
public final func UpdateState() -> Void {
  let t: gamedataNewPerkType;
  let want: Int32;
  let root: ref<inkWidget> = this.GetRootWidget();
  let state: CName;
  if !IsDefined(this.m_initData) || !KalPerks.IsManaged(this.m_initData.perkType) {
    wrappedMethod();
    return;
  }
  t = this.m_initData.perkType;
  want = KalPerks.DesiredLevel(GetGameInstance(), t);
  inkWidgetRef.SetVisible(this.m_requiredPointsText, false);
  if this.KalIsBlocked() {
    inkWidgetRef.SetVisible(this.m_lockIcon, false);
    // raz na węzeł: stan domyślny, potem każdy element na szaro (ponowne szarzenie by go ściemniało;
    // wyłączony węzeł nie reaguje na kursor, więc jego stan się już nie zmienia)
    if !this.kalGreyed {
      root.SetState(n"Default");
      KalPerkNode.Grey(root);
      this.kalGreyed = true;
    }
    root.SetOpacity(0.45);
  } else {
    root.SetOpacity(1.0);
    if want > 0 {
      inkWidgetRef.SetVisible(this.m_lockIcon, false);
      if Equals(this.m_initData.stat, gamedataStatType.Espionage) || Equals(this.m_initData.category, gamedataNewPerkCategoryType.SimpleNewPerkCategory) {
        this.KalState(n"Bought", n"BoughtHover");
      } else {
        this.KalState(n"FullyInvested", n"FullyInvestedHover");
      }
    } else {
      inkWidgetRef.SetVisible(this.m_lockIcon, true);
      this.KalState(n"RequirementNotMet", n"RequirementNotMetHover");
    }
  }
  if !this.kalLogged {
    state = root.GetState();
    KalLog.Info("PERK-UI " + EnumValueToString("gamedataNewPerkType", Cast<Int64>(EnumInt(t)))
      + " regula=" + ToString(EnumInt(KalPerkRules.Rule(t))) + " poziom=" + ToString(want) + " stan=" + NameToString(state));
    this.kalLogged = true;
  }
}

// Wyłączony perk nie reaguje na kursor: bez podświetlenia, bez dymka, bez kliknięcia
@wrapMethod(NewPerksPerkItemLogicController)
protected cb func OnHoverOver(evt: ref<inkPointerEvent>) -> Bool {
  if this.KalIsBlocked() {
    return false;
  }
  return wrappedMethod(evt);
}

@wrapMethod(NewPerksPerkItemLogicController)
protected cb func OnHoverOut(evt: ref<inkPointerEvent>) -> Bool {
  if this.KalIsBlocked() {
    return false;
  }
  return wrappedMethod(evt);
}

@wrapMethod(NewPerksPerkItemLogicController)
protected cb func OnRelease(evt: ref<inkPointerEvent>) -> Bool {
  if this.KalIsBlocked() {
    return false;
  }
  return wrappedMethod(evt);
}