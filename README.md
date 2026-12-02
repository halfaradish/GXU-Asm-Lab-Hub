# asm-lab-hub

汇编程序设计课程实验 hub：**DOSBox-X + MASM 一键运行**，无需安装任何软件。

每个实验双击 `run.bat` 即自动完成「挂载 → 汇编 → 链接 → 运行」，结果直接显示在 DOSBox-X 窗口。

## 快速开始

1. **汇编工具已内置**：`tools\masm\` 中已附带 `Masm.exe`、`link.exe`、`debug.exe`
   （微软旧版 DOS 工具，仅供课程学习；如需替换成课程资料包中的其他版本，直接覆盖即可）。

2. **配置学号**：双击根目录 `setup.bat`，输入学号/姓名/姓名全拼/班级。
   它会生成 `student.ini`（不入库）并自动生成含学号的实验文件。

3. **开始实验**：双击根目录 `run.bat`，按菜单选择实验。

```
==================================================
   asm-lab-hub      [你的姓名 / 你的学号]
==================================================

   [1] Lab1  DEBUG practice
   [2] Lab2  9x9 multiplication table
   [3] Lab3  Read CMOS RAM date/time
   [4] Lab4  String search (highlight & blink)
   [5] Lab5  Menu selection (A-E)
   [6] Re-run setup (change student info)
   [0] Exit
```

## 目录结构

```
asm-lab-hub/
├─ run.bat                  # 主菜单
├─ setup.bat                # 首次配置（写 student.ini + 生成学号相关文件）
├─ student.ini.example      # 配置样例
├─ tools/
│  ├─ gen.ps1               # 生成器：*.tpl → 具体文件（替换学号占位符）
│  ├─ dosbox-x/             # DOSBox-X 便携版 + 统一配置（GPLv2，含 COPYING）
│  └─ masm/                 # 放入 Masm.exe / link.exe / debug.exe（不入库）
├─ labs/
│  ├─ lab1/                 # 实验1 DEBUG 操作
│  ├─ lab2/                 # 实验2 显示九九乘法表
│  ├─ lab3/                 # 实验3 读取 CMOS RAM 信息
│  ├─ lab4/                 # 实验4 字符串搜索（显存高亮显示）
│  └─ lab5/                 # 实验5 菜单选择（A-E，多分支 + 复用前四个实验）
└─ reports/                 # 实验报告（自行补充，不入库）
```

## 学号参数化机制

所有含学号的实验文件都由模板生成，源码里不写死学号：

1. `student.ini` 保存 `id=2024000000`（**按字符串处理，保留前导零**）；
2. 模板文件（`*.tpl`）里放占位符；
3. `tools\gen.ps1` 遍历所有 `*.tpl`，替换占位符并生成对应文件（ANSI/GBK 无 BOM，MASM 可直接汇编）。

支持的占位符：

| 占位符 | 示例值 | 用途 |
|---|---|---|
| `%%ID%%` | `2024000000` | 完整学号（字符串显示） |
| `%%ID4%%` | `0000` | 学号末 4 位（前导零保留） |
| `%%ID4_REV%%` | `0,0,0,0` | 末 4 位反转的 `db` 序列（低地址存个位，用于 2.24(2) 的 buffer） |
| `%%ID_ASCII%%` | `32 30 32 34 30 30 ...` | 完整学号的十六进制 ASCII 字节（DEBUG 的 `e` 命令用） |
| `%%NAME%%` / `%%CLASS%%` | `张三` / `计科000` | 姓名 / 班级 |
| `%%NAMEPY%%` | `Zhang San` | 姓名全拼（实验4模式串，`student.ini` 的 `pinyin=`） |

> 新增实验时，只需放一个 `xxx.tpl`，运行 `setup.bat`（或
> `powershell -File tools\gen.ps1`）即可生成含学号的版本。

## 实验列表

| # | 实验 | 内容 | 运行方式 |
|---|---|---|---|
| 1 | [DEBUG 操作](labs/lab1/) | `e/d/a/g/u/r/t` 命令、9 号功能显示学号、观察标志位 | 交互式（run.bat 显示命令清单） |
| 2 | [显示九九乘法表](labs/lab2/) | 9 行 9 列、TAB 间隔、`DISPUIB`/`DISPCRLF` | 全自动 |
| 3 | [读取 CMOS RAM](labs/lab3/) | 70H/71H 端口读日期时间，输出 `20YY-MM-DD, XXX, HH-MM-SS` | 全自动 |
| 4 | [字符串搜索](labs/lab4/) | `REPE CMPSB` 搜索姓名全拼，直接写 B800 显存实现高亮闪烁显示 | 全自动（先 setup 生成 `search.asm`） |
| 5 | [菜单选择](labs/lab5/) | A 学号/姓名/班别、B 九九表、C CMOS、D 字符串搜索、E 退出；`CMP/JE` 多分支 + 子程序复用实验2/3/4 | 交互式菜单（先 setup 生成 `menu.asm`；中文需 `CHCP 936`） |

## 统一环境

- **DOSBox-X 2026.10.01** 便携版（`tools\dosbox-x\`，绿色、不写 AppData 配置）；
- 统一配置 `tools\dosbox-x\dosbox-x.conf`：
  `working directory option = noprompt`（避免启动时弹文件夹选择框）；
- 启动脚本自动选择一个空闲盘符（H–Z）用 `subst` 把仓库映射成纯 ASCII 盘符再挂载，
  **不会破坏已有的 H:/I: 等映射**，仓库放在中文/带空格路径下也能运行；
- DOS 侧文件名保持 8.3（`jjb.asm`、`cmos.asm`、`search.asm`、`menu.asm`、`run.bat`），避免 DOS 程序找不到文件。

## 常见问题

| 问题 | 解决 |
|---|---|
| 提示找不到 `tools\masm\Masm.exe` | 按「快速开始」第 1 步放入三个 DOS 工具 |
| DOSBox 启动弹出“选择文件夹”对话框 | 本仓库配置已禁用；若手动启动，请加 `-conf tools\dosbox-x\dosbox-x.conf` |
| 屏幕太小/太大 | 改 `tools\dosbox-x\dosbox-x.conf` 里的 `windowresolution` |
| 汇编报错 `A2105: Expected: instruction or directive` | 用了 MASM 6.x 专属伪指令（`.model/.startup`）。本仓库程序为完整段格式，5.0/6.x 通用 |
| 如何截图 | DOSBox-X 窗口内按 `Ctrl+F5`，PNG 存到 DOSBox 的 capture 目录；或 Win+Shift+S |

## 版权与隐私

- **DOSBox-X**：GPLv2 开源软件（<https://dosbox-x.com>），本仓库附带
  `tools/dosbox-x/COPYING.txt`；如不想仓库携带 23MB 的 exe，可删除后自行下载便携包。
- **MASM/link/debug**：微软旧版 DOS 工具，仓库中附带了一份供课程学习使用；
  如需替换为课程资料包中的版本，直接覆盖 `tools\masm\` 下的同名文件即可。
- **个人信息**：`student.ini`、`labs/lab1/cmds.txt`、`labs/lab4/search.asm`（含姓名全拼）、
  `labs/lab5/menu.asm`（含学号/姓名/班别）已被 `.gitignore` 忽略；
  公开仓库前请检查报告与截图中是否包含完整学号/姓名，必要时打码（课程作业用末 4 位即可）。

## 贡献

新增实验、修改脚本或向仓库提交改动前，请先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)
（目录结构、8.3 命名、CRLF/编码、`run.bat` 模板、学号模板、提交与审核规范）。
