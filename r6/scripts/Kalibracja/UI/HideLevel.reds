// KALIBRACJA — ukrycie poziomu postaci i paska XP w nagłówku menu (faza 3: level wyłączony całkowicie).
// Reputacja (Street Cred) zostaje. Nagłówek ma dwa warianty (zwykły i radialny) z tymi samymi polami.
// Napis "POZIOM" nie ma własnego pola w skrypcie, więc chowamy najniższego wspólnego przodka liczby poziomu
// i paska XP — o ile nie zawiera on Reputacji. W przeciwnym razie chowamy same elementy poziomu.

module Kalibracja.UI
import Kalibracja.Core.*

public abstract class KalHideLevel {

  public static func Contains(ancestor: wref<inkWidget>, w: wref<inkWidget>) -> Bool {
    let cur: wref<inkWidget> = w;
    while IsDefined(cur) {
      if cur == ancestor {
        return true;
      }
      cur = cur.GetParentWidget();
    }
    return false;
  }

  // Najniższy wspólny przodek a i b
  public static func CommonParent(a: wref<inkWidget>, b: wref<inkWidget>) -> wref<inkWidget> {
    let cur: wref<inkWidget> = b;
    while IsDefined(cur) {
      if KalHideLevel.Contains(cur, a) {
        return cur;
      }
      cur = cur.GetParentWidget();
    }
    return null;
  }

  public static func Apply(levelValue: wref<inkWidget>, barProgress: wref<inkWidget>, barSpacer: wref<inkWidget>, streetCred: wref<inkWidget>) -> Void {
    let block: wref<inkWidget>;
    if !KalConfig.LevelingDisabled() || !IsDefined(levelValue) {
      return;
    }
    block = KalHideLevel.CommonParent(levelValue, barProgress);
    if IsDefined(block) && !KalHideLevel.Contains(block, streetCred) {
      block.SetVisible(false);
      return;
    }
    // awaryjnie: tylko liczba i pasek (z rodzicem paska, jeśli to sam pasek)
    levelValue.SetVisible(false);
    if IsDefined(barProgress) {
      block = barProgress.GetParentWidget();
      if IsDefined(block) && !KalHideLevel.Contains(block, streetCred) && !KalHideLevel.Contains(block, levelValue) {
        block.SetVisible(false);
      } else {
        barProgress.SetVisible(false);
        if IsDefined(barSpacer) {
          barSpacer.SetVisible(false);
        }
      }
    }
  }
}

@addMethod(SubMenuPanelLogicController)
private final func KalHideLevelBlock() -> Void {
  KalHideLevel.Apply(inkWidgetRef.Get(this.m_levelValue), inkWidgetRef.Get(this.m_levelBarProgress),
    inkWidgetRef.Get(this.m_levelBarSpacer), inkWidgetRef.Get(this.m_streetCredLabel));
}

@wrapMethod(SubMenuPanelLogicController)
protected cb func OnInitialize() -> Bool {
  let result: Bool = wrappedMethod();
  this.KalHideLevelBlock();
  return result;
}

@wrapMethod(SubMenuPanelLogicController)
public final func HandleCharacterLevelUpdated(value: Int32) -> Void {
  wrappedMethod(value);
  this.KalHideLevelBlock();
}

@addMethod(RadialSubMenuPanelLogicController)
private final func KalHideLevelBlock() -> Void {
  KalHideLevel.Apply(inkWidgetRef.Get(this.m_levelValue), inkWidgetRef.Get(this.m_levelBarProgress),
    inkWidgetRef.Get(this.m_levelBarSpacer), inkWidgetRef.Get(this.m_streetCredLabel));
}

@wrapMethod(RadialSubMenuPanelLogicController)
protected cb func OnInitialize() -> Bool {
  let result: Bool = wrappedMethod();
  this.KalHideLevelBlock();
  return result;
}

@wrapMethod(RadialSubMenuPanelLogicController)
public final func HandleCharacterLevelUpdated(value: Int32) -> Void {
  wrappedMethod(value);
  this.KalHideLevelBlock();
}
