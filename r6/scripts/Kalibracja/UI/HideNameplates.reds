// KALIBRACJA — bez plakietek nad wrogami (plan 2.5 „interfejs bez liczb”, ankieta 2026-11-26).
// Chowamy nazwę, pasek HP, ikonę rangi i podgląd obrażeń hacka. Zostają:
//  - znacznik wykrycia (m_stealthMappinSlot siedzi w tej samej plakietce — dlatego nie chowamy korzenia),
//  - znaczniki questów (działają jak przy wyłączonych nazwach NPC w opcjach gry),
//  - pasek HP bossa u góry ekranu (BossHealthBarGameController — do fazy 6).

module Kalibracja.UI
import Kalibracja.Core.*

@addMethod(NameplateVisualsLogicController)
private func KalHidePlate() -> Void {
  if !KalConfig.HideNameplates() {
    return;
  }
  inkWidgetRef.SetVisible(this.m_nameTextMain, false);
  inkWidgetRef.SetVisible(this.m_nameFrame, false);
  inkWidgetRef.SetVisible(this.m_healthbarWidget, false);
  inkWidgetRef.SetVisible(this.m_rarityHolder, false);
  inkWidgetRef.SetVisible(this.m_damagePreviewWrapper, false);
}

@wrapMethod(NameplateVisualsLogicController)
protected cb func OnInitialize() -> Bool {
  let r: Bool = wrappedMethod();
  this.KalHidePlate();
  return r;
}

@wrapMethod(NameplateVisualsLogicController)
public final func SetVisualData(puppet: ref<GameObject>, const incomingData: script_ref<NPCNextToTheCrosshair>, opt isNewNpc: Bool) -> Void {
  wrappedMethod(puppet, incomingData, isNewNpc);
  this.KalHidePlate();
}

// Vanilla nadal liczy widoczność (ReevaluateBossHealthBar dla bossów), my tylko gasimy pasek nad głową.
@wrapMethod(NameplateVisualsLogicController)
private final func UpdateHealthbarVisibility() -> Void {
  wrappedMethod();
  this.KalHidePlate();
}

@wrapMethod(NameplateVisualsLogicController)
public final func PreviewDamage(value: Int32) -> Void {
  wrappedMethod(value);
  this.KalHidePlate();
}

// Druga nazwa (display name z rekordu postaci) w kontrolerze plakietki.
@wrapMethod(NpcNameplateGameController)
protected cb func OnScreenProjectionUpdate(projections: ref<gameuiScreenProjectionsData>) -> Bool {
  let r: Bool = wrappedMethod(projections);
  if KalConfig.HideNameplates() {
    inkWidgetRef.SetVisible(this.m_displayName, false);
  }
  return r;
}
