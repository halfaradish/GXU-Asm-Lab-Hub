# 贡献与新增实验规范（CONTRIBUTING）

本文档规定本仓库的结构、命名、编码与接入新实验（lab）的标准流程。
**所有新增实验、修改现有实验、向仓库贡献代码的改动都应遵守本文档。**

> 维护约定：修改本规范本身需要单独提交并在提交信息中注明 `docs(contributing)`。

---

## 1. 仓库结构与职责

```
asm-lab-hub/
├─ run.bat / setup.bat        # 入口脚本（菜单 / 首次配置）
├─ tools/
│  ├─ gen.ps1                 # 唯一生成器：*.tpl → 生成学号相关文件
│  ├─ dosbox-x/               # 统一运行环境（便携、含 COPYING）
│  └─ masm/                   # DOS 工具链（Masm/link/debug）
├─ labs/
│  └─ labN/                   # 每个实验一个目录（N 为小写数字）
├─ reports/                   # 老师报告模板（学生填写后的报告不建议提交）
└─ README.md                  # 项目总览
```

- **一个实验 = 一个 `labs/labN/` 目录**，目录内自包含，不跨目录引用源码。
- 公共能力（生成器、工具链、运行环境）**只允许**放在 `tools/`，实验目录不得复制工具。
- `labs/` 下**禁止**放公共脚本或共享数据；需要共享时先提 issue 讨论。

---

## 2. 硬性规则（不满足则不予合入）

### 2.1 命名（DOS 8.3）

`labs/labN/` 下**会被 DOS 程序或批处理访问**的文件/目录名必须是 8.3 格式：

- ✅ `jjb.asm`、`cmos.asm`、`lab4.asm`、`run.bat`、`cmds.txt`、`screenshot.png`（仅 README 引用）
- ❌ `experiment4.asm`（超 8 字符）、`九九表.asm`（中文）、`my-first-lab.asm`

> 原因：DOS 只能看到 `XXXXXX~1` 形式的短名，`type`、`masm` 等命令会找不到文件。
> `labs/`、`lab1`、`tools`、`masm` 等仓库目录名本身也保持短小。

### 2.2 换行与编码

| 文件类型 | 换行 | 编码 |
|---|---|---|
| `.bat` `.asm` `.tpl` `.ps1` `.ini` `.txt` | **CRLF** | ASCII，或 ANSI/GBK 且**无 BOM** |
| `README.md` / `CONTRIBUTING.md` | LF | UTF-8 |
| 生成物（`cmds.txt`、`*.asm` 由 tpl 生成） | CRLF | ANSI/GBK 无 BOM |
| 截图 | — | PNG |

- `.gitattributes` 已强制 `*.bat/*.asm/*.tpl/*.ps1/*.ini` 为 CRLF，请勿修改该规则。
- **禁止 UTF-8 BOM**：MASM 会报 `A2105`，cmd 也可能解析异常。
- `.bat`/`.ps1` 里的**提示信息一律用 ASCII**（cmd 默认 GBK，UTF-8 会乱码）；中文只写在 README。

### 2.3 汇编源程序

- **完整段格式**（兼容 MASM 5.0 与 6.x）：

  ```asm
  stk     segment stack
          db      100h dup(0)
  stk     ends

  data    segment
          ...
  data    ends

  code    segment
          assume  cs:code,ds:data,ss:stk
  start:
          ...
          mov     ax,4c00h
          int     21h
  code    ends
          end     start
  ```

- **只用 8086 指令集**，禁止 `.286/.386` 伪指令与 32 位寄存器。
- 显示字符用 2 号功能（`mov ah,2 / int 21h`）；显示字符串用 9 号功能（`'$'` 结尾）。
- 子程序内部 `push/pop` 保存用到的寄存器，除入口/出口参数外不破坏调用者状态；
  子程序头注释写清：功能、入口参数、出口参数。
- 文件顶部注释块必须包含：实验名、实验要求摘要、运行环境（MASM 5.0/6.x + DOSBox）。
- **禁止硬编码真实学号/姓名**（需要学号时走 `*.tpl`，见第 4 节）。

### 2.4 批处理（run.bat）

统一模板见第 3.3 节，必须保留以下要素：

