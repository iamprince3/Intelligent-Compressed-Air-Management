FUNCTION_BLOCK FB_VirtualCompressor
VAR_INPUT
    xCmd : BOOL;
    xSimFault : BOOL;
    xReset : BOOL;
    rRatedFlow : REAL := 3.0;
    rRatedPower : REAL := 22.0;
    rCycleSec : REAL := 0.1;
END_VAR

VAR_OUTPUT
    xRunning : BOOL;
    xFault : BOOL;
    rAirFlow : REAL;
    rPowerKW : REAL;
    rRuntimeHours : REAL;
END_VAR