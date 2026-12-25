# Restore and integrity verification

The original native CODESYS file is included as [`Intelligent_Compressed_Air_Management.project`](../CODESYS_Project/Intelligent_Compressed_Air_Management.project). Download the repository (rather than only a screenshot or report) to restore it.

## Published file identity

- Native file size: 432,128 bytes
- SHA-256: `51564e3c9637ba94f461d3f7760c26b2624fcdc0c90a01980fdd4c00dafe6265`
- The [checksum manifest](../SHA256SUMS.txt) covers the native project, all original IEC 61131-3 source exports, all PDFs and visual/media evidence.

From a new checkout, verify all listed files in Windows PowerShell:

```powershell
Get-Content .\SHA256SUMS.txt | ForEach-Object {
    $entry = $_ -split '  ', 2
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $entry[1]).Hash.ToLowerInvariant() -ne $entry[0]) {
        throw "Checksum mismatch: $($entry[1])"
    }
}
"All listed file checksums matched"
```

## Restore instructions

1. Clone this repository or use GitHub **Code > Download ZIP**. Extract into a new working folder.
2. Install CODESYS V3.5 SP22 Patch 5 from the authorized vendor distribution. Install any device/visualization libraries requested by the project through the standard CODESYS package manager.
3. In CODESYS, open `CODESYS_Project/Intelligent_Compressed_Air_Management.project`. The source exports are inspectable artifacts, not an independent complete build.
4. Build and use isolated **Simulation** mode. Do not select a physical target controller or connect to plant equipment.
5. Open the native visualization and refer to the [acceptance record](../Testing/Acceptance_Test_Results.md) for recorded outcomes and untested cases.

## Evidence verified during the repository audit

- Native file bytes match the original publication's recorded SHA-256 and the original saved release manifest.
- The original 9-page technical report is byte-identical to the saved local PDF and opens.
- Twelve original Structured Text files and one PLCopen Ladder XML export are present; the XML parses.
- All three genuine HMI WebP captures decode: the two-compressor run, global fault, and recovery.

All relative Markdown references were checked for existence. No new CODESYS runtime test was performed during this repository update.

## Limitations

The 432,128-byte published native binary is the saved evidence-matched release. A later local working file has a different checksum; it is an unverified revision and has **not** replaced this verified release. This publication audit did not execute a new CODESYS build/runtime or verify individual failover, duty rotation, shortage, WebVisu, or sampled traces. No separate `.projectarchive` was located.

See [licensing scope](../LICENSE-SCOPE.md) and the [MIT license](../LICENSE). A software simulation is not industrial commissioning or safety validation.
