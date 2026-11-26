// KALIBRACJA — reguły perków (faza 3, część 2). WYGENEROWANE przez _Kalibracja\tools\gen_perk_rules.ps1
// z _Kalibracja\PERKI.md — nie edytuj ręcznie, zmień PERKI.md (albo generator) i uruchom go ponownie.
//   ❌ Block      — perk nigdy nie działa, także kupiony wcześniej;
//   ✅ Grant      — działa u każdego V na maksymalnym poziomie, bez punktów;
//   🔁 GrantTemp  — jak Grant, tymczasowo (decyzja gracza 2026-11-25), do czasu zbudowania jego ścieżki kalibracji;
//   ✅ GrantRelic — drzewo Reliktu (PL): jak Grant, po odblokowaniu drzewa w fabule (fakt ep1_tree_unlocked);
//   🔁 Bp         — umiejętność broni palnej: działa od progu kalibracji.
// Perki mieszane (✅/❌, 🔁/❌, ✅/🔁) działają w całości — pakietu efektów gry nie da się rozdzielić.

module Kalibracja.Progression
import Kalibracja.Core.*
import Kalibracja.Calibration.*

enum KalPerkRule {
  Unmanaged = 0,
  Block = 1,
  Grant = 2,
  GrantRelic = 3,
  Bp = 4,
  GrantTemp = 5
}

public abstract class KalPerkRules {

  public static func Max2(a: Float, b: Float) -> Float = MaxF(a, b)

