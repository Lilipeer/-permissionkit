# @lili-peer/permissionkit 上架手册

本文件记录从本地工程到 ohpm 中心仓上架的完整步骤。按顺序执行。

## 已完成

- [x] 库模块编译通过，真机 demo 运行验证通过
- [x] 三件套齐全：README.md / CHANGELOG.md / LICENSE(Apache-2.0)
- [x] 包名已改为 `@lili-peer/permissionkit`
- [x] repository 已指向 `https://gitee.com/lili-peer/permissionkit.git`
- [x] `modelVersion` 与 `compatibleSdkVersion` 已按 DevEco 6.1 规范配置

## 第一步：建 Git 仓库并推送代码

仓库地址：`https://gitee.com/lili-peer/permissionkit.git`

在工程根目录执行（把全局配置换成你自己的用户名和邮箱）：

```bash
cd C:/Users/lenovo/WorkBuddy/ai/permissionkit

# 如果之前没配过 git 身份，先配置
git config user.name "lili-peer"
git config user.email "你的Gitee邮箱"

git init
git add .
git commit -m "feat: initial release of @lili-peer/permissionkit v0.1.0"
git remote add origin https://gitee.com/lili-peer/permissionkit.git
git push -u origin main
```

**注意**：推送前确认仓库是空的。如果创建仓库时勾选了"设置模板"生成了 README，先删掉或在本地 pull 合并，否则 push 会被拒绝。

推送后打 tag：

```bash
git tag v0.1.0
git push origin v0.1.0
```

## 第二步：ohpm 中心仓账号准备

1. 打开 https://ohpm.openharmony.cn/ 注册账号并完成实名认证
2. 进入「个人中心 → 组织管理 → 新增组织」
   - 组织名：`lili-peer`（必须与包名 `@lili-peer/permissionkit` 的前缀一致）
   - 描述：随便写，不能空
3. 进入「个人中心 → 认证管理 → 新增 OHPM 公钥」，稍后用

## 第三步：生成密钥并配置

```bash
# 生成 RSA 密钥，必须用 PEM 格式，密码不能为空
ssh-keygen -m PEM -t RSA -b 4096 -f ~/.ssh_ohpm/mykey

# 把生成的 mykey.pub 内容粘贴到中心仓「新增 OHPM 公钥」

# 配置私钥路径
ohpm config set key_path ~/.ssh_ohpm/mykey

# 中心仓「个人中心」复制发布码，配置进去
ohpm config set publish_id 你的发布码
```

## 第四步：打 release 包并发布

```bash
cd C:/Users/lenovo/WorkBuddy/ai/permissionkit

# 先确认版本号没被占用
ohpm info @lili-peer/permissionkit

# 构建 release HAR（debug 包含源码，不能发布）
hvigorw --mode module -p module=permissionlib@default -p product=default assembleHar

# 发布
ohpm publish ./permissionlib/build/default/outputs/default/permissionlib.har
```

## 第五步：等审核

- 提交 ≠ 通过。审核期间 `ohpm info @lili-peer/permissionkit` 返回 404 是正常的
- 审核主要看：三件套非空、`oh-package.json5` 必填字段完整、仓库可访问、有 demo
- 版本号一旦审核通过就永久占用，即使下架也拿不回来

## 发布后验证

```bash
ohpm install @lili-peer/permissionkit
```

或者在任意鸿蒙工程的 `oh-package.json5` 里加依赖：

```json5
"dependencies": {
  "@lili-peer/permissionkit": "^0.1.0"
}
```
