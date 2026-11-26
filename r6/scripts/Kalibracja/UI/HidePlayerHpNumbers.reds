// KALIBRACJA — pasek HP V bez liczb (prośba gracza 2026-11-26, po budżecie trafień V)
// Zostaje sam pasek. Ukryte: aktualne HP, koszt HP przy przeładowaniu (overclock) oraz poziom postaci (w modzie nie ma poziomów).

module Kalibracja.UI
import Kalibracja.Core.*

@addMethod(healthbarWidgetGameController)
private final func KalHideHpNumbers() -> Void {
  if !KalConfig.HidePlayerHpNumbers() {
    return;
  }
  inkWidgetRef.SetVisible(this.m_healthTextPath, false);
  inkWidgetRef.SetVisible(this.m_maxHealthTextPath, false);
  inkWidgetRef.SetVisible(this.m_levelTextPath, false);
  inkWidgetRef.SetVisible(this.m_nextLevelTextPath, false);
}

@wrapMethod(healthbarWidgetGameController)
protected cb func OnInitialize() -> Bool {
  let r: Bool = wrappedMethod();
  this.KalHideHpNumbers();
  return r;
}

@wrapMethod(healthbarWidgetGameController)
private final func UpdateCurrentHealthText() -> Void {
  wrappedMethod();
  this.KalHideHpNumbers();
}

@wrapMethod(healthbarWidgetGameController)
protected cb func OnOverclockDamagePreview(e: ref<OverclockDamagePreview>) -> Bool {
  let r: Bool = wrappedMethod(e);
  this.KalHideHpNumbers();
  return r;
}

@wrapMethod(healthbarWidgetGameController)
protected cb func OnCharacterLevelUpdated(value: Int32) -> Bool {
  let r: Bool = wrappedMethod(value);
  this.KalHideHpNumbers();
  return r;
}