  public static func Rule(t: gamedataNewPerkType) -> KalPerkRule {
    switch t {
      case gamedataNewPerkType.Body_Inbetween_Left_3:   // Hiena
      case gamedataNewPerkType.Body_Inbetween_Right_3:   // Schadenfreude
      case gamedataNewPerkType.Body_Left_Perk_2_1:   // Złoty środek
      case gamedataNewPerkType.Body_Left_Perk_2_3:   // Cienka czerwona linia
      case gamedataNewPerkType.Body_Left_Perk_3_1:   // Szatkownica
      case gamedataNewPerkType.Body_Left_Perk_3_2:   // Dziadek do orzechów
      case gamedataNewPerkType.Body_Left_Perk_3_3:   // Siewca grozy
      case gamedataNewPerkType.Body_Left_Perk_3_4:   // Amok
      case gamedataNewPerkType.Body_Master_Perk_1:   // Błędne koło
      case gamedataNewPerkType.Body_Master_Perk_2:   // Nawałnica
      case gamedataNewPerkType.Body_Master_Perk_3:   // Bez znieczulenia
      case gamedataNewPerkType.Body_Right_Perk_2_2:   // Stupor
      case gamedataNewPerkType.Body_Right_Perk_3_2:   // Wstrząs wtórny
      case gamedataNewPerkType.Cool_Central_Perk_1_2:   // Petryfikacja
      case gamedataNewPerkType.Cool_Central_Perk_1_4:   // Szara strefa
      case gamedataNewPerkType.Cool_Central_Perk_2_1:   // Dwie Prawe Ręce
      case gamedataNewPerkType.Cool_Central_Perk_2_2:   // Trzy Tequile
      case gamedataNewPerkType.Cool_Central_Perk_2_3:   // Miłość
      case gamedataNewPerkType.Cool_Central_Perk_2_4:   // Otwarty Rachunek
      case gamedataNewPerkType.Cool_Central_Perk_3_1:   // Cichociemny
      case gamedataNewPerkType.Cool_Central_Perk_3_2:   // Skrytobójca
      case gamedataNewPerkType.Cool_Inbetween_Left_2:   // Stąd do wieczności
      case gamedataNewPerkType.Cool_Left_Perk_2_1:   // Zabójcza Koncentracja
      case gamedataNewPerkType.Cool_Left_Perk_2_2:   // Kolekcjoner kości
      case gamedataNewPerkType.Cool_Left_Perk_2_4:   // Serce z kamienia
      case gamedataNewPerkType.Cool_Left_Perk_3_1:   // Szybkoręki
      case gamedataNewPerkType.Cool_Left_Perk_3_2:   // W samo południe
      case gamedataNewPerkType.Cool_Left_Perk_3_3:   // Gwiazda szeryfa
      case gamedataNewPerkType.Cool_Left_Perk_3_4:   // Ponury żniwiarz
      case gamedataNewPerkType.Cool_Master_Perk_1:   // Stalowe nerwy
      case gamedataNewPerkType.Cool_Master_Perk_4:   // Styl ponad treścią
      case gamedataNewPerkType.Cool_Right_Milestone_1:   // Mordercza intuicja
      case gamedataNewPerkType.Cool_Right_Milestone_3:   // Żonglerka
      case gamedataNewPerkType.Cool_Right_Perk_1_2:   // Bez ostrzeżenia
      case gamedataNewPerkType.Cool_Right_Perk_2_1:   // Korozja
      case gamedataNewPerkType.Cool_Right_Perk_2_3:   // Cykuta
      case gamedataNewPerkType.Cool_Right_Perk_2_4:   // Prawa ręka ciemności
      case gamedataNewPerkType.Cool_Right_Perk_3_1:   // Windykator
      case gamedataNewPerkType.Cool_Right_Perk_3_4:   // Kuglarstwo
      case gamedataNewPerkType.Intelligence_Central_Perk_1_1:   // Propagacja
      case gamedataNewPerkType.Intelligence_Central_Perk_1_2:   // Inwigilacja
      case gamedataNewPerkType.Intelligence_Central_Perk_1_3:   // Subordynacja
      case gamedataNewPerkType.Intelligence_Central_Perk_2_1:   // Spekulacja
      case gamedataNewPerkType.Intelligence_Central_Perk_2_3:   // Koniunktura
      case gamedataNewPerkType.Intelligence_Central_Perk_3_1:   // Czarna magia
      case gamedataNewPerkType.Intelligence_Inbetween_Left_2:   // Restytucja
      case gamedataNewPerkType.Intelligence_Inbetween_Left_3:   // Retrybucja
      case gamedataNewPerkType.Intelligence_Inbetween_Right_2:   // Recyrkulacja
      case gamedataNewPerkType.Intelligence_Left_Perk_1_1:   // Dekoncentracja
      case gamedataNewPerkType.Intelligence_Left_Perk_2_2:   // Obieg zamknięty
      case gamedataNewPerkType.Intelligence_Left_Perk_2_4:   // Synergia
      case gamedataNewPerkType.Intelligence_Left_Perk_3_1:   // Precedencja
      case gamedataNewPerkType.Intelligence_Left_Perk_3_2:   // Dopalacz
      case gamedataNewPerkType.Intelligence_Right_Perk_2_2:   // Kalkulacja
      case gamedataNewPerkType.Intelligence_Right_Perk_3_2:   // Czarna seria
      case gamedataNewPerkType.Reflexes_Central_Perk_2_3:   // Suprarenina
      case gamedataNewPerkType.Reflexes_Central_Perk_3_3:   // Latawiec
      case gamedataNewPerkType.Reflexes_Left_Perk_2_2:   // Kalejdoskop
      case gamedataNewPerkType.Reflexes_Left_Perk_2_3:   // Zen
      case gamedataNewPerkType.Reflexes_Left_Perk_2_4:   // Widzenie tunelowe
      case gamedataNewPerkType.Reflexes_Left_Perk_3_2:   // Brawura
      case gamedataNewPerkType.Reflexes_Left_Perk_3_3:   // Żyleta
      case gamedataNewPerkType.Reflexes_Left_Perk_3_4:   // Memento mori
      case gamedataNewPerkType.Reflexes_Master_Perk_1:   // Przestrzelina
      case gamedataNewPerkType.Reflexes_Master_Perk_2:   // Aprowizacja
      case gamedataNewPerkType.Reflexes_Master_Perk_3:   // Wisząca Skała
      case gamedataNewPerkType.Reflexes_Right_Perk_3_1:   // Tańczący z ostrzami
      case gamedataNewPerkType.Reflexes_Right_Perk_3_3:   // Makiawelizm
      case gamedataNewPerkType.Tech_Central_Perk_2_1:   // Bonifikata
      case gamedataNewPerkType.Tech_Central_Perk_2_2:   // H+
      case gamedataNewPerkType.Tech_Central_Perk_2_3:   // Talizman
      case gamedataNewPerkType.Tech_Central_Perk_3_1:   // Na gwarancji
      case gamedataNewPerkType.Tech_Inbetween_Left_3:   // Wyrzutnia zagłady
      case gamedataNewPerkType.Tech_Left_Milestone_1:   // Trzy ćwierci do śmierci
      case gamedataNewPerkType.Tech_Left_Perk_1_1:   // Transfuzja
      case gamedataNewPerkType.Tech_Left_Perk_1_2:   // Pierwsza pomoc
      case gamedataNewPerkType.Tech_Left_Perk_2_1:   // Deszcz zawleczek
      case gamedataNewPerkType.Tech_Left_Perk_2_2:   // Światełko w tunelu
      case gamedataNewPerkType.Tech_Left_Perk_2_4:   // Artyleria
      case gamedataNewPerkType.Tech_Left_Perk_3_01:   // Chrzest ognia
      case gamedataNewPerkType.Tech_Left_Perk_3_2:   // Grona gniewu
      case gamedataNewPerkType.Tech_Left_Perk_3_3:   // Czarny piątek
      case gamedataNewPerkType.Tech_Left_Perk_3_4:   // Pancernik
      case gamedataNewPerkType.Tech_Master_Perk_5:   // Władca piorunów
      case gamedataNewPerkType.Tech_Right_Perk_3_4:   // Elektrostatyka
        return KalPerkRule.Block;
      case gamedataNewPerkType.Body_Central_Milestone_1:   // Regeneracja
      case gamedataNewPerkType.Body_Central_Milestone_3:   // Euforia
      case gamedataNewPerkType.Body_Central_Perk_1_1:   // Endorfina
      case gamedataNewPerkType.Body_Central_Perk_1_2:   // Feniks z popiołów
      case gamedataNewPerkType.Body_Central_Perk_1_3:   // Mobilizacja
      case gamedataNewPerkType.Body_Central_Perk_1_4:   // Doping
      case gamedataNewPerkType.Body_Central_Perk_3_1:   // Strefa komfortu
      case gamedataNewPerkType.Body_Central_Perk_3_2:   // Żywiołak
      case gamedataNewPerkType.Body_Central_Perk_3_4:   // Czołg
      case gamedataNewPerkType.Body_Right_Milestone_1:   // Blacharz
      case gamedataNewPerkType.Body_Right_Milestone_3:   // Trzęsienie ziemi
      case gamedataNewPerkType.Body_Right_Perk_3_1:   // Epicentrum
      case gamedataNewPerkType.Cool_Central_Perk_1_1:   // Chowany
      case gamedataNewPerkType.Cool_Inbetween_Left_3:   // Uwierz w ducha
      case gamedataNewPerkType.Cool_Left_Milestone_1:   // Rajdowiec
      case gamedataNewPerkType.Intelligence_Central_Milestone_3:   // Anabioza
      case gamedataNewPerkType.Intelligence_Central_Perk_3_2:   // Sublimacja
      case gamedataNewPerkType.Intelligence_Central_Perk_3_3:   // Va banque
      case gamedataNewPerkType.Intelligence_Master_Perk_3:   // Głęboka Anabioza
      case gamedataNewPerkType.Intelligence_Master_Perk_4:   // Manipulacja
      case gamedataNewPerkType.Intelligence_Right_Milestone_1:   // Formuła 1111
      case gamedataNewPerkType.Reflexes_Central_Perk_2_2:   // Dmuchawiec
      case gamedataNewPerkType.Reflexes_Inbetween_Left_3:   // Podniebny Kerenzikov
      case gamedataNewPerkType.Tech_Central_Milestone_2:   // Złota rączka
      case gamedataNewPerkType.Tech_Central_Milestone_3:   // Licencja na nawszczepianie
      case gamedataNewPerkType.Tech_Central_Perk_2_4:   // Żelazna kurtyna
      case gamedataNewPerkType.Tech_Central_Perk_3_2:   // Podwójna specjalizacja
      case gamedataNewPerkType.Tech_Central_Perk_3_3:   // Niebiańska harmonia
      case gamedataNewPerkType.Tech_Central_Perk_3_4:   // Cyborg
      case gamedataNewPerkType.Tech_Inbetween_Right_2:   // Koneser
      case gamedataNewPerkType.Tech_Left_Milestone_2:   // Lekomania
      case gamedataNewPerkType.Tech_Left_Milestone_3:   // Maniak
      case gamedataNewPerkType.Tech_Master_Perk_2:   // Tykająca bomba
      case gamedataNewPerkType.Tech_Master_Perk_3:   // Edgerunner
      case gamedataNewPerkType.Tech_Right_Milestone_1:   // Mechanik
      case gamedataNewPerkType.Tech_Right_Perk_3_1:   // Embargo
        return KalPerkRule.Grant;
      case gamedataNewPerkType.Intelligence_Right_Milestone_2:   // Specjalizacja
      case gamedataNewPerkType.Intelligence_Right_Milestone_3:   // Iluminacja
      case gamedataNewPerkType.Intelligence_Right_Perk_2_1:   // Obsesja
      case gamedataNewPerkType.Intelligence_Right_Perk_3_1:   // Pryzmat
      case gamedataNewPerkType.Tech_Left_Perk_2_3:   // Na sygnale
        return KalPerkRule.GrantTemp;
      case gamedataNewPerkType.Espionage_Central_Milestone_1:   // Jailbreak systemu
      case gamedataNewPerkType.Espionage_Central_Perk_1_1:   // Inwersja priorytetów
      case gamedataNewPerkType.Espionage_Central_Perk_1_2:   // Przetaktowanie kontrolera
      case gamedataNewPerkType.Espionage_Central_Perk_1_3:   // Tunelowanie danych
      case gamedataNewPerkType.Espionage_Central_Perk_1_4:   // Mapowanie pamięci
      case gamedataNewPerkType.Espionage_Left_Milestone_Perk:   // Ukrycie wzorca
      case gamedataNewPerkType.Espionage_Left_Perk_1_2:   // Protokołowanie sensoryczne
      case gamedataNewPerkType.Espionage_Right_Milestone_1:   // Skanowanie podatności
      case gamedataNewPerkType.Espionage_Right_Perk_1_1:   // Eskalacja uprawnień
        return KalPerkRule.GrantRelic;
      case gamedataNewPerkType.Body_Left_Milestone_2:
      case gamedataNewPerkType.Body_Left_Milestone_3:
      case gamedataNewPerkType.Body_Left_Perk_2_4:
      case gamedataNewPerkType.Cool_Central_Milestone_2:
      case gamedataNewPerkType.Cool_Left_Milestone_2:
      case gamedataNewPerkType.Cool_Left_Milestone_3:
      case gamedataNewPerkType.Cool_Left_Perk_2_3:
      case gamedataNewPerkType.Cool_Master_Perk_2:
      case gamedataNewPerkType.Reflexes_Central_Perk_1_2:
      case gamedataNewPerkType.Reflexes_Central_Perk_1_4:
      case gamedataNewPerkType.Reflexes_Left_Milestone_2:
      case gamedataNewPerkType.Reflexes_Left_Milestone_3:
      case gamedataNewPerkType.Reflexes_Left_Perk_3_1:
      case gamedataNewPerkType.Tech_Right_Milestone_3:
      case gamedataNewPerkType.Tech_Right_Perk_3_2:
      case gamedataNewPerkType.Tech_Right_Perk_3_3:
      case gamedataNewPerkType.Intelligence_Central_Milestone_1:
      case gamedataNewPerkType.Intelligence_Central_Milestone_2:
      case gamedataNewPerkType.Intelligence_Central_Perk_2_2:
      case gamedataNewPerkType.Intelligence_Central_Perk_2_4:
      case gamedataNewPerkType.Intelligence_Left_Milestone_1:
      case gamedataNewPerkType.Intelligence_Left_Milestone_2:
      case gamedataNewPerkType.Intelligence_Left_Milestone_3:
      case gamedataNewPerkType.Intelligence_Left_Perk_1_2:
      case gamedataNewPerkType.Intelligence_Left_Perk_2_1:
      case gamedataNewPerkType.Intelligence_Left_Perk_2_3:
      case gamedataNewPerkType.Intelligence_Master_Perk_1:
      case gamedataNewPerkType.Body_Master_Perk_5:
      case gamedataNewPerkType.Body_Right_Milestone_2:
      case gamedataNewPerkType.Body_Right_Perk_2_1:
      case gamedataNewPerkType.Body_Right_Perk_2_3:
      case gamedataNewPerkType.Body_Right_Perk_2_4:
      case gamedataNewPerkType.Cool_Central_Milestone_1:
      case gamedataNewPerkType.Cool_Central_Milestone_3:
      case gamedataNewPerkType.Cool_Central_Perk_3_4:
      case gamedataNewPerkType.Cool_Inbetween_Right_3:
      case gamedataNewPerkType.Cool_Right_Milestone_2:
      case gamedataNewPerkType.Cool_Right_Perk_1_1:
      case gamedataNewPerkType.Cool_Right_Perk_2_2:
      case gamedataNewPerkType.Cool_Right_Perk_3_2:
      case gamedataNewPerkType.Cool_Right_Perk_3_3:
      case gamedataNewPerkType.Intelligence_Left_Perk_3_4:
      case gamedataNewPerkType.Reflexes_Central_Milestone_1:
      case gamedataNewPerkType.Reflexes_Central_Milestone_2:
      case gamedataNewPerkType.Reflexes_Central_Milestone_3:
      case gamedataNewPerkType.Reflexes_Central_Perk_1_1:
      case gamedataNewPerkType.Reflexes_Central_Perk_1_3:
      case gamedataNewPerkType.Reflexes_Central_Perk_2_1:
      case gamedataNewPerkType.Reflexes_Central_Perk_2_4:
      case gamedataNewPerkType.Reflexes_Central_Perk_3_2:
      case gamedataNewPerkType.Reflexes_Inbetween_Right_2:
      case gamedataNewPerkType.Reflexes_Left_Milestone_1:
      case gamedataNewPerkType.Reflexes_Master_Perk_5:
      case gamedataNewPerkType.Reflexes_Right_Milestone_2:
      case gamedataNewPerkType.Reflexes_Right_Milestone_3:
      case gamedataNewPerkType.Reflexes_Right_Perk_2_1:
      case gamedataNewPerkType.Reflexes_Right_Perk_2_2:
      case gamedataNewPerkType.Reflexes_Right_Perk_2_3:
      case gamedataNewPerkType.Reflexes_Right_Perk_3_4:
        return KalPerkRule.Bp;
    }
    return KalPerkRule.Unmanaged;
  }

