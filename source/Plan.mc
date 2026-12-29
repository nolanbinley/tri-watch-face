import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;

// The ramp. Targets climb in a straight line from start to peak across the
// build weeks. Every Nth week is a deload: a share of the week before.
// Example: 40 to 100 over 10 weeks with every 4th week at 65% gives
// 40, 49, 57, 37, 66, 74, 83, 54, 91, 100.
module Plan {
    const WEEK = 604800; // seconds

    // When plan week 1 began. Set to this week the first time the face runs.
    function startTime() {
        var t = Application.Storage.getValue("planStart");
        if (t == null) {
            t = Week.start();
            Application.Storage.setValue("planStart", t);
        }
        return t;
    }

    // 1 in the first plan week. Below 1 before the plan, above its length after.
    function weekNumber() {
        var gap = Week.start() - startTime();
        if (gap >= 0) { return (gap + WEEK / 2) / WEEK + 1; }
        return 1 - (WEEK / 2 - gap) / WEEK;
    }

    function setWeekNumber(n) {
        Application.Storage.setValue("planStart", Week.start() - (n - 1) * WEEK);
    }

    function isDeload(week) {
        if (Prefs.fixed()) { return false; }
        var every = Prefs.get(Prefs.DELOAD_EVERY);
        return every > 0 && week >= 1 && week <= Prefs.get(Prefs.WEEKS) && week % every == 0;
    }

    // The target for a plan week, before rounding.
    // With fixed goals it is the same number every week.
    function level(week, first, peak) {
        if (Prefs.fixed()) { return peak.toFloat(); }
        var weeks = Prefs.get(Prefs.WEEKS);
        var every = Prefs.get(Prefs.DELOAD_EVERY);
        if (week < 1) { week = 1; }
        if (week > weeks) { return peak.toFloat(); }
        var deload = isDeload(week);
        // Build weeks in the whole plan, and build weeks up to this one
        var builds = weeks;
        var done = deload ? week - 1 : week;
        if (every > 0) {
            builds = weeks - weeks / every;
            done = done - done / every;
        }
        var climb = (peak - first).toFloat();
        if (builds > 1) { climb = climb * (done - 1) / (builds - 1); }
        var value = first + climb;
        if (deload) { value = value * Prefs.get(Prefs.DELOAD_PCT) / 100.0; }
        return value;
    }

    function rideTarget(week) {
        return Math.round(level(week, Prefs.get(Prefs.RIDE_START), Prefs.get(Prefs.RIDE_PEAK))).toNumber();
    }

    // Rounded to the nearest 50
    function swimTarget(week) {
        var v = level(week, Prefs.get(Prefs.SWIM_START), Prefs.get(Prefs.SWIM_PEAK));
        return Math.round(v / 50.0).toNumber() * 50;
    }

    // One fewer lift in a deload week
    function liftTarget(week) {
        var n = Prefs.get(Prefs.LIFTS);
        if (isDeload(week) && n > 1) { return n - 1; }
        return n;
    }
}
