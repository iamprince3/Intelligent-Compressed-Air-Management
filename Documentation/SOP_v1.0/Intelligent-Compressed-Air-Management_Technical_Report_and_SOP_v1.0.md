# Intelligent Compressed Air Management
**Technical Report & SOP — v1.0**
Prince Kumar, Sandip University, Nashik. 27 December 2026.
Source revision: `689b006b272c3359be6f568227d0af083ec1863e`
> **Safety:** software-only isolated simulation; no physical PLC or certified protection.

## 1. Cover and metadata
[Intelligent-Compressed-Air-Management](https://github.com/iamprince3/Intelligent-Compressed-Air-Management) | [LinkedIn](https://www.linkedin.com/in/prince-kumar782/)

## 2. Executive summary
Meet variable simulated air demand while minimizing simultaneous compressor operation and providing transparent pressure and energy status.
Lead–lag–standby control uses duty sorting on master-enable rising edge, pressure hysteresis, a receiver balance and reusable virtual compressor blocks.
| Metric | Recorded evidence |
|---|---|
| Historical clean build | 0 errors / 0 warnings captured |
| Normal run | C1/C2 on, 6.0 m³/min, 44 kW, 6.60 bar |
| Global fault | State 90; code 2; all units off |
| Recovery | State 40; code 0; C3 on, 3.0 m³/min, 22 kW |

## 3. PC prerequisites
CODESYS V3.5 SP22 Patch 5; matching Windows simulator device and Visualization; nominal 100 ms model step
CODESYS_Project/Intelligent_Compressed_Air_Management.project; original native project and restore checksums included.
No physical GSD/EDS or IP mapping; isolated virtual target.

## 4. System architecture and modeled BOM
```text
CODESYS Development System ↔ isolated local simulation target
Native program ↔ native HMI / modeled I/O
Physical partner addresses and plant IPs: not applicable.
```
| Component | Specification | Qty |
|---|---|---|
| Virtual compressors | 3.0 m³/min, 22 kW per running unit | 3 |
| Virtual receiver | 2.0 m³, normalized model | 1 |
| Pressure setpoint | 7.0 bar default (synthetic) | 1 |
| Native visualization | VISU_Main; inherited TRACE_System | 1 |

## 5. I/O and tags
Actual selected symbolic variables; no physical addresses.
| Address | Tag | Type | Initial value |
|---|---|---|---|
| Symbolic | GVL_Line.xStart | BOOL | FALSE |
| Symbolic | GVL_Line.xStop | BOOL | FALSE |
| Symbolic | GVL_Line.xReset | BOOL | FALSE |
| Symbolic | GVL_Line.xEStopSim | BOOL | FALSE |
| Symbolic | GVL_Line.xAutoMode | BOOL | TRUE |
| Symbolic | GVL_Line.xSimFault | BOOL | FALSE |
| Symbolic | GVL_Line.xPermit | BOOL | FALSE |
| Symbolic | GVL_Line.iFaultCode | INT | 0 |
| Symbolic | GVL_Line.iState | INT | 0 |
| Symbolic | GVL_Line.xAckAlarm | BOOL | FALSE |
| Symbolic | GVL_Air.rPressureBar | REAL | 6.5 |
| Symbolic | GVL_Air.rPressureSP | REAL | 7.0 |
| Symbolic | GVL_Air.rAirDemand | REAL | 4.0 |
| Symbolic | GVL_Air.aCmd | ARRAY[1..3] OF BOOL | Not specified |
| Symbolic | GVL_Air.aRunning | ARRAY[1..3] OF BOOL | Not specified |
| Symbolic | GVL_Air.aFault | ARRAY[1..3] OF BOOL | Not specified |
| Symbolic | GVL_Air.aSimFault | ARRAY[1..3] OF BOOL | Not specified |
| Symbolic | GVL_Air.aAirFlow | ARRAY[1..3] OF REAL | Not specified |
| Symbolic | GVL_Air.aPowerKW | ARRAY[1..3] OF REAL | Not specified |
| Symbolic | GVL_Air.aRuntimeHours | ARRAY[1..3] OF REAL | Not specified |
| Symbolic | GVL_Air.iLead | INT | 1 |
| Symbolic | GVL_Air.iLag | INT | 2 |
| Symbolic | GVL_Air.iStandby | INT | 3 |
| Symbolic | GVL_Air.iRunningCount | INT | Not specified |
| Symbolic | GVL_Air.rTotalFlow | REAL | Not specified |
| Symbolic | GVL_Air.rTotalPowerKW | REAL | Not specified |
| Symbolic | GVL_Air.rEnergyKWh | REAL | Not specified |
| Symbolic | GVL_Air.xLowPressure | BOOL | Not specified |
| Symbolic | GVL_Air.xHighPressure | BOOL | Not specified |
| Symbolic | GVL_Air.xCapacityShortage | BOOL | Not specified |

## 6. Control philosophy
- Automatic master enable orders healthy duty units by runtime on rising edge.
- Individual fault exclusion intended; isolated failover not independently tested.
- Global stop/fault inhibits commands; recovery after reset. Maintenance mode not independently established.
```mermaid
flowchart TD
  S1["Master start and valid permit"] --> S2
  S2["Sort duty priority on rising edge"] --> S3
  S3["Lead ON ≤ 6.8 bar / OFF ≥ 7.4 bar"] --> S4
  S4["Lag ON ≤ 6.5 bar / OFF ≥ 7.1 bar"] --> S5
  S5["Receiver balance and energy update"] --> S6
  S6["Fault latch disables commands; qualified recovery"]
```
Normalized receiver update P(k+1) = clamp[P(k) + (Q_supply − Q_demand) Δt / (60 V), 0, 10], with implicit 1-bar reference. Energy E(k+1) = E(k) + P_total Δt / 3600. At 4 m³/min demand, two units supply 6 m³/min, drawing 44 kW.

## 7. PLC program structure
- PLC_PRG / PRG_Permissive; FB_StartStop and FB_FaultLatch.
- PRG_AirManagement structured text: healthy-unit ordering, pressure hysteresis and balance.
- 3 x FB_VirtualCompressor, GVL_Line and GVL_Air; VISU_Main, native alarm table, TRACE_System.

## 8. Key logic
Actual excerpt:
```text
// =============================================
// 1. MASTER SYSTEM ENABLE
// =============================================

xEnable := GVL_Line.xRunning
           AND GVL_Line.xPermit
           AND NOT GVL_Line.xFault
           AND NOT GVL_Line.xEStopSim;

rDemand := LIMIT(0.0, GVL_Air.rAirDemand, 9.0);

rSetpoint := LIMIT(5.0, GVL_Air.rPressureSP, 7.5);


// =============================================
```
[Original source](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Source_Code/Structured_Text/PRG_AirManagement.implementation.st)

## 9. Safety and alarms
| Code | Trigger | Response | Recovery |
|---|---|---|---|
| 2 | Captured global system fault | Modeled all units off; state 90 | Clear cause, qualified reset; confirm stopped |
| xLowPressure | Pressure below source criterion | Check demand and available units | Restore healthy pressure; verify flag |
| xHighPressure | Pressure above source criterion | Check modeled supply/hysteresis | Restore valid demand/pressure |
| xCapacityShortage | Available modeled supply insufficient | Check demand and fault status | Reduce synthetic demand or restore healthy units |

## 10. New PC execution SOP
1. Open original .project in a separate working copy; install required IDE packages.
2. Build; select Online > Simulation and verify local simulation before login.
3. Open VISU_Main; start at 7.0 bar SP and 4.0 m³/min synthetic demand.
4. Compare historical two-unit status, global system-fault zero outputs and recovery.
5. Record isolated failover separately if tested; stop and log out.

## 11. Troubleshooting
| Issue | Handling |
|---|---|
| Pressure does not track exactly | Receiver model is normalized, not calibrated gas model; check hysteresis and demand. |
| Unexpected unit selected | Duty sort happens at master-enable rising edge, not continuously. |
| Missing process/energy Trace | Separate TRACE_AirProcess and TRACE_AirEnergy are proposed only, not in saved project. |

## 12. HMI evidence and conclusion
No physical compressor or safety system; individual failover, duty rotation, shortage and advanced alarm transitions remain untested in supplied acceptance. No calibrated thermodynamic model.

### Functional test evidence
Complete supplied acceptance table; open tests and limited observations retained.
| Test | Expected | Observed | Status |
|---|---|---|---|
| Native build | Scenario named in source record | CODESYS V3.5 SP22 Patch 5 shows 0 errors, 0 warnings | Observed |
| Normal run | Scenario named in source record | State 40; C1/C2 running; setpoint 7.0 bar, observed 6.60 bar; 6.0 m³/min; 44 kW | Observed |
| Global injected fault | Scenario named in source record | State 90, code 2, native alarm, zero running units, zero flow and kW | Observed |
| Recovery | Scenario named in source record | State 40, code 0, C3 active, 3.0 m³/min, 22 kW | Observed snapshot |
| Individual fault failover | Scenario named in source record | Record an isolated unit fault while master stays enabled and check replacement behavior | Open |
| Capacity shortage | Scenario named in source record | Raise demand over available modeled capacity; verify alarm and pressure trend | Open |
| Runtime duty rotation | Scenario named in source record | Start with unequal runtimes; compare ordering on the next enable | Open |
| Diagnostic traces | Scenario named in source record | Configuration/design is not a sampled trace; record pressure, commands, flow and energy | Open |
[Full source](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Testing/Acceptance_Test_Results.md)
![Actual native HMI; C1/C2 running](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/raw/main/Screenshots/01-two-compressors-running.webp)
Actual native HMI; C1/C2 running — [source](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Screenshots/01-two-compressors-running.webp)
![Actual global fault HMI](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/raw/main/Screenshots/02-global-fault.webp)
Actual global fault HMI — [source](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Screenshots/02-global-fault.webp)
![Actual recovery HMI](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/raw/main/Screenshots/03-recovery-compressor-3.webp)
Actual recovery HMI — [source](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Screenshots/03-recovery-compressor-3.webp)

### Engineering source documents
- [Documentation/Intelligent_Compressed_Air_Management_Technical_Report.pdf](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Documentation/Intelligent_Compressed_Air_Management_Technical_Report.pdf)
- [Documentation/Source_Manifest.md](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Documentation/Source_Manifest.md)
- [Documentation/Restore_Verification.md](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Documentation/Restore_Verification.md)
- [Testing/Acceptance_Test_Results.md](https://github.com/iamprince3/Intelligent-Compressed-Air-Management/blob/main/Testing/Acceptance_Test_Results.md)
