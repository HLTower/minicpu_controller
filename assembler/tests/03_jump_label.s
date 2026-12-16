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
