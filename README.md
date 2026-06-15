<p align="center">
  <img src="assets/hero.png" alt="VoiceMeeter RX Auto-Reconnect" width="720">
</p>

<h1 align="center">VoiceMeeter 接收器自动重连 · VoiceMeeter RX Auto-Reconnect</h1>

<p align="center">拔插无线麦接收器后，VoiceMeeter 自己把麦认回来 —— 你一下都不用点。</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-Windows-black">
  <img src="https://img.shields.io/badge/PowerShell-5.1+-black">
  <img src="https://img.shields.io/badge/license-MIT-black">
</p>

---

> **TL;DR (English).** On Windows, VoiceMeeter marks a USB mic input red ("device offline") every time you unplug and re-plug the receiver, forcing you to re-select the device by hand. This tiny PowerShell watcher notices the receiver coming back and tells VoiceMeeter to restart its audio engine — which re-binds the input *by name* automatically. Red gone in ~3 seconds, zero clicks. Install once, forget it.

## 这个项目是来解决什么的

如果你用 VoiceMeeter(Banana / Potato)接无线麦，大概率遇到过这个糟心事:**调试时把 USB 接收器拔下来再插回去，VoiceMeeter 那一路输入就变红(设备掉线)，必须手动重新选一遍设备**。一天来回几次，烦。

这个小工具只干一件事:**接收器插回来的瞬间，自动帮你把它认回来**。红色自己消失，大约 3 秒，你不用碰鼠标。

装一次，以后忘了它存在就好。

## 怎么用

需要:Windows + VoiceMeeter(Banana / Potato) + 一个 USB 无线麦接收器。

```powershell
# 在仓库目录里跑(右键“用 PowerShell 运行”也行):
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

装完它会在每次开机后台静默运行,什么界面都没有。想撤掉:

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

> **换不是大疆的接收器?** 默认认的是大疆(DJI)无线麦接收器(USB `VID_2CA3&PID_4011`)。换别的设备:打开 `voicemeeter-rx-autoreconnect.ps1`,把顶部 `$UsbMatch` 改成你设备的 USB ID(设备管理器 → 右键设备 → 属性 → 详细信息 → “硬件 ID”)。

## 它是怎么做到的(给好奇的人)

<p align="center"><img src="assets/02-mechanism.png" alt="工作原理" width="640"></p>

关键在于:**VoiceMeeter 配置里记的是设备的「名字」**。所以根本不用“重新选设备”——只要在接收器在场时让它**重启一次音频引擎**,它就会按名字把输入自动认回去。

于是这个脚本就当个门卫:盯着那个 USB 设备,一旦它从“拔出”变“插入”,等 Windows 枚举完(约 2.5 秒),就通过 VoiceMeeter 的 Remote API 发一个“重启引擎”。选“重启引擎”而不是“改设备”,是因为它跟接口类型(WDM / KS / MME)无关,谁都适用。

> 顺带说一句:VoiceMeeter 自己**没有**“忽略掉线 / 自动重连硬件输入”这种开关,所以只能这么绕。

## 效果

<p align="center"><img src="assets/03-result.png" alt="效果" width="640"></p>

拔了再插 → 约 3 秒 → 红色自己变好,输入自动绑回。零点击。日志写在脚本同目录的 `rx-autoreconnect.log`,想看它什么时候动过手随时翻。

## 给同样玩 AI / vibe coding 的朋友

这东西我一行代码没手写——是和 Claude 一起,从“VoiceMeeter 到底有没有这个设置”一路查到“用 Remote API 重启引擎按名字重绑”,再实测验证、打包出来的。如果你也这么干:这个仓库替你省下的,是翻文档、试错、验证的那几个小时,以及那一堆 token。直接拿走用。

## License

MIT — 见 [LICENSE](LICENSE)。
