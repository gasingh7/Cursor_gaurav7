# Six 2x1 Mux with Twelve Output Registers

Six independent combinational `mux2x1` instances, each feeding two always-enabled
registers. Active-high async `rst`.

| Mux | Inputs | Select | Registers | Outputs |
|-----|--------|--------|-----------|---------|
| u_mux0 | in_a, in_b | sel0 | reg_0, reg_1 | out_0, out_1 |
| u_mux1 | in_c, in_d | sel1 | reg_2, reg_3 | out_2, out_3 |
| u_mux2 | in_e, in_f | sel2 | reg_4, reg_5 | out_4, out_5 |
| u_mux3 | in_g, in_h | sel3 | reg_6, reg_7 | out_6, out_7 |
| u_mux4 | in_i, in_j | sel4 | reg_8, reg_9 | out_8, out_9 |
| u_mux5 | in_k, in_l | sel5 | reg_10, reg_11 | out_10, out_11 |

## Simulate

```bash
iverilog -o sim mux2x1.v top.v top_netlist_stub.v top_tb.v
vvp sim
```
