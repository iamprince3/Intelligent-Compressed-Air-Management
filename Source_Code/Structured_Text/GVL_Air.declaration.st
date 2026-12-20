{attribute 'qualified_only'}
VAR_GLOBAL

    // Operating Parameters
    rPressureBar : REAL := 6.5;
    rPressureSP : REAL := 7.0;
    rAirDemand : REAL := 4.0;

    // Compressor Commands and Status
    aCmd : ARRAY[1..3] OF BOOL;
    aRunning : ARRAY[1..3] OF BOOL;
    aFault : ARRAY[1..3] OF BOOL;
    aSimFault : ARRAY[1..3] OF BOOL;

    // Compressor Performance
    aAirFlow : ARRAY[1..3] OF REAL;
    aPowerKW : ARRAY[1..3] OF REAL;
    aRuntimeHours : ARRAY[1..3] OF REAL;

    // Compressor Sequencing
    iLead : INT := 1;
    iLag : INT := 2;
    iStandby : INT := 3;
    iRunningCount : INT;

    // Total System Performance
    rTotalFlow : REAL;
    rTotalPowerKW : REAL;
    rEnergyKWh : REAL;

    // Alarm Status
    xLowPressure : BOOL;
    xHighPressure : BOOL;
    xCapacityShortage : BOOL;

END_VAR