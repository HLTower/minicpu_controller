# 2026Spring miniCPU Logisim 模板

请在 Gradescope 提交 `miniCPU.circ`。

Gradescope 会运行一个隐藏的 Logisim 测试电路。评测不检查内部信号，只运行下面给出的汇编程序，导出 DMEM 内容，并只比较文档中列出的 DMEM word。

总分：30 分。

- `addi`：4 分
- `sw`：4 分
- 其他每条指令：2 分

需要实现的 13 条指令：

```text
add addi sub and andi or ori slt slti lw sw bne jal
```

## 测试汇编

```asm
_start:
    # 0x0000_0000 -> DMEM base
    # x27 points to the base of the checked DMEM result window
    addi    x27, x0, 0

    # x18 = 51 = 0b0011_0011
    addi    x18, x0, 51
    # x19 = 5 = 0b0000_0101
    addi    x19, x0, 5

    # x9 = 1
    addi    x9, x0, 1
    # x20 = 7
    addi    x20, x0, 7
    # x21 = -7
    addi    x21, x0, -7

    # x22 = -257 = 0xFFFFFEFF
    addi    x22, x0, -257

    # >> addi
    # 51 - 10 = 41
    addi    x5, x18, -10
    sw      x5, 0(x27)
    # -1 = 0xFFFFFFFF
    addi    x5, x0, -1
    sw      x5, 4(x27)
    # 0x400, immediate bits can look like funct7=0100000
    addi    x5, x0, 0x400
    sw      x5, 8(x27)
    # -7 + 7 = 0
    addi    x5, x21, 7
    sw      x5, 12(x27)

    # >> sw
    # -257 = 0xFFFFFEFF
    sw      x22, 16(x27)
    # 17 = 0x00000011
    addi    x5, x0, 17
    sw      x5, 20(x27)
    # -5 = 0xFFFFFFFB
    addi    x5, x0, -5
    sw      x5, 24(x27)
    # 0x123 = 291
    addi    x5, x0, 0x123
    sw      x5, 28(x27)

    # >> add
    # 51 + 5 = 56
    add     x5, x18, x19
    sw      x5, 32(x27)
    # -7 + 7 = 0
    add     x5, x21, x20
    sw      x5, 36(x27)

    # >> sub
    # 51 - 5 = 46
    sub     x5, x18, x19
    sw      x5, 40(x27)
    # -7 - 7 = -14 = 0xFFFFFFF2
    sub     x5, x21, x20
    sw      x5, 44(x27)

    # >> and
    # 51 & 5 = 1
    and     x5, x18, x19
    sw      x5, 48(x27)
    # 0xFFFFFEFF & 51 = 0x33
    and     x5, x22, x18
    sw      x5, 52(x27)

    # >> andi
    # 51 & 3 = 3
    andi    x5, x18, 3
    sw      x5, 56(x27)
    # 0xFFFFFEFF & 0x0FF = 0xFF
    andi    x5, x22, 0x0ff
    sw      x5, 60(x27)

    # >> or
    # 51 | 5 = 55
    or      x5, x18, x19
    sw      x5, 64(x27)
    # 51 | -7 = 0xFFFFFFFB
    or      x5, x18, x21
    sw      x5, 68(x27)

    # >> ori
    # 5 | 0x330 = 0x335
    ori     x5, x19, 0x330
    sw      x5, 72(x27)
    # 0 | -1 = 0xFFFFFFFF
    ori     x5, x0, -1
    sw      x5, 76(x27)

    # >> slt
    # -7 < 7 = 1
    slt     x5, x21, x20
    sw      x5, 80(x27)
    # 7 < -7 = 0
    slt     x5, x20, x21
    sw      x5, 84(x27)

    # >> slti
    # -7 < 0 = 1
    slti    x5, x21, 0
    sw      x5, 88(x27)
    # 1 < 0 = 0
    slti    x5, x9, 0
    sw      x5, 92(x27)

    # >> lw
    # load 0xFFFFFEFF from DMEM[0x10]
    lw      x5, 16(x27)
    sw      x5, 96(x27)
    # load 0xFFFFFFFB from DMEM[0x18]
    lw      x5, 24(x27)
    sw      x5, 100(x27)

    # >> bne
    # (-7 != 7) = 1, branch should be taken
    addi    x5, x0, 1
    bne     x21, x20, _label_bne_taken
    addi    x5, x0, 0
_label_bne_taken:
    sw      x5, 104(x27)
    # (7 != 7) = 0, branch should not be taken
    addi    x5, x0, 1
    bne     x20, x20, _label_bne_not_taken
    addi    x5, x0, 0
_label_bne_not_taken:
    sw      x5, 108(x27)

    # >> jal
    # first link address = 0x10c
    jal     x5, _label_jal_1
    addi    x6, x0, -1
_label_jal_1:
    sw      x5, 112(x27)
    # second link address = 0x118
    jal     x5, _label_jal_2
    addi    x6, x0, -2
_label_jal_2:
    sw      x5, 116(x27)

    # Special halt marker used by the testbench
    .word 0x00100073
```

