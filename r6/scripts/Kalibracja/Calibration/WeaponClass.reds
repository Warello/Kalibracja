// KALIBRACJA — klasy broni palnej (kalibracja) i klasy penetracji P

module Kalibracja.Calibration
import Kalibracja.Core.*

public enum KalWeaponClass {
  None = 0,
  Pistol = 1,      // pistolety, rewolwery
  Smg = 2,         // pistolety maszynowe
  Rifle = 3,       // karabiny szturmowe
  Precision = 4,   // karabiny precyzyjne i snajperskie
  Shotgun = 5,     // strzelby
  Heavy = 6        // LMG / HMG
}

public abstract class KalWeapons {

  public static func ClassOfType(t: gamedataItemType) -> KalWeaponClass {
    switch t {
      case gamedataItemType.Wea_Handgun:
      case gamedataItemType.Wea_Revolver:
        return KalWeaponClass.Pistol;
      case gamedataItemType.Wea_SubmachineGun:
        return KalWeaponClass.Smg;
      case gamedataItemType.Wea_AssaultRifle:
      case gamedataItemType.Wea_Rifle:
        return KalWeaponClass.Rifle;
      case gamedataItemType.Wea_PrecisionRifle:
      case gamedataItemType.Wea_SniperRifle:
        return KalWeaponClass.Precision;
      case gamedataItemType.Wea_Shotgun:
      case gamedataItemType.Wea_ShotgunDual:
        return KalWeaponClass.Shotgun;
      case gamedataItemType.Wea_LightMachineGun:
      case gamedataItemType.Wea_HeavyMachineGun:
        return KalWeaponClass.Heavy;
    }
    return KalWeaponClass.None;
  }

  public static func ClassOf(weapon: ref<WeaponObject>) -> KalWeaponClass {
    if !IsDefined(weapon) {
      return KalWeaponClass.None;
    }
    return KalWeapons.ClassOfType(RPGManager.GetItemType(weapon.GetItemID()));
  }

  public static func ClassName(c: KalWeaponClass) -> String {
    switch c {
      case KalWeaponClass.Pistol: return "broń krótka";
      case KalWeaponClass.Smg: return "pistolety maszynowe";
      case KalWeaponClass.Rifle: return "karabiny";
      case KalWeaponClass.Precision: return "broń precyzyjna";
      case KalWeaponClass.Shotgun: return "strzelby";
      case KalWeaponClass.Heavy: return "broń ciężka";
      default: return "-";
    }
  }

  // Klasa penetracji P (1–4). 0 = nie dotyczy (broń niepalna).
  public static func Penetration(weapon: ref<WeaponObject>, attackData: ref<AttackData>, distance: Float) -> Int32 {
    let p: Int32;
    let t: gamedataItemType;
    let record: ref<WeaponItem_Record>;
    if !IsDefined(weapon) {
      return 0;
    }
    t = RPGManager.GetItemType(weapon.GetItemID());
    switch t {
      case gamedataItemType.Wea_Handgun:
      case gamedataItemType.Wea_SubmachineGun:
        p = 1;
        break;
      case gamedataItemType.Wea_Revolver:
      case gamedataItemType.Wea_AssaultRifle:
      case gamedataItemType.Wea_Rifle:
      case gamedataItemType.Wea_PrecisionRifle:
        p = 2;
        break;
      case gamedataItemType.Wea_SniperRifle:
      case gamedataItemType.Wea_LightMachineGun:
      case gamedataItemType.Wea_HeavyMachineGun:
        p = 3;
        break;
      case gamedataItemType.Wea_Shotgun:
      case gamedataItemType.Wea_ShotgunDual:
        p = distance >= 0.0 && distance <= KalConfig.ShotgunCloseRange() ? 3 : 1;
        break;
      default:
        return 0;
    }
    // Broń Tech w pełni naładowana: +1
    record = TweakDBInterface.GetWeaponItemRecord(ItemID.GetTDBID(weapon.GetItemID()));
    if IsDefined(record) && IsDefined(record.Evolution())
        && Equals(record.Evolution().Type(), gamedataWeaponEvolution.Tech)
        && IsDefined(attackData) && attackData.HasFlag(hitFlag.WeaponFullyCharged) {
      p += 1;
    }
    return Min(p, 4);
  }
}
