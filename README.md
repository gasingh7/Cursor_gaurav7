# Dual 2x1 Mux with Four Output Registers

Two combinational `mux2x1` instances feed four always-enabled registers
(`reg_0`/`reg_1` from mux0, `reg_2`/`reg_3` from mux1). Active-high async `rst`.

| Resource | Count | Names |
|----------|-------|-------|
| Combinational | 2 | `u_mux0`, `u_mux1` |
| Registers | 4 | `reg_0`, `reg_1`, `reg_2`, `reg_3` |

## Simulate (RTL vs netlist compare TB)

```bash
# Without a real gate netlist, use the behavioral stub for module `top`:
iverilog -o sim mux2x1.v top.v top_netlist_stub.v top_tb.v
vvp sim

# With a real synthesized netlist, drop the stub and compile the netlist instead:
# iverilog -o sim mux2x1.v top.v <synth_netlist.v> top_tb.v
```