  // Próg kalibracji dla perków 🔁 broni palnej
  public static func BpThreshold(t: gamedataNewPerkType) -> Float {
    switch t {
      case gamedataNewPerkType.Body_Left_Milestone_2: return 0.50;
      case gamedataNewPerkType.Body_Left_Milestone_3: return 0.90;
      case gamedataNewPerkType.Body_Left_Perk_2_4: return 0.40;
      case gamedataNewPerkType.Cool_Central_Milestone_2: return 0.35;
      case gamedataNewPerkType.Cool_Left_Milestone_2: return 0.50;
      case gamedataNewPerkType.Cool_Left_Milestone_3: return 0.85;
      case gamedataNewPerkType.Cool_Left_Perk_2_3: return 0.70;
      case gamedataNewPerkType.Cool_Master_Perk_2: return 0.90;
      case gamedataNewPerkType.Reflexes_Central_Perk_1_2: return 0.35;
      case gamedataNewPerkType.Reflexes_Central_Perk_1_4: return 0.50;
      case gamedataNewPerkType.Reflexes_Left_Milestone_2: return 0.50;
      case gamedataNewPerkType.Reflexes_Left_Milestone_3: return 0.75;
      case gamedataNewPerkType.Reflexes_Left_Perk_3_1: return 0.75;
      case gamedataNewPerkType.Tech_Right_Milestone_3: return 0.60;
      case gamedataNewPerkType.Tech_Right_Perk_3_2: return 0.80;
      case gamedataNewPerkType.Tech_Right_Perk_3_3: return 0.80;
      case gamedataNewPerkType.Intelligence_Central_Milestone_1: return 0.30;
      case gamedataNewPerkType.Intelligence_Central_Milestone_2: return 0.50;
      case gamedataNewPerkType.Intelligence_Central_Perk_2_2: return 0.60;
      case gamedataNewPerkType.Intelligence_Central_Perk_2_4: return 0.70;
      case gamedataNewPerkType.Intelligence_Left_Milestone_1: return 0.25;
      case gamedataNewPerkType.Intelligence_Left_Milestone_2: return 0.50;
      case gamedataNewPerkType.Intelligence_Left_Milestone_3: return 0.80;
      case gamedataNewPerkType.Intelligence_Left_Perk_1_2: return 0.30;
      case gamedataNewPerkType.Intelligence_Left_Perk_2_1: return 0.40;
      case gamedataNewPerkType.Intelligence_Left_Perk_2_3: return 0.75;
      case gamedataNewPerkType.Intelligence_Master_Perk_1: return 0.95;
      case gamedataNewPerkType.Body_Master_Perk_5: return 0.75;
      case gamedataNewPerkType.Body_Right_Milestone_2: return 0.40;
      case gamedataNewPerkType.Body_Right_Perk_2_1: return 0.60;
      case gamedataNewPerkType.Body_Right_Perk_2_3: return 0.50;
      case gamedataNewPerkType.Body_Right_Perk_2_4: return 0.70;
      case gamedataNewPerkType.Cool_Central_Milestone_1: return 0.25;
      case gamedataNewPerkType.Cool_Central_Milestone_3: return 0.60;
      case gamedataNewPerkType.Cool_Central_Perk_3_4: return 0.80;
      case gamedataNewPerkType.Cool_Inbetween_Right_3: return 0.80;
      case gamedataNewPerkType.Cool_Right_Milestone_2: return 0.50;
      case gamedataNewPerkType.Cool_Right_Perk_1_1: return 0.40;
      case gamedataNewPerkType.Cool_Right_Perk_2_2: return 0.65;
      case gamedataNewPerkType.Cool_Right_Perk_3_2: return 0.90;
      case gamedataNewPerkType.Cool_Right_Perk_3_3: return 0.40;
      case gamedataNewPerkType.Intelligence_Left_Perk_3_4: return 0.75;
      case gamedataNewPerkType.Reflexes_Central_Milestone_1: return 0.15;
      case gamedataNewPerkType.Reflexes_Central_Milestone_2: return 0.25;
      case gamedataNewPerkType.Reflexes_Central_Milestone_3: return 0.60;
      case gamedataNewPerkType.Reflexes_Central_Perk_1_1: return 0.20;
      case gamedataNewPerkType.Reflexes_Central_Perk_1_3: return 0.35;
      case gamedataNewPerkType.Reflexes_Central_Perk_2_1: return 0.50;
      case gamedataNewPerkType.Reflexes_Central_Perk_2_4: return 0.70;
      case gamedataNewPerkType.Reflexes_Central_Perk_3_2: return 0.75;
      case gamedataNewPerkType.Reflexes_Inbetween_Right_2: return 0.60;
      case gamedataNewPerkType.Reflexes_Left_Milestone_1: return 0.45;
      case gamedataNewPerkType.Reflexes_Master_Perk_5: return 0.90;
      case gamedataNewPerkType.Reflexes_Right_Milestone_2: return 0.50;
      case gamedataNewPerkType.Reflexes_Right_Milestone_3: return 0.75;
      case gamedataNewPerkType.Reflexes_Right_Perk_2_1: return 0.70;
      case gamedataNewPerkType.Reflexes_Right_Perk_2_2: return 0.40;
      case gamedataNewPerkType.Reflexes_Right_Perk_2_3: return 0.85;
      case gamedataNewPerkType.Reflexes_Right_Perk_3_4: return 0.95;
    }
    return 2.0;
  }

