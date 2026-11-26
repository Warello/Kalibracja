// KALIBRACJA — konfiguracja (MVP, faza 1)
// Wartości startowe zgodne z PLAN_MODA.md, rozdziały 1.2–1.3 i 2.1–2.2.

module Kalibracja.Core

public abstract class KalConfig {
  // --- przełączniki modułów ---
  public static func DamageModelEnabled() -> Bool = true
  public static func CalibrationEnabled() -> Bool = true
  public static func LevelingDisabled() -> Bool = true     // faza 3: brak XP (level + biegłości), Street Cred działa
  public static func CalibrationScreen() -> Bool = true    // zakładka "Postać": panel kalibracji zamiast drzewek perków
  public static func WeaponTooltipBars() -> Bool = true    // opis broni palnej: paski bez liczb + znacznik V
  public static func HideDamageNumbers() -> Bool = true    // bez liczb obrażeń przy trafieniu (UI\HideDamageNumbers.reds)
  public static func HideNameplates() -> Bool = true       // bez plakietek nad wrogami: nazwa, pasek HP, ranga (UI\HideNameplates.reds)
  public static func ScannerWoundStatus() -> Bool = true   // skaner: słowny stan ran celu zamiast HP
  public static func HidePlayerHpNumbers() -> Bool = true  // pasek HP V bez liczb i bez poziomu (UI/HidePlayerHpNumbers.reds)
  public static func HeadshotPing() -> Bool = true        // dźwięk „ping” przy śmiertelnym trafieniu w głowę
  public static func HeadshotPingLayers() -> Int32 = 2     // ile razy nałożyć dźwięk (głośność)
  public static func PerkRulesEnabled() -> Bool = true    // faza 3 cz. 2: perki wg PERKI.md (Progression\PerkRules.reds)
  public static func Debug() -> Bool = true            // log do bin\x64\plugins\cyber_engine_tweaks\gamelog.log
  public static func Notifications() -> Bool = true    // komunikat na ekranie przy zmianie poziomu kalibracji
  public static func DebugMaxCalibration() -> Float = 2.0  // górna granica suwaka w oknie CET

  // --- model obrażeń ---
  public static func NonLethalDamageMult() -> Float = 0.3   // obrażenia przy ranie (NPC ma przeżyć i pokazać reakcję)
  public static func BlockedDamageMult() -> Float = 0.5     // pocisk nie przebił pancerza
  public static func LegKnockdownCooldown() -> Float = 2.0  // s, ponowny upadek po trafieniu w nogę
  public static func DefeatDelay() -> Float = 1.2           // s, "powalony" dopiero gdy już leży (bez T-pose)
  public static func CrippleDelay() -> Float = 3.0          // s, kulenie dopiero po wstaniu
  public static func DisarmDelay() -> Float = 0.3           // s, wyrzucenie broni po trafieniu
  public static func ShotgunCloseRange() -> Float = 10.0    // m, strzelba z bliska = P3
  public static func ConcussionCooldown() -> Float = 5.0    // s, ogłuszenie strzałem w głowę bez przebicia
  // --- kończyny (Damage\LimbRules.reds, prośba gracza 2026-11-26) ---
  public static func LimbsNeverKill() -> Bool = true        // strzał w rękę/nogę nigdy nie zabija (też nie dobija powalonego)
  public static func LimbMinHealthPct() -> Float = 2.0      // % maks. HP, które zawsze zostaje po trafieniu w kończynę
  public static func LimbDismemberEnabled() -> Bool = true  // urywanie kończyny po serii trafień
  public static func LimbHitsToDismember() -> Int32 = 5     // tyle przebić (pełnych lub częściowych) w tę samą kończynę

  public static func BlockedHitsPerArmorLoss() -> Int32 = 3 // co tyle nieprzebitych trafień pancerz w strefie -1

