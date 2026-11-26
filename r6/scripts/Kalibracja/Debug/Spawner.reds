// KALIBRACJA — przywoływanie bossów i maszyn do testów fazy 6 (okno CET „Kalibracja — debug”).
// Lista z TweakDB (TweakXL: TweakDBInterface.GetRecords), spawn przez Codeware DynamicEntitySystem.
// Przywołani dostają tag KalibracjaTest i wrogie nastawienie do V. Nie zapisują się w save.

module Kalibracja.Debug
import Kalibracja.Core.*
import Kalibracja.Calibration.*
import Kalibracja.Damage.*

public class KalSpawnSystem extends ScriptableSystem {
  private let m_ids: array<TweakDBID>;
  private let m_names: array<String>;
  private let m_listening: Bool;
  private let m_weaponIds: array<TweakDBID>;
  private let m_weaponNames: array<String>;

  public static func Get(game: GameInstance) -> ref<KalSpawnSystem> {
    return GameInstance.GetScriptableSystemsContainer(game).Get(n"Kalibracja.Debug.KalSpawnSystem") as KalSpawnSystem;
  }

  // 0 bossowie (rzadkość Boss, też cyberpsycho), 1 mechy, 2 drony, 3 androidy
  private func Matches(rec: ref<Character_Record>, cat: Int32) -> Bool {
    let t: gamedataNPCType;
    if !IsDefined(rec.CharacterType()) || !IsDefined(rec.Rarity()) {
      return false;
    }
    t = rec.CharacterType().Type();
    switch cat {
      case 0: return Equals(rec.Rarity().Type(), gamedataNPCRarity.Boss);
      case 1: return Equals(t, gamedataNPCType.Mech);
      case 2: return Equals(t, gamedataNPCType.Drone);
      default: return Equals(t, gamedataNPCType.Android);
    }
  }

  public func DebugBuildList(cat: Int32) -> Int32 {
    let recs: array<ref<TweakDBRecord>> = TweakDBInterface.GetRecords(n"Character");
    let rec: ref<Character_Record>;
    let id: String;
    let name: String;
    ArrayClear(this.m_ids);
    ArrayClear(this.m_names);
    for r in recs {
      rec = r as Character_Record;
      if IsDefined(rec) && this.Matches(rec, cat) {
        id = TDBID.ToStringDEBUG(rec.GetID());
        name = GetLocalizedTextByKey(rec.DisplayName());
        ArrayPush(this.m_ids, rec.GetID());
        ArrayPush(this.m_names, (StrLen(name) > 0 ? name + "  -  " : "") + id);
      }
    }
    KalLog.Info("SPAWN lista kat=" + ToString(cat) + " rekordow=" + ToString(ArraySize(this.m_ids)));
    return ArraySize(this.m_ids);
  }

  public func DebugCount() -> Int32 = ArraySize(this.m_ids)

  public func DebugName(i: Int32) -> String {
    if i < 0 || i >= ArraySize(this.m_names) {
      return "";
    }
    return this.m_names[i];
  }

  public func DebugSpawn(i: Int32, dist: Float) -> Bool {
    let game: GameInstance = this.GetGameInstance();
    let player: ref<PlayerPuppet> = GetPlayer(game);
    let des: ref<DynamicEntitySystem> = GameInstance.GetDynamicEntitySystem();
    let spec: ref<DynamicEntitySpec>;
    let pos: Vector4;
    let fwd: Vector4;
    if i < 0 || i >= ArraySize(this.m_ids) || !IsDefined(player) || !IsDefined(des) {
      return false;
    }
    if !this.m_listening {
      des.RegisterListener(n"KalibracjaTest", this, n"OnSpawnEvent");
      this.m_listening = true;
    }
    fwd = player.GetWorldForward();
    fwd.Z = 0.0;
    fwd = Vector4.Normalize(fwd);
    pos = player.GetWorldPosition() + fwd * dist;
    spec = new DynamicEntitySpec();
    spec.recordID = this.m_ids[i];
    spec.position = pos;
    spec.orientation = EulerAngles.ToQuat(Vector4.ToRotation(-fwd));
    spec.alwaysSpawned = true;
    spec.persistState = false;
    spec.persistSpawn = false;
    ArrayPush(spec.tags, n"KalibracjaTest");
    des.CreateEntity(spec);
    KalLog.Info("SPAWN " + this.m_names[i]);
    return true;
  }

  public func DebugClear() -> Void {
    let des: ref<DynamicEntitySystem> = GameInstance.GetDynamicEntitySystem();
    if IsDefined(des) {
      des.DeleteTagged(n"KalibracjaTest");
    }
  }

