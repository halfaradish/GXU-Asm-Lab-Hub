# 实验3：读取 CMOS RAM 信息

编写汇编程序，读取 CMOS RAM 中的年、月、日、星期、时、分、秒，
按格式 **`20YY-MM-DD, XXX, HH-MM-SS`** 显示：

- `20YY-MM-DD`：年月日；
- `XXX`：`MON`、`TUE`、`WED`、`THU`、`FRI`、`SAT`、`SUN`；
- `HH` 为 00–23，`MM` 为 00–59，`SS` 为 00–59。

## 文件说明

| 文件 | 说明 |
|---|---|
| `cmos.asm` | 完整源程序（MASM 5.0 / 6.x 通用） |
| `run.bat` | 一键：挂载 → `masm` → `link` → 运行 |

## 运行

双击 `run.bat`（或从根目录 `run.bat` 菜单选 3），DOSBox-X 里自动执行
`masm cmos;`、`link cmos;`、`cmos`。

## 预期输出（示例）

![运行结果](screenshot.png)

```
2026-11-16, MON, 13-38-51
```

时间和日期取自 DOSBox 模拟的 CMOS 时钟（跟随主机时间）。

## 原理

- CMOS 通过两个端口访问：`70H` 写寄存器号，`71H` 读/写数据；
- 用到的寄存器：`00H` 秒、`02H` 分、`04H` 时、`06H` 星期（1=周日）、
  `07H` 日、`08H` 月、`09H` 年（两位）、`0BH` 状态寄存器 B；
- 状态寄存器 B：bit2=1 表示二进制格式（否则为 BCD）；bit1=1 表示 24 小时制
  （否则 12 小时制，小时最高位为 PM 标志）。程序对两种格式都做了处理；
- 星期码 1~7 查表 `wtab`（`SUN/MON/.../SAT`）输出三个字母。

## 子程序

| 子程序 | 功能 |
|---|---|
| `cmosread` | 读一个 CMOS 寄存器（入口 AL=寄存器号） |
| `cmosget` | 读并换算成二进制（BCD 模式时调用 `bcd2bin`） |
| `bcd2bin` | BCD → 二进制（十位×10+个位） |
| `dispdec2` | 显示 AL 的两位十进制数 |
| `dispweek` | 按星期码输出 `SUN`~`SAT` |
| `dispchar` | 显示 DL 中一个字符 |
