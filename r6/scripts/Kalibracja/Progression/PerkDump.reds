// KALIBRACJA — zrzut wszystkich perków (nazwy i opisy w języku gry) do przeglądu "perk po perku".
// Wywoływany z okna debug CET (przycisk "Zrzut perków"). Wynik: linie "PERK|..." w gamelog.log CET.

module Kalibracja.Progression
import Kalibracja.Core.*

public abstract class KalPerkDump {

  public static func Floats(ui: wref<NewPerkLevelUIData_Record>) -> String {
    let s: String = "";
    let i: Int32 = 0;
    if !IsDefined(ui) {
      return "";
    }
    while i < ui.GetFloatValuesCount() {
      s += (i > 0 ? ";" : "") + FloatToStringPrec(ui.GetFloatValuesItem(i), 2);
      i += 1;
    }
    i = 0;
    while i < ui.GetIntValuesCount() {
      s += ";i" + ToString(ui.GetIntValuesItem(i));
      i += 1;
    }
    return s;
  }

  public static func Clean(s: String) -> String {
    let r: String = StrReplaceAll(s, "\n", " ");
    r = StrReplaceAll(r, "\r", " ");
    r = StrReplaceAll(r, "|", "/");
    return r;
  }

  public static func Run(player: ref<PlayerPuppet>) -> Int32 {
    let i: Int32 = 0;
    let count: Int32 = 0;
    let typeName: String;
    let record: ref<NewPerk_Record>;
    let bought: Int32;
    let dev: ref<PlayerDevelopmentData> = PlayerDevelopmentSystem.GetData(player);
    KalLog.Info("PERK|typ|kupiony|nazwa|opis|wartosci");
    while i < EnumInt(gamedataNewPerkType.Count) {
      typeName = EnumValueToString("gamedataNewPerkType", Cast<Int64>(i));
      record = TweakDBInterface.GetNewPerkRecord(TDBID.Create("NewPerks." + typeName));
      bought = IsDefined(dev) ? dev.IsNewPerkBought(IntEnum<gamedataNewPerkType>(i)) : -1;
      if IsDefined(record) {
        ModLog(n"Kalibracja", "PERK|" + typeName + "|" + ToString(bought)
          + "|" + KalPerkDump.Clean(GetLocalizedText(record.Loc_name_key()))
          + "|" + KalPerkDump.Clean(GetLocalizedText(record.Loc_desc_key()))
          + "|" + KalPerkDump.Floats(record.UiData()));
        count += 1;
      } else {
        ModLog(n"Kalibracja", "PERK|" + typeName + "|" + ToString(bought) + "|(brak rekordu)||");
      }
      i += 1;
    }
    KalLog.Info("PERK|koniec|" + ToString(count));
    return count;
  }
}
