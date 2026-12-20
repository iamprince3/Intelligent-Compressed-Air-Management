# Acceptance test record · Day 02
These are genuine saved results, not a claim of new runtime execution.

| Scenario | Evidence and outcome | Status |
| --- | --- | --- |
| Native build | CODESYS V3.5 SP22 Patch 5 shows 0 errors, 0 warnings | Observed |
| Normal run | State 40; C1/C2 running; setpoint 7.0 bar, observed 6.60 bar; 6.0 m³/min; 44 kW | Observed |
| Global injected fault | State 90, code 2, native alarm, zero running units, zero flow and kW | Observed |
| Recovery | State 40, code 0, C3 active, 3.0 m³/min, 22 kW | Observed snapshot |
| Individual fault failover | Record an isolated unit fault while master stays enabled and check replacement behavior | Open |
| Capacity shortage | Raise demand over available modeled capacity; verify alarm and pressure trend | Open |
| Runtime duty rotation | Start with unequal runtimes; compare ordering on the next enable | Open |
| Diagnostic traces | Configuration/design is not a sampled trace; record pressure, commands, flow and energy | Open |

See the [technical report](../Documentation/Intelligent_Compressed_Air_Management_Technical_Report.pdf) and [running screenshot](../Screenshots/01-two-compressors-running.webp).
