import { abilityAccessCtrl, bundleManager, common, Permissions, PermissionRequestResult } from '@kit.AbilityKit';

/**
 * 权限结果的三态：已授权、本次拒绝、永久拒绝（不再询问）、异常。
 */
export enum PermissionState {
  GRANTED = 'granted',
  DENIED = 'denied',
  PERMANENTLY_DENIED = 'permanently_denied',
  ERROR = 'error'
}

export interface PermissionResult {
  state: PermissionState;
  granted: boolean;
}

/**
 * 鸿蒙运行时权限封装。
 * 只处理 user_grant 类型权限；system_grant 权限声明即生效，这里直接跳过。
 */
export class PermissionUtil {
  private static readonly SYSTEM_GRANT: Array<Permissions> = [
    'ohos.permission.INTERNET' as Permissions,
    'ohos.permission.GET_NETWORK_INFO' as Permissions,
    'ohos.permission.SET_NETWORK_INFO' as Permissions
  ];

  private static getTokenId(): number {
    const info: bundleManager.BundleInfo = bundleManager.getBundleInfoForSelfSync(
      bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION
    );
    return info.appInfo.accessTokenId;
  }

  private static isSystemGrant(permission: Permissions): boolean {
    for (let i = 0; i < PermissionUtil.SYSTEM_GRANT.length; i++) {
      if (PermissionUtil.SYSTEM_GRANT[i] === permission) {
        return true;
      }
    }
    return false;
  }

  /**
   * 检查单个权限是否已授权。checkAccessToken 在 API 12+ 为异步方法。
   */
  static async check(permission: Permissions): Promise<boolean> {
    if (PermissionUtil.isSystemGrant(permission)) {
      return true;
    }
    const atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    const status: abilityAccessCtrl.GrantStatus = await atManager.checkAccessToken(
      PermissionUtil.getTokenId(),
      permission
    );
    return status === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED;
  }

  /**
   * 检查所有权限是否都已授权。
   */
  static async checkAll(permissions: Array<Permissions>): Promise<boolean> {
    for (let i = 0; i < permissions.length; i++) {
      const granted: boolean = await PermissionUtil.check(permissions[i]);
      if (!granted) {
        return false;
      }
    }
    return true;
  }

  /**
   * 一站式：检查 -> 申请 -> 处理拒绝 -> 永久拒绝时引导到设置页。
   * 请在用户点击触发的事件里调用，不要放在 aboutToAppear 里冷启动就弹窗。
   */
  static async ensure(
    context: common.UIAbilityContext,
    permissions: Array<Permissions>
  ): Promise<PermissionResult> {
    const allGranted: boolean = await PermissionUtil.checkAll(permissions);
    if (allGranted) {
      return { state: PermissionState.GRANTED, granted: true };
    }

    const needed: Array<Permissions> = [];
    for (let i = 0; i < permissions.length; i++) {
      const p: Permissions = permissions[i];
      const isSys: boolean = PermissionUtil.isSystemGrant(p);
      const granted: boolean = await PermissionUtil.check(p);
      if (!isSys && !granted) {
        needed.push(p);
      }
    }
    if (needed.length === 0) {
      return { state: PermissionState.GRANTED, granted: true };
    }

    const atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    let result: PermissionRequestResult;
    try {
      result = await atManager.requestPermissionsFromUser(context, needed);
    } catch {
      return { state: PermissionState.ERROR, granted: false };
    }

    let allPass = true;
    let needSetting = false;
    const authResults: Array<number> = result.authResults;
    const shownResults: Array<boolean> | undefined = result.dialogShownResults;
    for (let i = 0; i < authResults.length; i++) {
      if (authResults[i] === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
        continue;
      }
      allPass = false;
      let shown = true;
      if (shownResults !== undefined && shownResults.length > i) {
        shown = shownResults[i];
      }
      if (!shown) {
        needSetting = true;
      }
    }

    if (allPass) {
      return { state: PermissionState.GRANTED, granted: true };
    }

    if (needSetting) {
      try {
        const statuses: Array<abilityAccessCtrl.GrantStatus> =
          await atManager.requestPermissionOnSetting(context, needed);
        let grantedAfter = true;
        for (let i = 0; i < statuses.length; i++) {
          if (statuses[i] !== abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
            grantedAfter = false;
          }
        }
        if (grantedAfter) {
          return { state: PermissionState.GRANTED, granted: true };
        }
      } catch {
        return { state: PermissionState.PERMANENTLY_DENIED, granted: false };
      }
      return { state: PermissionState.PERMANENTLY_DENIED, granted: false };
    }

    return { state: PermissionState.DENIED, granted: false };
  }
}