  // ---------- broń do testów (okno CET) ----------
  // cat: 0 cała palna, 1..6 = KalWeaponClass (pistolety, PM, karabiny, precyzyjne, strzelby, ciężka)
  public func DebugBuildWeaponList(cat: Int32) -> Int32 {
    let recs: array<ref<TweakDBRecord>> = TweakDBInterface.GetRecords(n"WeaponItem");
    let rec: ref<WeaponItem_Record>;
    let cls: KalWeaponClass;
    let id: String;
    let name: String;
    ArrayClear(this.m_weaponIds);
    ArrayClear(this.m_weaponNames);
    for r in recs {
      rec = r as WeaponItem_Record;
      if IsDefined(rec) && IsDefined(rec.ItemType()) {
        cls = KalWeapons.ClassOfType(rec.ItemType().Type());
        if NotEquals(cls, KalWeaponClass.None) && (cat == 0 || EnumInt(cls) == cat) {
          id = TDBID.ToStringDEBUG(rec.GetID());
          name = GetLocalizedTextByKey(rec.DisplayName());
          // pomijamy rekordy bazowe i broń tylko dla NPC
          if StrBeginsWith(id, "Items.") && StrLen(name) > 0 {
            ArrayPush(this.m_weaponIds, rec.GetID());
            ArrayPush(this.m_weaponNames, name + (rec.TagsContains(n"IconicWeapon") ? " [ikoniczna]" : "") + "  -  " + id);
          }
        }
      }
    }
    KalLog.Info("BRON lista kat=" + ToString(cat) + " rekordow=" + ToString(ArraySize(this.m_weaponIds)));
    return ArraySize(this.m_weaponIds);
  }

  public func DebugWeaponName(i: Int32) -> String {
    if i < 0 || i >= ArraySize(this.m_weaponNames) {
      return "";
    }
    return this.m_weaponNames[i];
  }

  public func DebugGiveWeapon(i: Int32) -> Bool {
    let player: ref<PlayerPuppet> = GetPlayer(this.GetGameInstance());
    let ok: Bool;
    if i < 0 || i >= ArraySize(this.m_weaponIds) || !IsDefined(player) {
      return false;
    }
    ok = GameInstance.GetTransactionSystem(this.GetGameInstance()).GiveItem(player, ItemID.FromTDBID(this.m_weaponIds[i]), 1);
    KalLog.Info("BRON wydano " + this.m_weaponNames[i] + " ok=" + ToString(ok));
    this.DebugGiveAmmo();
    return ok;
  }

  // Zrzut pancerza V i założonych wszczepów do logu (przygotowanie modelu pancerza V)
  public func DebugDumpPlayerArmor() -> Int32 {
    let player: ref<PlayerPuppet> = GetPlayer(this.GetGameInstance());
    if !IsDefined(player) {
      return -1;
    }
    return KalPlayerArmor.Dump(player);
  }

  public func DebugGiveAmmo() -> Void {
    let player: ref<PlayerPuppet> = GetPlayer(this.GetGameInstance());
    let ts: ref<TransactionSystem> = GameInstance.GetTransactionSystem(this.GetGameInstance());
    if !IsDefined(player) {
      return;
    }
    ts.GiveItem(player, ItemID.FromTDBID(t"Ammo.HandgunAmmo"), 500);
    ts.GiveItem(player, ItemID.FromTDBID(t"Ammo.RifleAmmo"), 500);
    ts.GiveItem(player, ItemID.FromTDBID(t"Ammo.ShotgunAmmo"), 200);
    ts.GiveItem(player, ItemID.FromTDBID(t"Ammo.SniperRifleAmmo"), 200);
  }

  private cb func OnSpawnEvent(evt: ref<DynamicEntityEvent>) -> Void {
    let cb: ref<KalSpawnAggro>;
    if NotEquals(evt.GetEventType(), DynamicEntityEventType.Spawned) {
      return;
    }
    // AI startuje chwilę po spawnie — wcześniej rozkaz walki bywa ignorowany (pętla idle)
    cb = new KalSpawnAggro();
    cb.id = evt.GetEntityID();
    cb.game = this.GetGameInstance();
    GameInstance.GetDelaySystem(this.GetGameInstance()).DelayCallback(cb, 1.0, true);
  }
}

// Wrogość + wejście w walkę jak przy vanilla DynamicSpawnSystem (AIInjectCombatThreatCommand na gracza)
public class KalSpawnAggro extends DelayCallback {
  public let id: EntityID;
  public let game: GameInstance;

  public func Call() -> Void {
    let npc: ref<ScriptedPuppet> = GameInstance.GetDynamicEntitySystem().GetEntity(this.id) as ScriptedPuppet;
    let player: ref<PlayerPuppet> = GetPlayer(this.game);
    let agent: ref<AttitudeAgent>;
    let cmd: ref<AIInjectCombatThreatCommand>;
    let noNames: array<CName>;
    let tt: ref<TargetTrackerComponent>;
    if !IsDefined(npc) || !IsDefined(player) {
      return;
    }
    agent = npc.GetAttitudeAgent();
    if IsDefined(agent) {
      agent.SetAttitudeGroup(n"hostile");
      agent.SetAttitudeTowards(player.GetAttitudeAgent(), EAIAttitude.AIA_Hostile);
    }
    tt = npc.GetTargetTrackerComponent();
    if IsDefined(tt) {
      tt.AddThreat(player, true, player.GetWorldPosition(), 1.0, -1.0, true);
    }
    cmd = new AIInjectCombatThreatCommand();
    cmd.targetPuppetRef = CreateEntityReference("#player", noNames);
    cmd.duration = 600.0;
    cmd.isPersistent = true;
    AIComponent.SendCommand(npc, cmd);
    KalLog.Info("SPAWN gotowy " + TDBID.ToStringDEBUG(npc.GetRecordID()) + " wrogi, rozkaz walki wyslany");
  }
}
