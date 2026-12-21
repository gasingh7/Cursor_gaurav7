# Dual 2x1 Mux with Four Output Registers

Same coding style as the xor/or reference design (`top` / `top_RTL`, async `rst`, internal regs, `assign` to wire outputs).

| Resource | Count | Names |
|----------|-------|-------|
| Combinational | 2 | `u_mux0`, `u_mux1` |
| Registers | 4 | `reg_0`, `reg_1`, `reg_2`, `reg_3` |

```
  in_a --\                  +-------+
          >-- mux0 (sel0) -->| reg_0 |--> out_0
  in_b --/               +-->| reg_1 |--> out_1
                         |   +-------+
  in_c --\               |
          >-- mux1 (sel1) -->| reg_2 |--> out_2
  in_d --/               +-->| reg_3 |--> out_3
```

## Simulate

```bash
iverilog -o sim mux2x1.v top.v tb_top.v
vvp sim
```
