# Klei 饥荒双活动免油猴一键自动领皮肤工具（Windows 原生版）

作者：Yucca（B站主页：https://space.bilibili.com/5140315 ）

支持活动：
1. **圣诞寻宝盛宴 Finder's Feast**（`https://findersfeast.klei.com/`）：12/2 ~ 1/1 全 31 天完结版 + 隐藏印章册（接口直连模式，完全不受屏幕分辨率、网页缩放、窗口大小或遮挡影响）
2. **吾等静候 · 收音机解密**（`https://exspectamus.dontstarvetogether.com/`）：44 阶段全自动通关（5000 科雷点）

---

## 特点
- **零依赖单文件**：仅 ~168 KB，基于 Windows 10/11 系统自带 PowerShell + .NET 原生 WebSocket，**无需安装篡改猴、无需安装 Node.js、无需下载运行环境、无需解压压缩包**。
- **全明文透明**：无混淆、无加密，记事本可直接查看源码。
- **自动拉取最新关卡**：每次启动自动检测 GitHub Release 最新版本并同步，后续出新关无需重新下载 `.cmd`。

---

## 下载地址
- **免油猴 Windows 一键版（推荐）**：
  - Release 固定直链：https://github.com/yucca-a/tempered-season-wiki/releases/latest/download/Klei-Auto-Claim-Win.cmd
  - 仓库直链：https://raw.githubusercontent.com/yucca-a/tempered-season-wiki/main/tools/klei-auto/Klei-Auto-Claim-Win.cmd
- **篡改猴（Tampermonkey）用户脚本版**：
  - Release 固定直链：https://github.com/yucca-a/tempered-season-wiki/releases/latest/download/findersfeast-auto.user.js

---

## 使用步骤

### 1. 运行前准备
- 系统：Windows 10 / 11
- 浏览器：电脑已安装 **Edge / Chrome / Brave / QQ 浏览器 / 360 极速浏览器** 任意一种即可
- 网络：能够正常打开 Klei 活动页（若打不开，请先开启加速器或代理）

### 2. 双击启动
1. 下载 `Klei-Auto-Claim-Win.cmd` 到任意普通文件夹（例如桌面）。
   > 若浏览器下载提示保留，选择「保留」；若弹出 Windows SmartScreen 蓝色提示，点「更多信息 → 仍要运行」即可。
2. 直接双击 `Klei-Auto-Claim-Win.cmd` 打开黑色控制台窗口，你会看到菜单：
   - 输入 **`1`** 回车 → 自动完成 **圣诞寻宝盛宴（12/2 ~ 1/1 全 31 天完结版 + 隐藏印章册）**
   - 输入 **`2`** 回车 → 自动完成 **吾等静候 · 收音机解密（44 阶段 · 5000 科雷点）**
   - 输入 **`3`** 回车 → 手动检查并拉取 GitHub 最新版脚本
   - 输入 **`0`** 回车 → 退出

### 3. 首次登录与自动执行
1. 工具会自动拉起一个带独立登录档案的浏览器窗口并打开对应活动页。
2. **第一次运行**会跳转到 Klei / Steam / WeGame 登录页：直接在弹出的浏览器窗口里正常登录一次即可，**不要关闭黑色控制台窗口**。
3. 登录成功后，脚本会自动检测并开始全自动通关，控制台会实时打印每一关的进度。
   - 登录状态会保存在本地独立档案（`%LOCALAPPDATA%\yucca-klei-auto\browser-profile`），以后再次运行无需重新登录。
   - 跑 **「吾等静候」** 时，请不要最小化或切走该浏览器窗口（以免页面动画暂停）。
4. 完成后，前往 https://accounts.klei.com/account/transactions 或直接进游戏收藏栏即可看到所有皮肤与科雷点/线轴到账。

---

## 常见问题
- **Q：提示「调试端口 9333 启动超时」怎么办？**
  - 部分国产浏览器（如 QQ 浏览器）会在右下角托盘常驻后台。右键托盘图标完全退出，或改用系统自带的 Edge / Chrome（也可以设置环境变量 `FF_BROWSER` 指定浏览器 exe 路径）。
- **Q：想中途停止怎么办？**
  - 直接关闭弹出的浏览器窗口，或在黑色控制台按 `Ctrl+C` 即可立即停止。
- **Q：想换另一个 Klei 小号领皮肤怎么办？**
  - 在弹出的浏览器窗口右上角退出当前 Klei 账号，重新登录小号，再回到控制台输入 `1` 或 `2` 即可。
- **Q：以后 12/30、12/31 出了新皮肤还要重新下载 `.cmd` 吗？**
  - 不需要！每次双击启动时会自动检测并拉取 GitHub Release 上的最新脚本（也可在菜单输入 `3` 手动更新）。