  // --- faza 6: bossowie i maszyny — wspólna reguła (Damage\HitInterceptor.reds, ankieta 2026-11-26) ---
  // HP zostaje (fabularne progi działają), strefa i penetracja tylko skalują obrażenia vanilla. Bez ran i natychmiastowej śmierci.
  public static func ToughModelEnabled() -> Bool = true
  public static func ToughHeadMult() -> Float = 1.5         // głowa / sensor
  public static func CyberpsychoHeadMult() -> Float = 5.0   // cyberpsycho to człowiek: głowa ×5 zamiast ×1,5 (decyzja gracza 2026-11-26; pistolet ok. 24, snajperka ok. 6 trafień w głowę)
  public static func ToughHeartMult() -> Float = 1.2        // lewa klatka
  public static func ToughTorsoMult() -> Float = 1.0
  public static func ToughLimbMult() -> Float = 0.6         // ręce, nogi, siłowniki
  public static func ToughReducedMult() -> Float = 0.6      // P = A
  public static func ToughBlockedMult() -> Float = 0.25     // P < A (płyty dalej się odstrzeliwuje)
  public static func ToughMechMinArmor() -> Int32 = 3       // mech: każda strefa co najmniej A3 (snajperka częściowo, antymateriałowa w pełni)
  public static func ToughBossMinArmor() -> Int32 = 1      // boss: tułów i kończyny co najmniej A1 (głowa wg trafionego kształtu)
  public static func ToughBlockedHitsPerArmorLoss() -> Int32 = 6  // płyta pęka co tyle nieprzebitych trafień w ten sam kształt (ludzie: 3; 2026-11-26: 3 = mech rozbierany w 1 s, 10 = Smasher „bardzo twardy”)
  public static func ToughReducedHitsPerArmorLoss() -> Int32 = 12 // częściowe przebicia też zużywają płytę, wolniej (prośba gracza 2026-11-26)
  // Budżet trafień (2026-11-26, w modzie nie ma poziomów): obrażenia vanilla zależą od ukrytego poziomu, więc u bossów i maszyn
  // je pomijamy. Jedno trafienie zabiera maks. HP × waga broni × strefa × przebicie / budżet (budżet = pełne trafienia z karabinu w tułów).
  public static func ToughHitBudgetEnabled() -> Bool = true
  public static func BudgetBoss() -> Float = 120.0
  public static func BudgetMech() -> Float = 60.0
  public static func BudgetAndroid() -> Float = 12.0         // też inne maszyny, które nie są mechem ani dronem
  public static func BudgetDrone() -> Float = 6.0
  public static func WeightSmg() -> Float = 0.5              // na pocisk
  public static func WeightHeavy() -> Float = 0.8            // LMG / HMG
  public static func WeightPistol() -> Float = 1.0           // pistolety i rewolwery
  public static func WeightRifle() -> Float = 1.0            // karabiny szturmowe
  public static func WeightPrecision() -> Float = 2.0        // karabiny precyzyjne
  public static func WeightSniper() -> Float = 4.0           // snajperki
  public static func WeightShotgun() -> Float = 3.0          // na strzał, dzielone na śruty
  // Leczenie bossów i maszyn (prośba gracza 2026-11-26, walka z Odą: 3 leczenia po 15–17% + regeneracja odrobiły połowę obrażeń).
  // Każdy przyrost HP celu z budżetem traci tę część (Damage\ToughHealing.reds).
  public static func ToughHealCut() -> Float = 0.5
  // Efekty (krwawienie, ogień, prąd, trucizna) na bossach i maszynach: jeden tik = tyle pełnych trafień z karabinu w tułów
  // (decyzja gracza 2026-11-26). 0,1 = boss traci 0,08% HP na tik. Log „EFEKT” co 10 tików pokazuje, ile dałaby gra.
  public static func ToughDotWeight() -> Float = 0.1

