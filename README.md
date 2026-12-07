# @lili-peer/permissionkit

鸿蒙（HarmonyOS / OpenHarmony）运行时权限封装。把"检查 → 申请 → 拒绝 → 永久拒绝二次引导"这一整条链路收进一个方法，业务代码不再散落 `requestPermissionsFromUser` 和 `checkAccessToken`。

## 安装

```bash
ohpm install @lili-peer/permissionkit
```

## 快速使用

```ts
import { PermissionUtil, PermissionState, PermissionResult } from '@lili-peer/permissionkit';
import { Permissions, common } from '@kit.AbilityKit';

async requestLocation(): Promise<void> {
  const permissions: Array<Permissions> = [
    'ohos.permission.APPROXIMATELY_LOCATION' as Permissions,
    'ohos.permission.LOCATION' as Permissions
  ];
  const res: PermissionResult = await PermissionUtil.ensure(this.context, permissions);

  if (res.state === PermissionState.GRANTED) {
    // 已授权，开始业务
  } else if (res.state === PermissionState.PERMANENTLY_DENIED) {
    // 用户勾选了"不再询问"，引导去系统设置页手动开启
  } else if (res.state === PermissionState.DENIED) {
    // 本次拒绝，给出降级路径
  }
}
```

完整的 API 说明、配置要求和避坑要点见 [库的 README](./permissionlib/README.md)。

## 仓库结构

| 目录 | 用途 |
|---|---|
| `permissionlib/` | 要发布的 ohpm 库模块，三件套齐全 |
| `entry/` | 可运行的 demo，真机验证用，也是 ohpm 审核材料 |
| `PUBLISH.md` | 上架操作手册 |

## 解决什么问题

- `checkAccessToken` 需要 `accessTokenId`，用 `getBundleInfoForSelfSync` + `GET_BUNDLE_INFO_WITH_APPLICATION` 正确获取
- `system_grant` 权限自动跳过，避免申请结果数组错位
- 用户拒绝且不再询问时（`dialogShownResults=false`），自动切 `requestPermissionOnSetting` 二次引导
- 全程按 ArkTS 严格模式编写，Kit 导入体系，显式类型

## 版本要求

HarmonyOS NEXT / API 12+ / Stage 模型 / ArkTS，`requestPermissionOnSetting` 需 API 12+。

## License

Apache-2.0
