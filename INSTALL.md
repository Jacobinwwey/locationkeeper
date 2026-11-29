# 安装步骤（SideStore → LocationKeeper）

## 0. 前置检查

SideStore 必须已经是「能用」的状态，否则装任何 IPA 都会失败：

- [ ] SideStore 已装好，并用你的 Apple ID 登录过；
- [ ] 配对文件（`.mobiledevicepairing`）已导入 SideStore；
- [ ] **LocalDevVPN 已连接**（SideStore 的所有安装/刷新动作都依赖它）；
- [ ] 手机已信任你的开发者证书（设置 → 通用 → VPN 与设备管理）。

## 1. 安装 LocationKeeper

**方式 A：一条链接（推荐）**

手机 Safari 打开：

```
sidestore://install?url=https://github.com/Jacobinwwey/locationkeeper/releases/download/v1.0.0/LocationKeeper.ipa
```

系统会跳到 SideStore 并开始签名安装。

**方式 B：手动导入**

1. 把 `LocationKeeper.ipa` 传到手机（AirDrop / 文件 App / 网盘均可）；
2. 打开 SideStore → 右上角「+」→ 选择该 IPA；
3. 等待签名完成。

> 不要用 LiveContainer 装它：后台定位需要系统的后台模式权限，容器里拿不到，App 会在后台被挂起。

## 2. 首次启动

1. 打开 LocationKeeper；
2. 允许定位 → **选择「始终允许」**；
3. 界面显示 `运行中 / authorization: always` 即成功。

App 会在后台持续调用 `startUpdatingLocation()`，iOS 侧就一直存在定位订阅，iAP2 注入的位置不会因为锁屏或切 App 而失效。

## 3. 两条快捷指令自动化（可选但推荐）

**重启手机后自动拉起**（iOS 不允许第三方 App 自启动）

- 快捷指令 → 自动化 → 新建 → 「充电器已连接」→ 立即运行
- 操作：「打开 App」→ LocationKeeper
- 关闭「运行前询问」

**续签保险**（SideStore 本身会后台自动刷新）

- 自动化 → 「时间」每天 03:00 → 立即运行
- 操作：「打开 App」→ SideStore →「等待」5 秒
- 关闭「运行前询问」

## 4. 验证是否生效

保持 LocationKeeper 在后台，观察 iap2loc 控制台（http://localhost:8737/）：

- 日志里**不应**再出现 `StopLocationInformation`（订阅没断）；
- 不应出现 `路径已冻结` 与 `恢复后首帧位移`；
- `sent` 计数持续增长。

三条都满足，说明位置在锁屏、切 App、不开地图的情况下都钉在注入点。

## 5. 已知限制

- 免费 Apple ID 签名的 App **7 天过期**，需要 SideStore 续签；
- 后台定位会耗电，这是保持订阅的代价；
- 手机重启后需要重新打开一次 App（或用上面的自动化）。
