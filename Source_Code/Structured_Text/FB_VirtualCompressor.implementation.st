// Simulated compressor fault latch
IF xSimFault THEN
    xFault := TRUE;
ELSIF xReset THEN
    xFault := FALSE;
END_IF;

// Compressor operation
xRunning := xCmd AND NOT xFault;

// Performance calculation
IF xRunning THEN

    rAirFlow := rRatedFlow;
    rPowerKW := rRatedPower;

    rRuntimeHours := rRuntimeHours
                     + (rCycleSec / 3600.0);

ELSE

    rAirFlow := 0.0;
    rPowerKW := 0.0;

END_IF;