  // Kalibracja liczona do progu: efektywna klasy (0,4 ogólnej + 0,6 klasy); perki 'BP ogólna' — sama ogólna
  public static func BpValue(t: gamedataNewPerkType, s: ref<KalibracjaSystem>) -> Float {
    switch t {
      case gamedataNewPerkType.Body_Left_Milestone_2: return KalPerkRules.Max2(s.GetEffective(KalWeaponClass.Shotgun), s.GetEffective(KalWeaponClass.Heavy));
      case gamedataNewPerkType.Body_Left_Milestone_3: return KalPerkRules.Max2(s.GetEffective(KalWeaponClass.Shotgun), s.GetEffective(KalWeaponClass.Heavy));
      case gamedataNewPerkType.Body_Left_Perk_2_4: return s.GetEffective(KalWeaponClass.Heavy);
      case gamedataNewPerkType.Cool_Central_Milestone_2: return s.GetEffective(KalWeaponClass.Pistol);
      case gamedataNewPerkType.Cool_Left_Milestone_2: return s.GetEffective(KalWeaponClass.Precision);
      case gamedataNewPerkType.Cool_Left_Milestone_3: return s.GetEffective(KalWeaponClass.Precision);
      case gamedataNewPerkType.Cool_Left_Perk_2_3: return s.GetEffective(KalWeaponClass.Precision);
      case gamedataNewPerkType.Cool_Master_Perk_2: return s.GetGeneral();
      case gamedataNewPerkType.Reflexes_Central_Perk_1_2: return s.GetGeneral();
      case gamedataNewPerkType.Reflexes_Central_Perk_1_4: return s.GetGeneral();
      case gamedataNewPerkType.Reflexes_Left_Milestone_2: return KalPerkRules.Max2(s.GetEffective(KalWeaponClass.Rifle), s.GetEffective(KalWeaponClass.Smg));
      case gamedataNewPerkType.Reflexes_Left_Milestone_3: return s.GetGeneral();
      case gamedataNewPerkType.Reflexes_Left_Perk_3_1: return s.GetGeneral();
      case gamedataNewPerkType.Tech_Right_Milestone_3: return s.GetGeneral();
      case gamedataNewPerkType.Tech_Right_Perk_3_2: return s.GetGeneral();
      case gamedataNewPerkType.Tech_Right_Perk_3_3: return s.GetGeneral();
      case gamedataNewPerkType.Intelligence_Central_Milestone_1: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Intelligence_Central_Milestone_2: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Intelligence_Central_Perk_2_2: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Intelligence_Central_Perk_2_4: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Intelligence_Left_Milestone_1: return s.GetNetEffective(KalNetTrack.Devices);
      case gamedataNewPerkType.Intelligence_Left_Milestone_2: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Intelligence_Left_Milestone_3: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Intelligence_Left_Perk_1_2: return s.GetNetEffective(KalNetTrack.Breach);
      case gamedataNewPerkType.Intelligence_Left_Perk_2_1: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Intelligence_Left_Perk_2_3: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Intelligence_Master_Perk_1: return s.GetNetEffective(KalNetTrack.Targets);
      case gamedataNewPerkType.Body_Master_Perk_5: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Body_Right_Milestone_2: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Body_Right_Perk_2_1: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Body_Right_Perk_2_3: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Body_Right_Perk_2_4: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Cool_Central_Milestone_1: return s.GetBody(KalBodyTrack.Stealth);
      case gamedataNewPerkType.Cool_Central_Milestone_3: return s.GetBody(KalBodyTrack.Stealth);
      case gamedataNewPerkType.Cool_Central_Perk_3_4: return s.GetBody(KalBodyTrack.Stealth);
      case gamedataNewPerkType.Cool_Inbetween_Right_3: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Cool_Right_Milestone_2: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Cool_Right_Perk_1_1: return s.GetBody(KalBodyTrack.Stealth);
      case gamedataNewPerkType.Cool_Right_Perk_2_2: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Cool_Right_Perk_3_2: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Cool_Right_Perk_3_3: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Intelligence_Left_Perk_3_4: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Reflexes_Central_Milestone_1: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Central_Milestone_2: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Central_Milestone_3: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Central_Perk_1_1: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Central_Perk_1_3: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Central_Perk_2_1: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Central_Perk_2_4: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Central_Perk_3_2: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Inbetween_Right_2: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Reflexes_Left_Milestone_1: return s.GetBody(KalBodyTrack.Reflex);
      case gamedataNewPerkType.Reflexes_Master_Perk_5: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Reflexes_Right_Milestone_2: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Reflexes_Right_Milestone_3: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Reflexes_Right_Perk_2_1: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Reflexes_Right_Perk_2_2: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Reflexes_Right_Perk_2_3: return s.GetBody(KalBodyTrack.Melee);
      case gamedataNewPerkType.Reflexes_Right_Perk_3_4: return s.GetBody(KalBodyTrack.Melee);
    }
    return 0.0;
  }

