# 作业 7：多模块 DOS 日历

沿用作业 6 的年／月输入、周日开始的日历和公历闰年规则。支持 1900–2099，拒绝非法年月。`main.s` 处理输入和调用，`dates.s` 计算起始星期与天数，`output.s` 排版；三个源模块单独汇编后链接。`trace.inc` 是三模块共用的测量宏。

## 构建和运行

- 在 Linux 或 WSL 安装 GNU binutils（支持 i386）与 Python 3，运行 `sh build.sh`，生成 `CALENDAR.EXE`。
- 将生成文件放入 DOS/DOSBox，在 DOS 中执行 `CALENDAR` 再输入年与月；执行 `CALENDAR /T` 可同时打印调用轨迹。
- 批量复核：`python3 verify.py <guest-directory> --prepare` 生成 5 个 CR 分隔的 DOSBox 输入文件；将 EXE 放到同目录，在 DOS 运行 `CALENDAR /T <IN1.TXT >OUT1.TXT`，替换序号依次跑 1–5，再在宿主执行 `python3 verify.py <guest-directory>`。

## 近调用与远调用

- 近调用 `E8 rel16`，只压入下一条指令的 IP；入口比调用前少 2 字节栈空间，`RET` (`C3`) 恢复 IP。
- 远调用 `9A off16 seg16`，同时压入返回 CS 和 IP（栈顶为 IP，下一字为 CS）；MZ 文件加载时按重定位表修正段字。入口 `SP` 比调用前少 4。`RETF 4` (`CA 04 00`) 恢复 IP、CS 并释放两个字的实参。
- 宏记录调用点、入口和返回点的 CS、IP、SP、栈顶两个字；宏自身临时占用的 4 字节不计入记录。下面是 DOSBox 0.74-3 的 1900 年 2 月实测；实际段基址可能随环境变化。

```text
TRACE CS IP SP TOS NEXT
NB 01A1 00DD 03FC ABAB CDCD
NE 01A1 016E 03FA 00E0 ABAB
NR 01A1 00E0 03FC ABAB CDCD
FB 01A1 0094 03F8 0002 076C
FE 01CA 0000 03F4 0099 01A1
FR 01A1 0099 03FC ABAB CDCD
```

`verify.py` 对照 Python 公历日历及 EXE 中的 `E8`／`9A` 机器码，核对调用跳转目标、返回地址、MZ 重定位和栈变化。1900/02（非闰年）、2000/02（闰年）、2026/11、2099/12、错误年月重输得到 2026/02，5 组均通过。未在实体 8086 或老师环境运行。
