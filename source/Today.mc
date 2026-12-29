import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Weather;

// Readings that change through the day. Each one is read fresh on every
// screen refresh, so the face always shows what the watch knows right now.
module Today {
    // Weather pictures
    const SUN = 0;
    const PARTLY = 1;
    const CLOUD = 2;
    const RAIN = 3;
    const STORM = 4;
    const SNOW = 5;
    const FOG = 6;
    const WIND = 7;

    // Garmin reports one of 54 conditions, numbered 0 to 53 (Weather.CONDITION_*).
    // This lists the picture for each, in that order.
    const PICTURES = [0, 1, 2, 3, 5, 7, 4, 5, 6, 6,
                      5, 3, 4, 3, 3, 3, 5, 5, 5, 5,
                      2, 5, 1, 0, 3, 3, 3, 3, 4, 6,
                      6, 3, 7, 6, 5, 6, 7, 6, 6, 6,
                      0, 4, 4, 5, 5, 3, 5, 5, 5, 5,
                      5, 5, 1, 2];

    function steps() {
        var info = ActivityMonitor.getInfo();
        return info == null ? null : info.steps;
    }

    // The daily step goal the watch has set for you
    function stepGoal() {
        var info = ActivityMonitor.getInfo();
        return info == null ? null : info.stepGoal;
    }

    // The live reading, or the newest saved one
    function heartRate() {
        var info = Activity.getActivityInfo();
        if (info != null && info.currentHeartRate != null) { return info.currentHeartRate; }
        var it = ActivityMonitor.getHeartRateHistory(1, true);
        var s = it == null ? null : it.next();
        if (s != null && s.heartRate != null && s.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) { return s.heartRate; }
        return null;
    }

    function battery() {
        return Math.round(System.getSystemStats().battery).toNumber();
    }

    // [temperature, chance of rain in percent or null, picture].
    // Null until the watch has received weather from the phone.
    function weather() {
        var w = Weather.getCurrentConditions();
        if (w == null || w.temperature == null) { return null; }
        var t = w.temperature.toFloat();
        if (System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE) { t = t * 9.0 / 5.0 + 32.0; }
        var kind = CLOUD;
        if (w.condition != null && w.condition >= 0 && w.condition < PICTURES.size()) { kind = PICTURES[w.condition]; }
        return [Math.round(t).toNumber(), w.precipitationChance, kind];
    }
}
