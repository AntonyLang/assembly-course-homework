# 作业 9：C 内联汇编与 INT 4

选择 8 位有符号加法作为实验。Open Watcom `#pragma aux` 在 C 中内联 `ADD AL,BL` 与 `INTO`，不使用 `JO`/`JNO`。C 程序在 DOS 实模式下保存并临时更换 4 号中断向量，让新 ISR 记录触发次数。ISR 不调用 DOS 服务；程序退出前恢复并读回原向量。

## 16 位 DOS 构建

在配置好 `WATCOM`、`INCLUDE` 和 `PATH` 的 [Open Watcom](https://openwatcom.org/) 1.9 DOS 环境下执行：

```dos
WCL -q -bt=dos -0 -ms -od -fe=INT4LAB.EXE INT4LAB.C
INT4LAB
```

`-0` 生成 8086 指令，`-ms` 使用小内存模型。退出码为 0 表示四个算例和向量恢复均通过；1 表示算例失败、2 表示向量恢复核对失败、3 表示处理程序未成功安装。

## DOSBox 0.74-3 实测

```text
positive: 7F + 01 = 80, INT4=1
negative: 80 + FF = 7F, INT4=1
carry-only: FF + 01 = 00, INT4=0
ordinary: 28 + 02 = 2A, INT4=0
PASS: INT 4 restored
```

反汇编生成的 C 版 DOS EXE，实际指令字节为 `02 C3 CE`（`ADD AL, BL` 后紧跟 `INTO`）。编译与验证都在 DOSBox 中完成，未用单独的汇编 COM 替代 C 版。未在 Borland C 或真实 DOS 主机核过。
