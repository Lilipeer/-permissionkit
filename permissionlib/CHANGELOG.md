# Changelog

## 0.1.0

- 首个版本发布
- `PermissionUtil.check` / `checkAll` / `ensure` 三个方法
- 支持权限三态判断：已授权、本次拒绝、永久拒绝
- 永久拒绝时自动调用 `requestPermissionOnSetting` 二次引导
- 自动跳过 `system_grant` 类型权限，避免结果数组错位
