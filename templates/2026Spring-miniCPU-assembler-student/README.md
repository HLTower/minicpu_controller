# 2026Spring miniCPU 汇编器模板

请在 Gradescope 提交一个 Python 文件。文件名不限，但一次提交中必须恰好只有一个 `.py` 文件。

你的程序必须使用下面的文件输入/输出接口：

```bash
python3 your_file.py input.s output.txt
```

含义：

- 第一个命令行参数 `input.s` 是输入汇编文件路径。
- 第二个命令行参数 `output.txt` 是输出机器码文件路径。
- 你的程序必须从 `input.s` 读取汇编，不能从标准输入读取。
- 你的程序必须把结果写入 `output.txt`，不能只打印到标准输出。

## 评测方案

本作业共 20 分，使用 Gradescope 自动评测 Python 汇编器的正确性。

- 第一组测试，5 分，考察算术指令。
- 第二组测试，5 分，考察访存指令，重点是地址偏移。
- 第三组测试，5 分，考察跳转指令，重点是标签处理。
- 第四组测试，5 分，使用标准测试汇编，考察注释处理。

没有 hidden tests。下面列出的 4 组测试就是评测使用的测试。

注释、标签、逗号分割是必须支持的。例如：

```asm
loop:
  addi x5, x5, 1    # update counter
  bne x5, x6, loop
```

## 输出格式

每条指令输出一行 32-bit 机器码：

```text
00000093
00108113
```

要求：

- 每行恰好 8 个十六进制字符。
- 使用小写字母 `a` 到 `f`。
- 不要输出 `0x` 前缀。
- 不要输出额外提示文字。
- 输入中的空行和 `#` 后面的注释应忽略。

如果某一组输出不匹配，Gradescope 会显示不匹配行的 `expected` 和 `actual`。如果匹配，则只显示匹配成功。

## 需要支持的内容

主要需要支持 13 条 miniCPU 指令：

```text
add addi sub and andi or ori slt slti lw sw bne jal
```

测试中还会用到：

- label，例如 `loop:`
- 逗号分割的操作数，例如 `add x5, x6, x7`
- 十进制立即数，例如 `-4`
- 十六进制立即数，例如 `0x400`
- 寄存器统一使用 `x0` 到 `x31`，测试不使用别名
- `.word 0x00100073`，作为 halt 标记直接输出该 32-bit 常量

## `.word 0x00100073` 示例

`.word` 表示把后面的 32-bit 常量原样输出为一条机器码。`0x00100073` 是本课程测试中使用的特殊 halt 标记。

示例 1：

```asm
  .word 0x00100073
```

输出：

```text
00100073
```

示例 2：

```asm
_start:
  addi x5, x0, 1
  .word 0x00100073
```

输出：

```text
00100293
00100073
```

示例 3：

```asm
_start:
  addi x5, x0, 1
halt:
  .word 0x00100073    # halt marker
```

输出：

```text
00100293
00100073
```

## 评测题目和答案

### 第一组：`01_arithmetic.s`

输入：

```asm
_start:
  addi x5, x0, 1
  addi x6, x5, 0x400
  add x7, x5, x6
  sub x9, x6, x5
  and x18, x6, x7
  andi x19, x18, 0x0ff
  or x20, x19, x5
  ori x21, x0, -1
  slt x22, x5, x6
  slti x23, x5, -1
```

输出：

```text
00100293
40028313
006283b3
405304b3
00737933
0ff97993
0059ea33
fff06a93
0062ab33
fff2ab93
```

### 第二组：`02_memory_offset.s`

输入：

```asm
_start:
  addi x8, x0, 0
  addi x5, x0, 17
  addi x6, x0, -5
  sw x5, 0(x8)
  sw x6, 12(x8)
  lw x7, 0(x8)
  lw x9, 12(x8)
  sw x7, 16(x8)
  sw x9, 20(x8)
```

输出：

```text
00000413
01100293
ffb00313
00542023
00642623
00042383
00c42483
00742823
00942a23
```

### 第三组：`03_jump_label.s`

输入：

```asm
_start:
  addi x5, x0, 5
  addi x6, x0, 7
  bne x5, x6, not_equal
  addi x7, x0, -1
not_equal:
  jal x1, done
  addi x7, x0, -2
done:
  addi x7, x0, 3
```

输出：

```text
00500293
00700313
00629463
fff00393
008000ef
ffe00393
00300393
```

### 第四组：`04_standard_comments.s`

输入：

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

输出：

```text
00000d93
03300913
00500993
00100493
00700a13
ff900a93
eff00b13
ff690293
005da023
fff00293
005da223
40000293
005da423
007a8293
005da623
016da823
01100293
005daa23
ffb00293
005dac23
12300293
005dae23
013902b3
025da023
014a82b3
025da223
413902b3
025da423
414a82b3
025da623
013972b3
025da823
012b72b3
025daa23
00397293
025dac23
0ffb7293
025dae23
013962b3
045da023
015962b3
045da223
3309e293
045da423
fff06293
045da623
014aa2b3
045da823
015a22b3
045daa23
000aa293
045dac23
0004a293
045dae23
010da283
065da023
018da283
065da223
00100293
014a9463
00000293
065da423
00100293
014a1463
00000293
065da623
008002ef
fff00313
065da823
008002ef
ffe00313
065daa23
00100073
```