  // Nazwa ścieżki kalibracji, która odblokowuje perk 🔁 broni palnej
  public static func BpTrack(t: gamedataNewPerkType) -> String {
    switch t {
      case gamedataNewPerkType.Body_Left_Milestone_2: return "kalibracja strzelb lub broni ciężkiej";
      case gamedataNewPerkType.Body_Left_Milestone_3: return "kalibracja strzelb lub broni ciężkiej";
      case gamedataNewPerkType.Body_Left_Perk_2_4: return "kalibracja broni ciężkiej";
      case gamedataNewPerkType.Cool_Central_Milestone_2: return "kalibracja broni krótkiej";
      case gamedataNewPerkType.Cool_Left_Milestone_2: return "kalibracja broni precyzyjnej";
      case gamedataNewPerkType.Cool_Left_Milestone_3: return "kalibracja broni precyzyjnej";
      case gamedataNewPerkType.Cool_Left_Perk_2_3: return "kalibracja broni precyzyjnej";
      case gamedataNewPerkType.Cool_Master_Perk_2: return "ogólne sprzężenie oko-ręka";
      case gamedataNewPerkType.Reflexes_Central_Perk_1_2: return "ogólne sprzężenie oko-ręka";
      case gamedataNewPerkType.Reflexes_Central_Perk_1_4: return "ogólne sprzężenie oko-ręka";
      case gamedataNewPerkType.Reflexes_Left_Milestone_2: return "kalibracja karabinów lub pistoletów maszynowych";
      case gamedataNewPerkType.Reflexes_Left_Milestone_3: return "ogólne sprzężenie oko-ręka";
      case gamedataNewPerkType.Reflexes_Left_Perk_3_1: return "ogólne sprzężenie oko-ręka";
      case gamedataNewPerkType.Tech_Right_Milestone_3: return "ogólne sprzężenie oko-ręka (broń Tech)";
      case gamedataNewPerkType.Tech_Right_Perk_3_2: return "ogólne sprzężenie oko-ręka (broń Tech)";
      case gamedataNewPerkType.Tech_Right_Perk_3_3: return "ogólne sprzężenie oko-ręka (broń Tech)";
      case gamedataNewPerkType.Intelligence_Central_Milestone_1: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Intelligence_Central_Milestone_2: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Intelligence_Central_Perk_2_2: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Intelligence_Central_Perk_2_4: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Intelligence_Left_Milestone_1: return "kalibracja netrunningu (urządzenia)";
      case gamedataNewPerkType.Intelligence_Left_Milestone_2: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Intelligence_Left_Milestone_3: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Intelligence_Left_Perk_1_2: return "kalibracja netrunningu (breach)";
      case gamedataNewPerkType.Intelligence_Left_Perk_2_1: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Intelligence_Left_Perk_2_3: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Intelligence_Master_Perk_1: return "kalibracja netrunningu (cele)";
      case gamedataNewPerkType.Body_Master_Perk_5: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Body_Right_Milestone_2: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Body_Right_Perk_2_1: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Body_Right_Perk_2_3: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Body_Right_Perk_2_4: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Cool_Central_Milestone_1: return "kalibracja skradania";
      case gamedataNewPerkType.Cool_Central_Milestone_3: return "kalibracja skradania";
      case gamedataNewPerkType.Cool_Central_Perk_3_4: return "kalibracja skradania";
      case gamedataNewPerkType.Cool_Inbetween_Right_3: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Cool_Right_Milestone_2: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Cool_Right_Perk_1_1: return "kalibracja skradania";
      case gamedataNewPerkType.Cool_Right_Perk_2_2: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Cool_Right_Perk_3_2: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Cool_Right_Perk_3_3: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Intelligence_Left_Perk_3_4: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Reflexes_Central_Milestone_1: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Central_Milestone_2: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Central_Milestone_3: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Central_Perk_1_1: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Central_Perk_1_3: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Central_Perk_2_1: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Central_Perk_2_4: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Central_Perk_3_2: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Inbetween_Right_2: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Reflexes_Left_Milestone_1: return "kalibracja odruchów";
      case gamedataNewPerkType.Reflexes_Master_Perk_5: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Reflexes_Right_Milestone_2: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Reflexes_Right_Milestone_3: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Reflexes_Right_Perk_2_1: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Reflexes_Right_Perk_2_2: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Reflexes_Right_Perk_2_3: return "kalibracja walki wręcz";
      case gamedataNewPerkType.Reflexes_Right_Perk_3_4: return "kalibracja walki wręcz";
    }
    return "";
  }

