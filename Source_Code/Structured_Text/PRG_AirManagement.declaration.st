PROGRAM PRG_AirManagement
VAR

    // Reusable compressor instances
    aCompressor : ARRAY[1..3] OF FB_VirtualCompressor;

    // Loop variables
    i : INT;
    j : INT;
    k : INT;
    iTemp : INT;
    iHealthy : INT;

    // Compressor duty priority
    aPriority : ARRAY[1..3] OF INT := [1, 2, 3];

    // System control
    xEnable : BOOL;
    xPrevEnable : BOOL;
    xLeadDemand : BOOL;
    xLagDemand : BOOL;

    // Simulation parameters
    rCycleSec : REAL := 0.1;
    rReceiverVolume : REAL := 2.0;
    rRatedFlow : REAL := 3.0;
    rRatedPower : REAL := 22.0;

    // Internal calculations
    rDemand : REAL;
    rSetpoint : REAL;
    rEffectiveDemand : REAL;
    rAvailableFlow : REAL;
    rNetFlow : REAL;

END_VAR