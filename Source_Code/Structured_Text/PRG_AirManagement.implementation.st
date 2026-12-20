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
// 2. RUNTIME-BASED DUTY ROTATION
// =============================================

IF xEnable AND NOT xPrevEnable THEN

    FOR i := 1 TO 2 DO

        FOR j := i + 1 TO 3 DO

            IF GVL_Air.aRuntimeHours[aPriority[j]]
             < GVL_Air.aRuntimeHours[aPriority[i]] THEN

                iTemp := aPriority[i];
                aPriority[i] := aPriority[j];
                aPriority[j] := iTemp;

            END_IF;

        END_FOR;

    END_FOR;

END_IF;

xPrevEnable := xEnable;


// =============================================
// 3. HEALTHY COMPRESSOR SELECTION
// =============================================

GVL_Air.iLead := 0;
GVL_Air.iLag := 0;
GVL_Air.iStandby := 0;

iHealthy := 0;

FOR i := 1 TO 3 DO

    k := aPriority[i];

    IF NOT GVL_Air.aFault[k]
       AND NOT GVL_Air.aSimFault[k] THEN

        iHealthy := iHealthy + 1;

        CASE iHealthy OF

            1:
                GVL_Air.iLead := k;

            2:
                GVL_Air.iLag := k;

            3:
                GVL_Air.iStandby := k;

        END_CASE;

    END_IF;

END_FOR;


// =============================================
// 4. PRESSURE-BASED LEAD-LAG CONTROL
// =============================================

IF NOT xEnable THEN

    xLeadDemand := FALSE;
    xLagDemand := FALSE;

ELSE

    // Lead compressor hysteresis
    IF GVL_Air.rPressureBar <= rSetpoint - 0.2 THEN

        xLeadDemand := TRUE;

    ELSIF GVL_Air.rPressureBar >= rSetpoint + 0.4 THEN

        xLeadDemand := FALSE;

    END_IF;

    // Lag compressor hysteresis
    IF GVL_Air.rPressureBar <= rSetpoint - 0.5 THEN

        xLagDemand := TRUE;

    ELSIF GVL_Air.rPressureBar >= rSetpoint + 0.1 THEN

        xLagDemand := FALSE;

    END_IF;

END_IF;


// =============================================
// 5. GENERATE COMPRESSOR COMMANDS
// =============================================

FOR i := 1 TO 3 DO

    GVL_Air.aCmd[i] := FALSE;

END_FOR;

IF xEnable THEN

    IF GVL_Air.iLead > 0 THEN

        GVL_Air.aCmd[GVL_Air.iLead] :=
            xLeadDemand;

    END_IF;

    IF GVL_Air.iLag > 0 THEN

        GVL_Air.aCmd[GVL_Air.iLag] :=
            xLeadDemand AND xLagDemand;

    END_IF;

END_IF;


// =============================================
// 6. EXECUTE THREE COMPRESSOR INSTANCES
// =============================================

GVL_Air.rTotalFlow := 0.0;
GVL_Air.rTotalPowerKW := 0.0;
GVL_Air.iRunningCount := 0;

FOR i := 1 TO 3 DO

    aCompressor[i](

        xCmd := GVL_Air.aCmd[i],
        xSimFault := GVL_Air.aSimFault[i],
        xReset := GVL_Line.xReset,
        rRatedFlow := rRatedFlow,
        rRatedPower := rRatedPower,
        rCycleSec := rCycleSec

    );

    GVL_Air.aRunning[i] :=
        aCompressor[i].xRunning;

    GVL_Air.aFault[i] :=
        aCompressor[i].xFault;

    GVL_Air.aAirFlow[i] :=
        aCompressor[i].rAirFlow;

    GVL_Air.aPowerKW[i] :=
        aCompressor[i].rPowerKW;

    GVL_Air.aRuntimeHours[i] :=
        aCompressor[i].rRuntimeHours;

    GVL_Air.rTotalFlow :=
        GVL_Air.rTotalFlow + GVL_Air.aAirFlow[i];

    GVL_Air.rTotalPowerKW :=
        GVL_Air.rTotalPowerKW
        + GVL_Air.aPowerKW[i];

    IF GVL_Air.aRunning[i] THEN

        GVL_Air.iRunningCount :=
            GVL_Air.iRunningCount + 1;

    END_IF;

END_FOR;


// =============================================
// 7. VIRTUAL RECEIVER PRESSURE MODEL
// =============================================

IF xEnable THEN

    rEffectiveDemand := rDemand;

ELSE

    rEffectiveDemand := 0.0;

END_IF;

rNetFlow := GVL_Air.rTotalFlow
            - rEffectiveDemand;

GVL_Air.rPressureBar := LIMIT(

    0.0,

    GVL_Air.rPressureBar
    + (rNetFlow * rCycleSec)
    / (60.0 * rReceiverVolume),

    10.0

);


// =============================================
// 8. ENERGY CONSUMPTION
// =============================================

GVL_Air.rEnergyKWh :=
    GVL_Air.rEnergyKWh
    + (GVL_Air.rTotalPowerKW
    * rCycleSec / 3600.0);


// =============================================
// 9. ALARM CONDITIONS
// =============================================

rAvailableFlow :=
    INT_TO_REAL(MIN(iHealthy, 2)) * rRatedFlow;

GVL_Air.xLowPressure :=
    xEnable AND (GVL_Air.rPressureBar < 5.8);

GVL_Air.xHighPressure :=
    GVL_Air.rPressureBar > 7.8;

GVL_Air.xCapacityShortage :=
    xEnable AND (rDemand > rAvailableFlow);