  // Docelowa ścieżka dla perków 🔁 nadanych tymczasowo
  public static func TempTrack(t: gamedataNewPerkType) -> String {
    switch t {
      case gamedataNewPerkType.Intelligence_Right_Milestone_2: return "kalibracja smart-linku";
      case gamedataNewPerkType.Intelligence_Right_Milestone_3: return "kalibracja smart-linku 80%";
      case gamedataNewPerkType.Intelligence_Right_Perk_2_1: return "kalibracja smart-linku 50%";
      case gamedataNewPerkType.Intelligence_Right_Perk_3_1: return "kalibracja smart-linku 65%";
      case gamedataNewPerkType.Tech_Left_Perk_2_3: return "ścieżka Kondycja";
    }
    return "";
  }

  // Uzasadnienie decyzji z przeglądu (kolumna PERKI.md)
  public static func Note(t: gamedataNewPerkType) -> String {
    switch t {
      case gamedataNewPerkType.Body_Central_Milestone_1: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Central_Milestone_3: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Central_Perk_1_1: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Central_Perk_1_2: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Central_Perk_1_3: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Central_Perk_1_4: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Central_Perk_3_1: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Central_Perk_3_2: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Central_Perk_3_4: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Body_Inbetween_Left_3: return "nagroda za zabijanie, sprzeczna z zasadą moda: rozwój tylko od użycia";
      case gamedataNewPerkType.Body_Inbetween_Right_3: return "nagroda za zabijanie, sprzeczna z zasadą moda: rozwój tylko od użycia";
      case gamedataNewPerkType.Body_Left_Milestone_2: return "BP-strz / BP-ciężka 50% (zachowanie zależnie od tego, co faktycznie daje; do sprawdzenia)";
      case gamedataNewPerkType.Body_Left_Milestone_3: return "BP-strz / BP-ciężka 90% (do sprawdzenia)";
      case gamedataNewPerkType.Body_Left_Perk_2_1: return "robi to kalibracja";
      case gamedataNewPerkType.Body_Left_Perk_2_3: return "bonus liczbowy";
      case gamedataNewPerkType.Body_Left_Perk_2_4: return "BP-ciężka 40%: „nauczyłeś się nosić ten ciężar”";
      case gamedataNewPerkType.Body_Left_Perk_3_1: return "nagroda za zabijanie";
      case gamedataNewPerkType.Body_Left_Perk_3_2: return "bonus liczbowy";
      case gamedataNewPerkType.Body_Left_Perk_3_3: return "pancerz robi model penetracji";
      case gamedataNewPerkType.Body_Left_Perk_3_4: return "model stref: z bliska strzelba = P3 i tak zabija";
      case gamedataNewPerkType.Body_Master_Perk_1: return "bonus liczbowy";
      case gamedataNewPerkType.Body_Master_Perk_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Body_Master_Perk_3: return "nagroda za zabijanie";
      case gamedataNewPerkType.Body_Master_Perk_5: return "WR-obuch 75%: technika walki";
      case gamedataNewPerkType.Body_Right_Milestone_1: return "jazda poza zakresem moda; zostaje jak jest";
      case gamedataNewPerkType.Body_Right_Milestone_2: return "WR-obuch 40%";
      case gamedataNewPerkType.Body_Right_Milestone_3: return "funkcja wszczepu nóg (Wzmocnione ścięgna). Działa, gdy masz wszczep";
      case gamedataNewPerkType.Body_Right_Perk_2_1: return "WR-obuch 60%: blokowanie kul to technika";
      case gamedataNewPerkType.Body_Right_Perk_2_2: return "bonus liczbowy";
      case gamedataNewPerkType.Body_Right_Perk_2_3: return "WR-obuch 50%: pasuje do modelu „reakcja zamiast liczby”";
      case gamedataNewPerkType.Body_Right_Perk_2_4: return "WR-obuch 70%: silny atak obuchem „odstrzeliwuje płytę” (degradacja pancerza z modelu)";
      case gamedataNewPerkType.Body_Right_Perk_3_1: return "fizyka wszczepu nóg";
      case gamedataNewPerkType.Body_Right_Perk_3_2: return "bonus liczbowy";
      case gamedataNewPerkType.Cool_Central_Milestone_1: return "SK 25%: tylko szybkość skradania, bez redukcji obrażeń";
      case gamedataNewPerkType.Cool_Central_Milestone_2: return "BP-pist 35%: „umiesz już prowadzić dwie lufy”. Kara rozrzutu z planu 1.3";
      case gamedataNewPerkType.Cool_Central_Milestone_3: return "SK 60%";
      case gamedataNewPerkType.Cool_Central_Perk_1_1: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Cool_Central_Perk_1_2: return "bonus liczbowy";
      case gamedataNewPerkType.Cool_Central_Perk_1_4: return "robi to kalibracja SK (narastanie wykrycia ×0,6)";
      case gamedataNewPerkType.Cool_Central_Perk_2_1: return "robi to kalibracja BP-pist";
      case gamedataNewPerkType.Cool_Central_Perk_2_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Central_Perk_2_3: return "bonus liczbowy";
      case gamedataNewPerkType.Cool_Central_Perk_2_4: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Central_Perk_3_1: return "bonus liczbowy";
      case gamedataNewPerkType.Cool_Central_Perk_3_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Central_Perk_3_4: return "SK 80%";
      case gamedataNewPerkType.Cool_Inbetween_Left_2: return "zależy od Koncentracji (patrz niżej)";
      case gamedataNewPerkType.Cool_Inbetween_Left_3: return "funkcja wszczepu Kamuflaż optyczny";
      case gamedataNewPerkType.Cool_Inbetween_Right_3: return "WR-ostrza 80% (broń miotana)";
      case gamedataNewPerkType.Cool_Left_Milestone_1: return "część „Sandevistan w aucie” jako funkcja wszczepu; +25% obrażeń ❌";
      case gamedataNewPerkType.Cool_Left_Milestone_2: return "BP-prec 50%: „Kiroshi zwalnia percepcję przy celowaniu”, pasuje do fikcji";
      case gamedataNewPerkType.Cool_Left_Milestone_3: return "BP-prec 85%: brak rozrzutu pierwszego strzału przy pełnej staminie; +50% obrażeń ❌";
      case gamedataNewPerkType.Cool_Left_Perk_2_1: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Left_Perk_2_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Left_Perk_2_3: return "BP-prec 70%";
      case gamedataNewPerkType.Cool_Left_Perk_2_4: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Left_Perk_3_1: return "robi to kalibracja (dobycie)";
      case gamedataNewPerkType.Cool_Left_Perk_3_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Left_Perk_3_3: return "model stref: głowa zabija niezależnie od obrażeń";
      case gamedataNewPerkType.Cool_Left_Perk_3_4: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Master_Perk_1: return "model stref";
      case gamedataNewPerkType.Cool_Master_Perk_2: return "BP 90% (ogólna)";
      case gamedataNewPerkType.Cool_Master_Perk_4: return "bonus liczbowy";
      case gamedataNewPerkType.Cool_Right_Milestone_1: return "sprzeczne z „bez liczb”";
      case gamedataNewPerkType.Cool_Right_Milestone_2: return "WR-ostrza 50%";
      case gamedataNewPerkType.Cool_Right_Milestone_3: return "krytyki nie istnieją w modelu";
      case gamedataNewPerkType.Cool_Right_Perk_1_1: return "SK 40%";
      case gamedataNewPerkType.Cool_Right_Perk_1_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Cool_Right_Perk_2_1: return "trucizna na maszynę nie ma sensu fizycznie";
      case gamedataNewPerkType.Cool_Right_Perk_2_2: return "WR-ostrza 65%: „efekt zamiast liczby”";
      case gamedataNewPerkType.Cool_Right_Perk_2_3: return "bonus obrażeń";
      case gamedataNewPerkType.Cool_Right_Perk_2_4: return "nagroda liczbowa";
      case gamedataNewPerkType.Cool_Right_Perk_3_1: return "bonus liczbowy";
      case gamedataNewPerkType.Cool_Right_Perk_3_2: return "WR-ostrza 90%";
      case gamedataNewPerkType.Cool_Right_Perk_3_3: return "WR-ostrza 40%: wprawa w rzucie";
      case gamedataNewPerkType.Cool_Right_Perk_3_4: return "bonus liczbowy";
      case gamedataNewPerkType.Espionage_Central_Milestone_1: return "fabuła PL (Relikt); punkty Reliktu pochodzą z fabuły, nie z XP";
      case gamedataNewPerkType.Espionage_Central_Perk_1_1: return "fabuła PL (Relikt)";
      case gamedataNewPerkType.Espionage_Central_Perk_1_2: return "fabuła PL (Relikt)";
      case gamedataNewPerkType.Espionage_Central_Perk_1_3: return "fabuła PL (Relikt)";
      case gamedataNewPerkType.Espionage_Central_Perk_1_4: return "fabuła PL (Relikt); świetnie pasuje do modelu ran";
      case gamedataNewPerkType.Espionage_Left_Milestone_Perk: return "fabuła PL (Relikt)";
      case gamedataNewPerkType.Espionage_Left_Perk_1_2: return "fabuła PL (Relikt)";
      case gamedataNewPerkType.Espionage_Right_Milestone_1: return "fabuła PL (Relikt); Do połączenia z modelem penetracji: trafienie w Defekt = pancerz 0";
      case gamedataNewPerkType.Espionage_Right_Perk_1_1: return "częstsze Defekty ✅, krytyki ❌";
      case gamedataNewPerkType.Intelligence_Central_Milestone_1: return "NR-cele 30%";
      case gamedataNewPerkType.Intelligence_Central_Milestone_2: return "NR-cele 50% (do sprawdzenia, co dokładnie daje)";
      case gamedataNewPerkType.Intelligence_Central_Milestone_3: return "funkcja cyberdecku (tryb dostępny w decku)";
      case gamedataNewPerkType.Intelligence_Central_Perk_1_1: return "robi to kalibracja NR (wolniejsze namierzanie)";
      case gamedataNewPerkType.Intelligence_Central_Perk_1_2: return "robi to kalibracja (koszt RAM)";
      case gamedataNewPerkType.Intelligence_Central_Perk_1_3: return "bonus liczbowy";
      case gamedataNewPerkType.Intelligence_Central_Perk_2_1: return "nagroda za zabijanie";
      case gamedataNewPerkType.Intelligence_Central_Perk_2_2: return "NR-cele 60%: technika łączenia hacków";
      case gamedataNewPerkType.Intelligence_Central_Perk_2_3: return "bonus liczbowy";
      case gamedataNewPerkType.Intelligence_Central_Perk_2_4: return "NR-cele 70% + SK";
      case gamedataNewPerkType.Intelligence_Central_Perk_3_1: return "bonus liczbowy";
      case gamedataNewPerkType.Intelligence_Central_Perk_3_2: return "funkcja decku w Overclocku";
      case gamedataNewPerkType.Intelligence_Central_Perk_3_3: return "funkcja decku w Overclocku";
      case gamedataNewPerkType.Intelligence_Inbetween_Left_2: return "nagroda za trafianie (inna ścieżka)";
      case gamedataNewPerkType.Intelligence_Inbetween_Left_3: return "nagroda za zabijanie";
      case gamedataNewPerkType.Intelligence_Inbetween_Right_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Intelligence_Left_Milestone_1: return "NR-urz 25%: „widzisz sieć”";
      case gamedataNewPerkType.Intelligence_Left_Milestone_2: return "NR-cele 50% (zgodnie z planem 1.5)";
      case gamedataNewPerkType.Intelligence_Left_Milestone_3: return "NR-cele 80%";
      case gamedataNewPerkType.Intelligence_Left_Perk_1_1: return "bonus liczbowy";
      case gamedataNewPerkType.Intelligence_Left_Perk_1_2: return "NR-breach 30%";
      case gamedataNewPerkType.Intelligence_Left_Perk_2_1: return "NR-cele 40%";
      case gamedataNewPerkType.Intelligence_Left_Perk_2_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Intelligence_Left_Perk_2_3: return "NR-cele 75%";
      case gamedataNewPerkType.Intelligence_Left_Perk_2_4: return "bonus liczbowy";
      case gamedataNewPerkType.Intelligence_Left_Perk_3_1: return "bonus liczbowy";
      case gamedataNewPerkType.Intelligence_Left_Perk_3_2: return "robi to kalibracja (czas uploadu)";
      case gamedataNewPerkType.Intelligence_Left_Perk_3_4: return "WR-cyber 75%";
      case gamedataNewPerkType.Intelligence_Master_Perk_1: return "+1 w kolejce: NR-cele 95%; +15% ❌";
      case gamedataNewPerkType.Intelligence_Master_Perk_3: return "funkcja decku w Overclocku";
      case gamedataNewPerkType.Intelligence_Master_Perk_4: return "natychmiastowe namierzanie ✅ (deck + smart-link), +25% ❌";
      case gamedataNewPerkType.Intelligence_Right_Milestone_1: return "funkcja generacji cyberdecku (gra już to tak opisuje)";
      case gamedataNewPerkType.Intelligence_Right_Milestone_2: return "kalibracja smart-linku";
      case gamedataNewPerkType.Intelligence_Right_Milestone_3: return "kalibracja smart-linku; 80%";
      case gamedataNewPerkType.Intelligence_Right_Perk_2_1: return "kalibracja smart-linku; 50%";
      case gamedataNewPerkType.Intelligence_Right_Perk_2_2: return "bonus liczbowy";
      case gamedataNewPerkType.Intelligence_Right_Perk_3_1: return "smart-link 65%";
      case gamedataNewPerkType.Intelligence_Right_Perk_3_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Reflexes_Central_Milestone_1: return "OD 15%";
      case gamedataNewPerkType.Reflexes_Central_Milestone_2: return "OD 25%";
      case gamedataNewPerkType.Reflexes_Central_Milestone_3: return "OD 60%";
      case gamedataNewPerkType.Reflexes_Central_Perk_1_1: return "OD 20%";
      case gamedataNewPerkType.Reflexes_Central_Perk_1_2: return "BP 35%";
      case gamedataNewPerkType.Reflexes_Central_Perk_1_3: return "OD 35%";
      case gamedataNewPerkType.Reflexes_Central_Perk_1_4: return "BP 50%";
      case gamedataNewPerkType.Reflexes_Central_Perk_2_1: return "OD 50%";
      case gamedataNewPerkType.Reflexes_Central_Perk_2_2: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Reflexes_Central_Perk_2_3: return "nagroda za zabijanie";
      case gamedataNewPerkType.Reflexes_Central_Perk_2_4: return "OD 70%";
      case gamedataNewPerkType.Reflexes_Central_Perk_3_2: return "OD 75%";
      case gamedataNewPerkType.Reflexes_Central_Perk_3_3: return "bonus liczbowy";
      case gamedataNewPerkType.Reflexes_Inbetween_Left_3: return "funkcja wszczepu Kerenzikov";
      case gamedataNewPerkType.Reflexes_Inbetween_Right_2: return "WR-ostrza 60% (bez +50% obrażeń)";
      case gamedataNewPerkType.Reflexes_Left_Milestone_1: return "OD 45% (−50% rozrzutu w jeździe ❌)";
      case gamedataNewPerkType.Reflexes_Left_Milestone_2: return "BP-karab / BP-pm 50% (do sprawdzenia)";
      case gamedataNewPerkType.Reflexes_Left_Milestone_3: return "Kiroshi „Kompensacja serii” 75%, to samo zjawisko";
      case gamedataNewPerkType.Reflexes_Left_Perk_2_2: return "robi to kalibracja";
      case gamedataNewPerkType.Reflexes_Left_Perk_2_3: return "robi to kalibracja";
      case gamedataNewPerkType.Reflexes_Left_Perk_2_4: return "robi to kalibracja";
      case gamedataNewPerkType.Reflexes_Left_Perk_3_1: return "BP 75%";
      case gamedataNewPerkType.Reflexes_Left_Perk_3_2: return "bonus liczbowy";
      case gamedataNewPerkType.Reflexes_Left_Perk_3_3: return "bonus liczbowy";
      case gamedataNewPerkType.Reflexes_Left_Perk_3_4: return "penetracja z kalibru, nie z perka";
      case gamedataNewPerkType.Reflexes_Master_Perk_1: return "bonus liczbowy";
      case gamedataNewPerkType.Reflexes_Master_Perk_2: return "„magia” bez fikcji";
      case gamedataNewPerkType.Reflexes_Master_Perk_3: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Reflexes_Master_Perk_5: return "WR-ostrza 90%: krwawienie jako efekt rany (model ran)";
      case gamedataNewPerkType.Reflexes_Right_Milestone_2: return "WR-ostrza 50%";
      case gamedataNewPerkType.Reflexes_Right_Milestone_3: return "WR-ostrza 75%";
      case gamedataNewPerkType.Reflexes_Right_Perk_2_1: return "WR-ostrza 70%";
      case gamedataNewPerkType.Reflexes_Right_Perk_2_2: return "WR-ostrza 40%";
      case gamedataNewPerkType.Reflexes_Right_Perk_2_3: return "z Sandevistanem: WR-ostrza 85%";
      case gamedataNewPerkType.Reflexes_Right_Perk_3_1: return "nagroda za zabijanie";
      case gamedataNewPerkType.Reflexes_Right_Perk_3_3: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Reflexes_Right_Perk_3_4: return "WR-ostrza 95%";
      case gamedataNewPerkType.Tech_Central_Milestone_2: return "pojemność cyberware w modzie jest stała";
      case gamedataNewPerkType.Tech_Central_Milestone_3: return "pojemność cyberware w modzie jest stała";
      case gamedataNewPerkType.Tech_Central_Perk_2_1: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Central_Perk_2_2: return "atrybuty wirtualne nie powinny tego dawać";
      case gamedataNewPerkType.Tech_Central_Perk_2_3: return "crafting poza zakresem; do decyzji";
      case gamedataNewPerkType.Tech_Central_Perk_2_4: return "efekt kompletu wszczepów";
      case gamedataNewPerkType.Tech_Central_Perk_3_1: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Central_Perk_3_2: return "sprzęt: u ripperdoka za pieniądze albo od razu";
      case gamedataNewPerkType.Tech_Central_Perk_3_3: return "sprzęt: wszczep dostępny u ripperdoka bez perka";
      case gamedataNewPerkType.Tech_Central_Perk_3_4: return "efekt kompletu";
      case gamedataNewPerkType.Tech_Inbetween_Left_3: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Inbetween_Right_2: return "usługa ripperdoka";
      case gamedataNewPerkType.Tech_Left_Milestone_1: return "nagroda za zabijanie";
      case gamedataNewPerkType.Tech_Left_Milestone_2: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Tech_Left_Milestone_3: return "Stała baza przeżywalności V (decyzja z przeglądu perków).";
      case gamedataNewPerkType.Tech_Left_Perk_1_1: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Left_Perk_1_2: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Left_Perk_2_1: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Left_Perk_2_2: return "nagroda za zabijanie";
      case gamedataNewPerkType.Tech_Left_Perk_2_3: return "„Kondycja” albo wprawa: leczenie w biegu";
      case gamedataNewPerkType.Tech_Left_Perk_2_4: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Left_Perk_3_01: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Left_Perk_3_2: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Left_Perk_3_3: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Left_Perk_3_4: return "bonus liczbowy";
      case gamedataNewPerkType.Tech_Master_Perk_2: return "funkcja wszczepów (siła od ich generacji, gra już tak liczy)";
      case gamedataNewPerkType.Tech_Master_Perk_3: return "przekroczenie limitu ✅ (pasuje do przekalibrowania), bonusy Furii ❌";
      case gamedataNewPerkType.Tech_Master_Perk_5: return "bonus";
      case gamedataNewPerkType.Tech_Right_Milestone_1: return "jazda poza zakresem";
      case gamedataNewPerkType.Tech_Right_Milestone_3: return "BP 60% dla broni Tech: technika, świetnie pasuje (pełne naładowanie = penetracja +1)";
      case gamedataNewPerkType.Tech_Right_Perk_3_1: return "ustawienie broni, dostępne zawsze";
      case gamedataNewPerkType.Tech_Right_Perk_3_2: return "BP 80% (Tech)";
      case gamedataNewPerkType.Tech_Right_Perk_3_3: return "w modelu: Grom = penetracja +2 zamiast +1";
      case gamedataNewPerkType.Tech_Right_Perk_3_4: return "bonus liczbowy";
    }
    return "";
  }
}
