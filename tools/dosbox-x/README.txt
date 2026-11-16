# DOSBox-X 便携版（统一运行环境）
================

本目录是 DOSBox-X 的**最小便携集**，双击各实验的 run.bat 时由它提供 DOS 环境。

包含：
- `dosbox-x.exe`  DOSBox-X 2026.10.01（Windows x64 版）
- `drivez/`        Z: 盘附带的 DOS 工具（可留可删）
- `COPYING.txt`    DOSBox-X 的 GPLv2 许可证
- `dosbox-x.conf`  本仓库统一配置（关键一行：working directory option = noprompt，
                   避免启动时弹出“选择工作文件夹”对话框）

常用配置项（在 dosbox-x.conf 中）：
- `[sdl] windowresolution`  窗口大小（默认 1280x800）
- `[cpu] cycles`            模拟 CPU 速度（默认 3000）

说明：
- DOSBox-X 是 GPLv2 开源软件（https://dosbox-x.com），可自由再分发，
  但**保留 COPYING.txt** 并注明来源。若不想让仓库体积含 23MB 的 exe，
  可删掉本目录的 exe，改为自行到 https://github.com/joncampbell123/dosbox-x/releases
  下载 Windows 便携包，把 dosbox-x.exe 放回本目录即可。
- 本仓库运行时使用 `-conf` 显式指定本配置文件，不会读写
  `%LOCALAPPDATA%\DOSBox-X\` 下的用户配置，因此是“绿色”的。
