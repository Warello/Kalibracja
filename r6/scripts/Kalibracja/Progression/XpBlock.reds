// KALIBRACJA — faza 3: wyłączenie levelowania.
// Całe XP (level postaci + biegłości/umiejętności 2.0) jest blokowane. Street Cred zostaje (reputacja w świecie).
// Level postaci w silniku zostaje zamrożony na obecnej wartości (nie da się go usunąć z gry — tylko przestaje rosnąć).
// Punkty atrybutów/perków NIE są blokowane w AddDevelopmentPoints: zwroty przy respecu (TABULA E-RASA)
// muszą działać. Bez XP nie ma level-upów, więc nowe punkty i tak nie powstają (wyjątek: odłamki — przegląd perków).
// Zweryfikowane w fazie 0 (S8).

module Kalibracja.Progression
import Kalibracja.Core.*

@wrapMethod(PlayerDevelopmentData)
public final const func AddExperience(amount: Int32, type: gamedataProficiencyType, telemetryGainReason: telemetryLevelGainReason, opt isDebug: Bool) -> Void {
  if !KalConfig.LevelingDisabled() || isDebug || amount <= 0 || Equals(type, gamedataProficiencyType.StreetCred) {
    wrappedMethod(amount, type, telemetryGainReason, isDebug);
    return;
  }
  KalLog.Info("XP zablokowane: " + ToString(amount) + " "
    + EnumValueToString("gamedataProficiencyType", Cast<Int64>(EnumInt(type))));
}