其中 `addi x5, x0, 0x400` 是有意设置的测试点。它的立即数字段高位看起来可能像 `funct7=0100000`，但这条指令仍然必须按 `addi` 解码，不能误判成 `sub`。

最后一行：

```asm
.word 0x00100073
```

是本项目约定的特殊 halt 标记，用来表示测试程序结束。你不需要在 CPU 中实现完整的 `ebreak` 或异常处理；评测只把它当作结束标记使用，不会因为这条指令本身给分。

## 期望 DMEM 内容

评测只检查下面这些 DMEM word。

| 地址 | 期望值 | 含义 |
|---:|---:|---|
| `0x00` | `00000029` | `addi`：`51 + (-10) = 41` |
| `0x04` | `ffffffff` | `addi`：`-1` |
| `0x08` | `00000400` | `addi`：立即数 `0x400` |
| `0x0c` | `00000000` | `addi`：`-7 + 7 = 0` |
| `0x10` | `fffffeff` | `sw` |
| `0x14` | `00000011` | `sw` |
| `0x18` | `fffffffb` | `sw` |
| `0x1c` | `00000123` | `sw` |
| `0x20` | `00000038` | `add`：`51 + 5 = 56` |
| `0x24` | `00000000` | `add`：`-7 + 7 = 0` |
| `0x28` | `0000002e` | `sub`：`51 - 5 = 46` |
| `0x2c` | `fffffff2` | `sub`：`-7 - 7 = -14` |
| `0x30` | `00000001` | `and`：`51 & 5 = 1` |
| `0x34` | `00000033` | `and`：`0xFFFFFEFF & 51` |
| `0x38` | `00000003` | `andi`：`51 & 3 = 3` |
| `0x3c` | `000000ff` | `andi`：`0xFFFFFEFF & 0x0ff` |
| `0x40` | `00000037` | `or`：`51 | 5 = 55` |
| `0x44` | `fffffffb` | `or`：`51 | -7` |
| `0x48` | `00000335` | `ori`：`5 | 0x330` |
| `0x4c` | `ffffffff` | `ori`：`0 | -1` |
| `0x50` | `00000001` | `slt`：`-7 < 7` |
| `0x54` | `00000000` | `slt`：`7 < -7` |
| `0x58` | `00000001` | `slti`：`-7 < 0` |
| `0x5c` | `00000000` | `slti`：`1 < 0` |
| `0x60` | `fffffeff` | `lw`：从 `0x10` 读取 |
| `0x64` | `fffffffb` | `lw`：从 `0x18` 读取 |
| `0x68` | `00000001` | `bne`：跳转成立 |
| `0x6c` | `00000000` | `bne`：跳转不成立 |
| `0x70` | `0000010c` | `jal`：第一次链接地址 |
| `0x74` | `00000118` | `jal`：第二次链接地址 |

## 如何本地导出 DMEM

如果你想自己在本地查看 DMEM 内容，可以使用 Logisim Evolution 的命令行 `--save` 参数导出 RAM image。

前提：

- 你需要有 Logisim Evolution 命令行程序 `logisim-evolution`。
- `miniCPU.circ` 内已经提供了一个本地测试子电路 `testbench`。

在 `miniCPU.circ` 所在目录运行：

```bash
logisim-evolution --toplevel-circuit testbench --tty table --save dmem.img miniCPU.circ
```

导出的 `dmem.img` 格式类似：

```text
v3.0 hex words plain
00000029 ffffffff 00000400 00000000 ...
```

其中第一个 word 对应 DMEM 地址 `0x00`，第二个 word 对应 `0x04`，依次类推。你可以把前 30 个 word 和上面的期望 DMEM 表逐项比较。

注意：`--tty table` 只是让 Logisim 以无 GUI 方式运行电路；真正导出 DMEM 的是 `--save dmem.img`。
