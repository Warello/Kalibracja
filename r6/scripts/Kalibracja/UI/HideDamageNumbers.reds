// KALIBRACJA — bez liczb obrażeń nad trafionymi celami (plan 2.5 „interfejs bez liczb”, prośba gracza 2026-11-25).
// Vanilla wychodzi z OnDamageAdded od razu, gdy cyfry są wyłączone w opcjach — robimy to samo na stałe.

module Kalibracja.UI
import Kalibracja.Core.*

@wrapMethod(DamageDigitsGameController)
protected cb func OnDamageAdded(value: Variant) -> Bool {
  if KalConfig.HideDamageNumbers() {
    return true;
  }
  return wrappedMethod(value);
}
