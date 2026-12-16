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