  // --- budżet trafień V (decyzja gracza 2026-11-26: opcja 2; Damage\PlayerArmor.reds) ---
  // Pociski wrogów: maks. HP V × waga broni × strefa × przebicie / budżet. Strefa losowana (gra nie podaje miejsca trafienia w V).
  // Pancerz V = klasa A z sumy punktów pancerza (wszczepy). Wręcz, wybuchy, hacki i efekty (ogień, krwawienie) zostają vanilla.
  public static func PlayerHitBudgetEnabled() -> Bool = true
  public static func BudgetPlayer() -> Float = 10.0          // pełnych trafień z karabinu w tułów
  public static func PlayerHeadChance() -> Float = 0.15
  public static func PlayerLimbChance() -> Float = 0.35      // reszta (50%) to tułów
  public static func PlayerHeadMult() -> Float = 1.5
  public static func PlayerLimbMult() -> Float = 0.6
  public static func PlayerArmorA1() -> Float = 150.0        // punkty pancerza (zrzut 2026-11-26: V ma 181,6, baza bez wszczepów ~48)
  public static func PlayerArmorA2() -> Float = 350.0
  public static func PlayerArmorA3() -> Float = 600.0

  // --- kalibracja: przyrost Δc = b · (1 − c) · m ---
  public static func StartCalibration() -> Float = 0.15
  public static func GainHit() -> Float = 0.0001
  public static func GainLethalZoneHit() -> Float = 0.0002
  public static func GainNeutralization() -> Float = 0.0008
  public static func MaxHitEventsPerTarget() -> Int32 = 5
  public static func ContextMultCap() -> Float = 2.0
  public static func GeneralWeight() -> Float = 0.4          // c_eff = 0.4·ogólna + 0.6·klasa
  public static func ReapplyThreshold() -> Float = 0.005     // odśwież mnożniki broni po takiej zmianie c_eff

  // --- efekty kalibracji: mnożnik = lerp(przy c=0, przy c=1, c_eff) ---
  public static func SpreadAt0() -> Float = 1.15
  public static func SpreadAt1() -> Float = 0.50
  public static func RecoilAt0() -> Float = 1.10
  public static func RecoilAt1() -> Float = 0.55
  public static func SwayAt0() -> Float = 1.20
  public static func SwayAt1() -> Float = 0.40
  public static func AdsAt0() -> Float = 1.10
  public static func AdsAt1() -> Float = 0.70
  public static func ReloadAt0() -> Float = 1.05
  public static func ReloadAt1() -> Float = 0.80
  public static func EquipAt0() -> Float = 1.05
  public static func EquipAt1() -> Float = 0.80

  // --- netrunning (faza 4, plan 1.5): c_eff = 0.4·sprzężenie z cyberdeckiem + 0.6·podścieżka ---
  public static func GainNetHack() -> Float = 0.0010        // hack ukończony na wrogu
  public static func NetUndetectedMult() -> Float = 1.5     // V nie był przy tym namierzany
  public static func GainNetDevice() -> Float = 0.0006      // hack na urządzeniu
  public static func NetTakeoverMult() -> Float = 1.5       // przejęcie kontroli (kamera, wieżyczka)
  public static func GainNetBreach() -> Float = 0.0040      // ukończony breach
  public static func MaxNetEventsPerTarget() -> Int32 = 5
  public static func MaxNetEventsPerDevice() -> Int32 = 2
  public static func NetUploadAt0() -> Float = 1.10         // czas uploadu na NPC
  public static func NetUploadAt1() -> Float = 0.50
  public static func NetDeviceUploadAt1() -> Float = 0.40   // czas hacka na urządzeniu
  public static func NetCostAt0() -> Float = 1.10           // koszt RAM hacka na NPC
  public static func NetCostAt1() -> Float = 0.70
  public static func NetBreachTimeAt0() -> Float = 0.90     // czas breachu
  public static func NetBreachTimeAt1() -> Float = 1.50
  public static func NetBreachBuffer1() -> Float = 0.40     // bufor +1 od tego progu
  public static func NetBreachBuffer2() -> Float = 0.80     // bufor +2 od tego progu
}

