# 作业 8：工资记录表

三个独立的 8086 汇编模块处理 1975–1995 年的 21 条记录，输出年份、总收入、雇员人数和向下取整的人均收入。内部记录为 16 字节；输出四列用空格分隔。

在有 GNU `as`、`ld` 和 Python 3 的 Linux 环境中，用 `sh build.sh` 生成 `PAYROLL.COM`。在 DOSBox 中运行 `PAYROLL.COM > ACTUAL.TXT`，然后在宿主机执行 `python3 check_payroll.py ACTUAL.TXT expected.tsv`。

此版为 GNU 工具链版本，已验证 21 行、84 个字段。未核实老师是否另有工具链或版式要求。