- `setlocal` / `endlocal`；
- 用 `%~dp0` 推导仓库根，**禁止写死盘符或路径**；
- 自动从 H–Z 中选一个**空闲**盘符（`if not exist X:\` 判定），用 `subst` 映射仓库根为
  ASCII 盘符；**不得**对已占用的盘符执行 `subst /d`（会破坏用户已有映射），结束后清理本次选用的盘符；
- `-conf "%DRV%:\tools\dosbox-x\dosbox-x.conf"` 显式指定配置；
- 工具存在性检查（缺失时提示并 `pause`）；
- **不得模拟按键**（SendKeys 无法送入 DOSBox-X 窗口）；需要自动执行的一律用 `-c` 参数。

### 2.5 不得提交的内容

以下内容已被 `.gitignore` 忽略，**不要用 `git add -f` 强制加入**：

- `student.ini`（个人信息）、`labs/lab1/cmds.txt`（含学号）、`labs/lab4/search.asm`（含姓名全拼）、
  `labs/lab5/menu.asm`（含学号/姓名/班别）；
- `*.OBJ`、`*.EXE`、`*.MAP` 等编译产物；
- DOSBox 截图输出目录 `capture/`；
- 任何真实姓名、学号、班级等个人信息的示例（示例统一使用：张三 / 计科000 / 2024000000）。

---

## 3. 新增实验标准流程（Checklist）

### 3.1 步骤

1. 建目录 `labs/labN/`（N 顺延，如 `lab4`）；
2. 写源程序（8.3 文件名，如 `lab4.asm`），按 2.3 节规范；
3. 按模板写 `run.bat`（3.3 节），只改 3 处：`mount c` 目录、汇编/链接/运行的程序名；
4. 按模板写 `README.md`（3.4 节），**必须包含“实验报告怎么写”章节**；
5. 若涉及学号：新增 `xxx.tpl`（使用第 4 节占位符），**不要**手写生成物；
6. 根 `run.bat` 菜单注册新实验（3.5 节）；
7. 本地验证（3.6 节）；
8. 截图并放入 `labs/labN/screenshot.png`；
9. `git status` 自检（无生成物/个人信息）；
10. 按第 6 节规范提交。

### 3.2 自检清单（提交前逐项勾选）

- [ ] 目录为 `labs/labN`，源文件 8.3 命名，无中文/长文件名
- [ ] `.asm/.bat/.tpl` 为 CRLF、无 BOM；bat 提示信息为 ASCII
- [ ] 源程序为完整段格式、8086 指令、子程序保护寄存器
- [ ] `run.bat` 与模板一致（subst / -conf / 错误检查 / 清理）
- [ ] 根菜单已注册，且 `errorlevel` 判断顺序正确（从大到小）
- [ ] 通过菜单和直接双击两种方式都能运行成功
- [ ] 汇编输出 `0 Warning Errors / 0 Severe Errors`，结果与预期一致
- [ ] `README.md` 章节齐全（含报告写作说明）
- [ ] `screenshot.png` 为真实运行截图，且不含个人学号/姓名
- [ ] `git status` 中没有 `*.OBJ/*.EXE/student.ini/cmds.txt`
- [ ] 提交信息符合第 6 节规范

### 3.3 `labs/labN/run.bat` 模板

```bat
@echo off
rem =====================================================
rem  LabN : <实验名称>
rem  C: = this lab folder, D: = tools\masm
rem =====================================================
setlocal
for %%I in ("%~dp0..\..") do set "HUB=%%~fI"

if not exist "%HUB%\tools\masm\masm.exe" (
    echo [ERROR] tools\masm\Masm.exe not found.
    echo Please put Masm.exe / link.exe / debug.exe into tools\masm first.
    pause
    exit /b 1
)

rem Pick a free drive letter (H-Z) so existing subst mappings are kept
set "DRV="
for %%D in (H I J K L M N O P Q R S T U V W X Y Z) do (
    if not defined DRV (
        if not exist %%D:\ (
            subst %%D: "%HUB%" >nul 2>&1
            if not errorlevel 1 set "DRV=%%D"
        )
    )
)
if not defined DRV (
    echo [ERROR] No free drive letter H-Z for subst.
    pause
    exit /b 1
)

rem Map the repo root to the free drive so DOSBox gets a pure-ASCII path
rem (works even if the repo lives in a path with spaces or Chinese chars)

"%HUB%\tools\dosbox-x\dosbox-x.exe" -conf "%DRV%:\tools\dosbox-x\dosbox-x.conf" -c "mount c %DRV%:\labs\labN" -c "mount d %DRV%:\tools\masm" -c "c:" -c "d:\masm labN;" -c "d:\link labN;" -c "labN"

subst %DRV%: /d >nul 2>&1
endlocal
```

> 只允许修改：注释里的实验名、`mount c %DRV%:\labs\labN`、以及三个 `labN`（源文件名）。
> 盘符选择块不要改成固定的 `H:`，否则会覆盖用户已有的映射。
> 例外：程序直接写显存覆盖屏幕的实验（如 lab4），可在运行命令前加 `-c "cls"`
> 清屏，避免 masm/link 输出残留在结果下方影响截图。
> 交互式实验（如 DEBUG 操作）可把最后的 `-c "labN"` 换成 `-c "type cmds.txt" -c "d:\debug"` 之类的启动命令。

### 3.4 `labs/labN/README.md` 模板

````markdown
# 实验N：<实验名称>

<实验要求摘要，2~3 行>

## 文件说明

| 文件 | 说明 |
|---|---|
| `labN.asm` | 完整源程序（MASM 5.0 / 6.x 通用） |
| `run.bat` | 一键：挂载 → masm → link → 运行 |

## 运行

双击 `run.bat`（或从根目录 `run.bat` 菜单选 N），DOSBox-X 里自动执行……

## 预期输出

![运行结果](screenshot.png)

```
<预期输出样例>
```

## 原理 / 程序结构

- <算法要点、寄存器分配、子程序说明>

## 实验报告怎么写

报告模板：`reports/<模板文件名>`

| 模板章节 | 填写内容 |
|---|---|
| 封面 | 补 专业班级 / 学生姓名 / 学号 / 提交日期 |
| 一、实验目的 | 模板已给，可保留（或按本实验改写） |
| 二、实验设备与环境 | 主流微型计算机 / Windows / DOSBox-X 2026.10.01 + MASM 5.00 |
| 三、实验内容 | <复述要求 + 算法说明> |
| 四、实验结果截图 | 插入本目录 `screenshot.png`（或自己运行后截图） |
| 五、程序代码 | <若模板有该章节>粘贴源程序全文；Times New Roman、12 号、1.5 倍行距 |

> 截图方式：DOSBox-X 窗口内 `Ctrl+F5`，或 `Win+Shift+S`。
> ⚠️ 涉及学号的截图在公开前请打码。
````

### 3.5 根 `run.bat` 菜单注册

- `choice` 增加一个字符（示例：加入 lab5 后为 `choice /c 1234560`，`0` 排在最后，对应 errorlevel 7）；
- `if errorlevel` 判断**必须从大到小**书写（`if errorlevel N` 表示 ≥N）；
- 新实验插在“Re-run setup”之前、原实验之后，并在菜单文本中同步显示。

```bat
echo    [5] Lab5  <实验名称>
echo    [6] Re-run setup (change student info)
echo    [0] Exit
choice /c 1234560 /n /m "Select: "
if errorlevel 7 exit /b 0
if errorlevel 6 (
    call "%~dp0setup.bat"
    goto menu
)
if errorlevel 5 (
    call "%~dp0labs\lab5\run.bat"
    goto menu
)
if errorlevel 4 (
    call "%~dp0labs\lab4\run.bat"
    goto menu
)
...
```

### 3.6 本地验证要求

1. 根菜单进入新实验：汇编 `0 Warning / 0 Severe`，输出与 README 一致；
2. 直接双击 `labs/labN/run.bat`：同样成功；
3. 关闭 DOSBox 后本次选用的盘符已清理（`cmd /c subst` 中无该盘符，且原有映射未被破坏）；
4. **克隆验证**（推荐）：`git clone` 到临时目录后直接运行新实验，确认无隐藏依赖。

---

## 4. 学号相关文件（`*.tpl`）

需要学号时**只允许**新增模板文件，由 `tools/gen.ps1` 生成实际文件：

| 占位符 | 示例（假数据） | 用途 |
|---|---|---|
| `%%ID%%` | `2024000000` | 完整学号（字符串显示） |
| `%%ID4%%` | `0000` | 末 4 位（保留前导零） |
| `%%ID4_REV%%` | `0,0,0,0` | 末 4 位反转的 `db` 序列（低地址存个位） |
| `%%ID_ASCII%%` | `32 30 32 34 ...` | 完整学号的十六进制 ASCII 字节（DEBUG 的 `e` 命令） |
| `%%NAME%%` / `%%CLASS%%` | `张三` / `计科000` | 姓名 / 班级 |
| `%%NAMEPY%%` | `Zhang San` | 姓名全拼（实验4模式串，`student.ini` 的 `pinyin=` 键） |

- 模板文件命名：`<目标文件名>.tpl`（如 `cmds.txt.tpl` → 生成 `cmds.txt`）；
- 生成物加入 `.gitignore`，**不得提交**；
- 占位符替换由生成器统一完成，**不要**在运行脚本里做字符串替换；
- `%%NAME%%`/`%%CLASS%%` 生成的是 ANSI/GBK 中文；程序若直接输出中文，运行前需 `chcp 936`
  （DOSBox-X 自带 936；lab5 的 `run.bat` 已内置）；
- `student.ini` 可能是 cmd 写入的 ANSI/GBK，也可能是编辑器保存的 UTF-8；
  `gen.ps1` 会先按严格 UTF-8 解码、失败再按 ANSI 解码；模板文件本身保持 UTF-8；
- 仓库内文档/示例中的学号一律使用假数据 `2024000000`。

---

## 5. 截图与报告

- 每个实验最多保留一张 `labs/labN/screenshot.png`（完整窗口，含命令与结果）；
- 菜单类实验（lab5）报告需要多张截图（菜单、A–E 各一张）；仓库仍只保留一张
  **不含个人信息**的 `screenshot.png`（建议用菜单画面），其余截图只放进自己的报告；
- 截图必须来自**真实运行**，禁止拼接、伪造或手打输出；
- 报告中引用截图时直接插入该文件，字体/行距按老师模板要求（程序代码：Times New Roman 12 号、1.5 倍行距）；
- 新增报告模板放入 `reports/`，建议命名 `labN-报告模板.docx`；已有模板保持原名，避免破坏 README 引用；
- 学生填写后的报告含个人信息，**不建议提交到公开仓库**。

---

## 6. 提交规范

### 6.1 提交信息

格式：`<类型>(<范围>): <简述>`

| 类型 | 场景 | 示例 |
|---|---|---|
| `labN` | 新增/修改实验 | `lab4: 新增键盘输入实验` |
| `fix` | 修复缺陷 | `fix(lab3): 修正 BCD 转换公式` |
| `docs` | 文档 | `docs: 补充实验2报告说明` |
| `chore` | 工具/构建 | `chore: 更新 DOSBox-X 便携版` |

要求：一次提交只做一件事；简述用中文、不超过 50 字。

### 6.2 提交前自检

```bash
git status --short          # 不应出现 OBJ/EXE/student.ini/cmds.txt
git diff --stat             # 改动范围是否符合预期
```

---

## 7. 禁止事项

1. 提交编译产物、生成物、个人配置或任何真实个人信息；
2. 修改 `tools/dosbox-x/dosbox-x.conf` 中的 `working directory option`（会重新弹出文件夹选择框），
   或删除 `tools/dosbox-x/COPYING.txt`（GPLv2 要求保留）；
3. 在 `labs/` 下使用长文件名/中文文件名，或跨实验目录引用源码；
4. 绕过 `run.bat` 直接双击 `dosbox-x.exe` 运行（缺少 subst/conf 设置，中文路径会失败）；
5. 在 `.bat/.ps1` 中硬编码本机路径、盘符或用户名；
6. 用 UTF-8 BOM 或 LF 保存 `.bat/.asm/.tpl`；
7. 用模拟按键实现交互（无法送入 DOSBox-X 窗口）。

---

## 8. 审核清单（维护者用）

- [ ] 结构与命名符合第 1、2 节
- [ ] `run.bat` 与 3.3 模板一致，错误处理完整
- [ ] 根菜单 `choice`/`errorlevel` 顺序正确
- [ ] 真机运行：0 错误、输出正确、退出后 `subst` 已清理
- [ ] 克隆后可直接运行（无隐藏依赖）
- [ ] README 章节齐全，含“实验报告怎么写”
- [ ] 截图真实且无个人信息
- [ ] `git status` 干净、提交信息符合第 6 节

---

## 9. 常见问题

| 症状 | 原因 / 解决 |
|---|---|
| 汇编报 `A2105` | 用了 6.x 伪指令（`.model/.startup`）或用 UTF-8 BOM 保存 → 改完整段格式、存 ANSI 无 BOM |
| `type cmds.txt` 呈阶梯状 | 文件是 LF 换行 → 用 `setup.bat` 重新生成（生成器转 CRLF） |
| DOSBox 弹出“选择工作文件夹” | 未用 `-conf` 启动 → 检查 run.bat |
| 挂载失败 / 找不到文件 | 路径含中文/空格且未走 `subst` 盘符映射，或文件名超过 8.3 |
| 汇编/链接后找不到 OBJ/EXE | 检查 `mount` 的 C: 是否指向本实验目录 |
| 没有空闲盘符 / `subst` 失败 | H–Z 都被占用 → 先释放一个盘符；脚本会跳过已占用盘符，不会破坏原有映射 |
| lab5 姓名/班别乱码 | 未执行 `chcp 936`；用 lab5 的 `run.bat` 启动（已内置） |
