# LocationKeeper

一个极小的 iOS App：**持续运行 CoreLocation**，让 iOS 始终存在一个定位订阅。

## 为什么需要它

iap2loc 通过 iAP2 配件协议给 iPhone 下发定位，而 iOS 只在**有 App 订阅定位**时才使用配件数据（`0xFFFA` / `0xFFFC`）。
一旦没有 App 在取定位（关掉地图、锁屏），iOS 就回到自己的 Wi‑Fi/蜂窝定位，注入的位置随之失效。

LocationKeeper 只做一件事：申请「始终」定位权限并一直 `startUpdatingLocation()`。这样订阅不会断，注入的位置在后台、锁屏、切 App 时都保持在原处。

## 权限

首次打开会申请定位权限，请选择 **始终允许**（Always）。

## 构建

仓库自带 GitHub Actions 工作流，推送或手动触发即产出**未签名** IPA（SideStore/AltStore 会用你的 Apple ID 重新签名）：

1. 打开 Actions → `build-ipa` → Run workflow；
2. 从 Artifacts 下载 `LocationKeeper-ipa`；
3. 在 SideStore 里「+」→ 选择该 IPA 安装；
4. 打开 App，授予「始终」定位权限。

打 tag（如 `v1.0.0`）时工作流会把 IPA 附到 Release 上，这样可以直接用
`sidestore://install?url=<ipa 直链>` 一键安装。

## 说明

- 免费 Apple ID 签名的 App 7 天后过期，需要 SideStore 续签；
- 后台定位会耗电，这是保持订阅的代价；
- 开机后需要打开一次本 App（iOS 不允许第三方 App 自启动），可以用快捷指令做自动化在开机/充电时打开它。
