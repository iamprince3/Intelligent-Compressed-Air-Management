# Intelligent Compressed Air Management System
**Day 02 · CODESYS PLC and HMI simulation**

How should three compressors share a variable demand without running all three at once? This project uses a lead–lag–standby controller, pressure hysteresis and runtime-based duty selection to manage a virtual air receiver. Its objectives are to maintain a pressure band, make input power and energy visible, and provide diagnosable shutdown and recovery. No physical compressor, safety system or external SCADA service was connected.

[Original technical report (9 pages)](Documentation/Intelligent_Compressed_Air_Management_Technical_Report.pdf) · [Acceptance results](Testing/Acceptance_Test_Results.md) · [Native CODESYS project](CODESYS_Project/Intelligent_Compressed_Air_Management.project)

![Native HMI with C1 and C2 running, 6.0 m³/min supply and 44 kW](Screenshots/01-two-compressors-running.webp)

[Browse original Structured Text exports](Source_Code/Structured_Text) · [Source and restore manifest](Documentation/Source_Manifest.md)

## Architecture
```mermaid
flowchart LR
  H["Native HMI: VISU_Main"] --> M["Master start/stop, permissives, fault latch"]
  M --> C["PRG_AirManagement: duty selection and hysteresis"]
  C --> F["3 × FB_VirtualCompressor"]
  F --> R["Virtual receiver and energy calculation"]
  R --> C
  R --> H
  M --> A["Native alarms and diagnostics"]
  A --> H
```

| Native object | Role |
| --- | --- |
| PLC_PRG / MainTask | Cyclic program execution; model uses a nominal 100 ms step |
| FB_StartStop, FB_FaultLatch, PRG_Permissive | Reused master command, fault and permissive logic |
| GVL_Line / GVL_Air | Master run/permit/fault tags; demand, setpoint, commands, runtimes, pressure, power and energy |
| PRG_AirManagement | Healthy-unit selection, pressure hysteresis, receiver balance and energy |
| FB_VirtualCompressor | Reusable simulated unit; one instance per compressor |
| VISU_Main and native alarms | Operator commands, status cards, process values and alarm table |

The duty-priority list is sorted by runtime on the master-enable rising edge, not continuously. At a 7.0 bar setpoint, lead turns on at or below 6.8 bar and off at or above 7.4 bar; lag turns on at or below 6.5 bar and off at or above 7.1 bar. Between thresholds each latch holds. At most two units are commanded. The individual fault path is intended to reject a faulted unit; the recorded recovery is **not** an isolated automatic failover test.

## Receiver and energy model

Each running virtual unit supplies 3.0 m³/min and draws a modeled 22 kW. The normalized-flow receiver model uses a volume of 2.0 m³.

- Receiver update: **Pₖ₊₁ = clamp(Pₖ + (Q_supply − Q_demand) × Δt / (60 × V), 0, 10)**. This model uses an implicit 1-bar reference scale; it is not a calibrated gas model or a protective limit.
- Energy update: **Eₖ₊₁ = Eₖ + P_total × Δt / 3600**, with power in kW and time in seconds.
- At 4.0 m³/min demand, two units supply 6.0 m³/min for a modeled net 2.0 m³/min and 44 kW input. The setpoint is not a claim of exact steady tracking.

## Recorded results

| Check | Observed |
| --- | --- |
| Normal run | State 40, C1/C2 active, 6.0 m³/min, 44 kW, 6.60 bar at a 7.0 bar setpoint |
| Global shutdown | State 90, fault code 2, all units off, zero flow/power; native system-fault alarm visible |
| Recovery snapshot | State 40, fault code 0, C3 active, 3.0 m³/min and 22 kW |
| Build | Captured CODESYS status: 0 errors, 0 warnings |

[Global fault capture](Screenshots/02-global-fault.webp) · [Recovery capture](Screenshots/03-recovery-compressor-3.webp)

The native alarm table showed the system fault. The inspected project contains the inherited TRACE_System object; the separate TRACE_AirProcess and TRACE_AirEnergy objects are proposed in the report, not present in this saved project. Individual failover, capacity shortage, duty rotation, advanced alarm transitions and recorded process/energy traces are not acceptance-tested.

## Run locally

1. Install CODESYS V3.5 SP22 Patch 5 with the device and visualization packages requested by the project.
2. Clone or download this repository and open the original `.project` in CODESYS.
3. Build the application, select IDE **Simulation** mode, then log in to that simulation and run. Do not select or download to a physical controller.
4. Open `VISU_Main`. Test normal start, the global fault input, fault clearing and recovery; compare with the acceptance table.

## Applications and next steps

The sequencing pattern is relevant to utility air systems and other multi-unit services. A physical design would additionally require calibrated receiver dynamics, minimum run/off times, equipment-specific protection, a validated electrical load model and independent safety engineering. Next simulation checks: isolated failover, three-machine duty rotation, high-demand shortage and timed trace captures.

**Author:** Prince Kumar · B.Tech Electrical Engineering · Sandip University, Nashik, Maharashtra, India · Academic year 2026–2027.

## Restore integrity and licensing

- [Verified native restore instructions](Documentation/Restore_Verification.md)
- [SHA-256 file manifest](SHA256SUMS.txt)
- [MIT license](LICENSE) for original application software, subject to the [licensing scope](LICENSE-SCOPE.md).

The native project and evidence are preserved, not replaced by a reconstructed demo. Review the restore-verification notes for checks performed and remaining limits. The project is a virtual CODESYS simulation, not a commissioned or safety-certified industrial control system.

## Technical report and new-PC SOP (v1.0)

[Technical report & SOP (PDF)](Documentation/SOP_v1.0/Intelligent-Compressed-Air-Management_Technical_Report_and_SOP_v1.0.pdf) · [GitHub-readable SOP and Mermaid flowchart](Documentation/SOP_v1.0/Intelligent-Compressed-Air-Management_Technical_Report_and_SOP_v1.0.md) · [Supplement SHA-256 checksums](Documentation/SOP_v1.0/SHA256SUMS.txt).

The revised documentation uses recorded repository evidence, distinguishes historical and native/browser simulation results, and does not claim a fresh runtime or physical deployment. Existing engineering reports and restore artifacts remain unchanged.


## Professional engineering portfolio

- [Professional report (PDF)](Documentation/Professional_Portfolio/Professional_Report.pdf) — engineering problem, architecture, implementation, calculations, documented simulation and evidence.
- [Professional presentation (PowerPoint)](Documentation/Professional_Portfolio/Professional_Presentation.pptx) — editable slides with native fade transitions.
- [Professional portfolio SHA-256 checksums](Documentation/Professional_Portfolio/SHA256SUMS.txt).

The files reproduce recorded project evidence; conceptual figures and unverified cases remain explicitly distinguished. Original project source, historical technical reports and SOP remain unchanged.