// --- faza 5: walka wręcz, skradanie, odruchy (jedna wartość na ścieżkę, decyzja gracza 2026-11-26) ---
public abstract class KalBodyCfg {
  public static func GainMeleeHit() -> Float = 0.0003       // trafienie wręcz we wroga (maks. 5 z celu)
  public static func GainBlock() -> Float = 0.0003          // zablokowany atak wręcz
  public static func GainDeflect() -> Float = 0.0006        // deflect
  public static func MaxMeleeHitsPerTarget() -> Int32 = 5
  public static func GainTakedown() -> Float = 0.0015       // obezwładnienie poza walką
  public static func DisposeMult() -> Float = 1.5           // z ukryciem ciała
  public static func GainHidden() -> Float = 0.0001         // co 3 s w ukryciu blisko wroga
  public static func HiddenRadius() -> Float = 10.0
  public static func GainMissed() -> Float = 0.0002         // pocisk wroga chybił V (najwyżej 1/s)
  public static func GainSurvivedHit() -> Float = 0.0003    // przeżyte trafienie (najwyżej 1 na 2 s)
  public static func StaminaAt0() -> Float = 1.05           // koszt staminy wręcz
  public static func StaminaAt1() -> Float = 0.65
  public static func AttackSpeedAt0() -> Float = 0.95       // szybkość ataku broni białej
  public static func AttackSpeedAt1() -> Float = 1.20
  public static func VisibilityAt0() -> Float = 1.05        // widoczność V (wykrywanie)
  public static func VisibilityAt1() -> Float = 0.60
  public static func EnemyAccAt0() -> Float = 1.00          // celność wrogów przeciw V w ruchu
  public static func EnemyAccAt1() -> Float = 0.75
  public static func MovingSpeed() -> Float = 2.5           // m/s — od tej prędkości V „w ruchu”
}

public enum KalBodyTrack {
  None = 0,
  Melee = 1,
  Stealth = 2,
  Reflex = 3
}

public enum KalNetTrack {
  None = 0,
  Targets = 1,
  Devices = 2,
  Breach = 3
}

// Dźwięk „ping” przy śmiertelnym trafieniu w głowę — kandydaci z dźwięków samej gry (do odsłuchu w oknie CET)
public abstract class KalPing {
  public static func Count() -> Int32 = 8

  public static func Name(i: Int32) -> CName {
    switch i {
      case 0: return n"w_feedback_hit_armor_weakpoint";   // domyślny
      case 1: return n"w_feedback_kill_npc_head";         // ten gra już vanilla przy zabójstwie w głowę
      case 2: return n"w_feedback_hit_cyber_head_kill";
      case 3: return n"w_feedback_hit_npc_crit";
      case 4: return n"ui_hacking_access_granted";
      case 5: return n"ui_focus_mode_scanning_qh_done";
      case 6: return n"UI_smart_frame_confirm";
      default: return n"ui_menu_perk_unlock_level";
    }
  }
}

public abstract class KalLog {
  public static func Info(msg: String) -> Void {
    if KalConfig.Debug() {
      ModLog(n"Kalibracja", msg);
    }
  }
}

public abstract class KalMath {
  public static func Lerp(a: Float, b: Float, t: Float) -> Float {
    return a + (b - a) * ClampF(t, 0.0, 1.0);
  }

  // Mnożnik efektu kalibracji: 0..1 liniowo (at0 -> at1); powyżej 1 ("przekalibrowanie", na razie tylko debug)
  // kontynuacja geometryczna: at1 · (at1/at0)^(c−1) — zawsze dodatnia, płynna w c = 1.
  public static func EffectCurve(at0: Float, at1: Float, c: Float) -> Float {
    if c <= 1.0 {
      return KalMath.Lerp(at0, at1, c);
    }
    return at1 * PowF(at1 / at0, c - 1.0);
  }
}
