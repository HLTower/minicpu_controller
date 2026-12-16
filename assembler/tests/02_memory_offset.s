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
