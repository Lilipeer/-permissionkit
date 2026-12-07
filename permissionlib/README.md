# permissionkit

鸿蒙（HarmonyOS / OpenHarmony）运行时权限封装。把"检查 → 申请 → 拒绝 → 永久拒绝二次引导"这一整条链路收进一个方法，业务代码不再散落 `requestPermissionsFromUser` 和 `checkAccessToken`。

## 解决什么问题

鸿蒙权限申请里几个高频坑，这个库都替你处理了：

- `checkAccessToken` 需要 `accessTokenId`，取法有讲究——用 `getBundleInfoForSelfSync` + `GET_BUNDLE_INFO_WITH_APPLICATION`，不要用 `signatureInfo`。
- `system_grant` 权限（如 `INTERNET`）声明即生效，不能塞进 `requestPermissionsFromUser`，否则结果数组错位。
- 用户点"拒绝"之后，如果 `authResults` 为 `-1` 且 `dialogShownResults` 为 `false`，说明系统不会再弹窗，必须切 `requestPermissionOnSetting` 引导到设置页，否则用户永久卡死。
- 三态判断、权限说明、`usedScene` 声明遗漏导致上架被拒。

## 安装

本包尚未上架 ohpm 中心仓，暂不支持 `ohpm install @lili-peer/permissionkit`。当前请克隆仓库，把 `permissionlib/` 作为本地模块引入：

```json5
// 使用方的 oh-package.json5
"dependencies": {
  "@lili-peer/permissionkit": "file:../permissionlib"
}
```

`file:` 路径相对于该 `oh-package.json5` 所在目录，按实际结构调整，然后执行 `ohpm install`。

## 使用

```ts
import { PermissionUtil, PermissionState, PermissionResult } from '@lili-peer/permissionkit';
import { Permissions, common } from '@kit.AbilityKit';

async startRun(): Promise<void> {
  const permissions: Array<Permissions> = [
    'ohos.permission.APPROXIMATELY_LOCATION' as Permissions,
    'ohos.permission.LOCATION' as Permissions
  ];
  const res: PermissionResult = await PermissionUtil.ensure(this.context, permissions);

  if (res.state === PermissionState.GRANTED) {
    // 开始跑步
  } else if (res.state === PermissionState.PERMANENTLY_DENIED) {
    // 提示用户去 设置 > 应用 > 权限 手动开启
  } else if (res.state === PermissionState.DENIED) {
    // 本次拒绝，给出降级路径
  }
}
```

`this.context` 是 `common.UIAbilityContext`，在页面里用 `getContext(this) as common.UIAbilityContext` 获取。

**调用时机**：放在用户点击触发的事件里，不要放在 `aboutToAppear` 里冷启动就弹窗——既容易被审核判定申请时机不合理，也容易引起用户反感。

## API

| 方法 | 说明 |
|---|---|
| `PermissionUtil.check(permission)` | `Promise<boolean>`，检查单个权限是否已授权，`system_grant` 直接返回 true |
| `PermissionUtil.checkAll(permissions)` | `Promise<boolean>`，检查一组权限是否全部已授权 |
| `PermissionUtil.ensure(context, permissions)` | `Promise<PermissionResult>`，一站式申请 |

`PermissionState` 取值：`GRANTED` / `DENIED` / `PERMANENTLY_DENIED` / `ERROR`。

## 配置要求

使用前必须在 `module.json5` 里声明权限，且写清 `reason` 与 `usedScene`：

```json5
"requestPermissions": [
  {
    "name": "ohos.permission.LOCATION",
    "reason": "$string:location_reason",
    "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
  },
  {
    "name": "ohos.permission.APPROXIMATELY_LOCATION",
    "reason": "$string:location_reason",
    "usedScene": { "abilities": ["EntryAbility"], "when": "inuse" }
  }
]
```

申请精确定位 `LOCATION` 时，必须同时声明 `APPROXIMATELY_LOCATION`，两者一起申请。

## 版本要求

- `requestPermissionOnSetting` 需要 API 12+
- 基于 HarmonyOS NEXT / Stage 模型 / ArkTS

## License

Apache-2.0
