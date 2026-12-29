import Toybox.Activity;
import Toybox.Application;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.UserProfile;

// This week's totals.
// Swims, lifts, training time and sessions are added up from the workouts
// stored on this watch. Ride distance comes from Garmin's own weekly cycling
// total, which also counts rides recorded on a Garmin bike computer.
module Week {
    const MAX_AGE = 600;  // seconds before the workout history is read again
    const MIN_LIFT = 600; // a lift must last this many seconds to count

    var swimMeters = 0;
    var lifts = 0;
    var seconds = 0;
    var sessions = 0;
    var rideMeters = 0;   // rides recorded on this watch only
    var weekOf = 0;       // the week these totals belong to

    var _loaded = false;
    var _iter = null;
    var _readAt = 0;
    var _swim = 0;
    var _lifts = 0;
    var _secs = 0;
    var _count = 0;
    var _ride = 0;

    // Midnight at the start of this week, using the watch's first day of the week
    function start() {
        var today = Time.today();
        var dow = Time.Gregorian.info(today, Time.FORMAT_SHORT).day_of_week;
        var back = (dow - System.getDeviceSettings().firstDayOfWeek + 7) % 7;
        return today.value() - back * 86400;
    }

    // Read the history again once it is older than this many seconds
    function refreshIfOlder(age) {
        if (_iter == null && Time.now().value() - _readAt > age) { _readAt = 0; }
    }

    // Read some more of the workout history. Call once per screen refresh.
    // Reading is slow on the 970 (about 10 ms a record), so it is spread out:
    // "batch" is how many records to read this time.
    function step(batch) {
        var now = Time.now().value();
        var monday = start();
        if (!_loaded) {
            _loaded = true;
            var saved = Application.Storage.getValue("week");
            if (saved != null && saved[0] == monday) {
                weekOf = monday;
                swimMeters = saved[1];
                lifts = saved[2];
                seconds = saved[3];
                sessions = saved[4];
                rideMeters = saved[5];
            }
        }
        if (weekOf != monday) {
            // A new week has begun: start from zero and read again now
            weekOf = monday;
            swimMeters = 0;
            lifts = 0;
            seconds = 0;
            sessions = 0;
            rideMeters = 0;
            _iter = null;
            _readAt = 0;
        }
        if (_iter == null) {
            if (now - _readAt < MAX_AGE) { return; }
            _readAt = now;
            _swim = 0;
            _lifts = 0;
            _secs = 0;
            _count = 0;
            _ride = 0;
            _iter = UserProfile.getUserActivityHistory();
            if (_iter == null) { return; }
        }
        for (var i = 0; i < batch; i++) {
            var a = _iter.next();
            if (a == null) {
                finish();
                return;
            }
            add(a, now);
        }
    }

    function add(a, now) {
        if (a.startTime == null) { return; }
        var at = a.startTime.value();
        // Some firmware counts workout times from 1989 instead of 1970
        if (now - at > 315576000) { at += 631065600; }
        if (at < weekOf) { return; }
        var secs = a.duration == null ? 0 : a.duration.value();
        var dist = a.distance == null ? 0 : a.distance;
        _count += 1;
        _secs += secs;
        if (a.type == null) { return; }
        if (a.type == Activity.SPORT_SWIMMING) { _swim += dist; }
        if (a.type == Activity.SPORT_CYCLING) { _ride += dist; }
        // The watch files strength under "training", along with cardio and yoga
        if (a.type == Activity.SPORT_TRAINING && secs >= MIN_LIFT) { _lifts += 1; }
    }

    function finish() {
        _iter = null;
        swimMeters = _swim;
        lifts = _lifts;
        seconds = _secs;
        sessions = _count;
        rideMeters = _ride;
        Application.Storage.setValue("week", [weekOf, _swim, _lifts, _secs, _count, _ride]);
    }

    // Ride distance this week, in meters
    function ride() {
        if (Prefs.get(Prefs.RIDE_SOURCE) == 0) {
            try {
                var c = Complications.getComplication(new Complications.Id(Complications.COMPLICATION_TYPE_WEEKLY_BIKE_DISTANCE));
                if (c != null && c.value != null) { return c.value; }
            } catch (e) {
                // This watch has no weekly cycling total: fall back to its own history
            }
        }
        return rideMeters;
    }

    // Ride distance in whole miles or kilometers
    function rideShown() {
        var m = ride().toFloat();
        return Math.round(Prefs.metric() ? m / 1000.0 : m / 1609.344).toNumber();
    }

    // Swim distance in yards or meters, to the nearest 5
    function swimShown() {
        var v = swimMeters.toFloat();
        if (Prefs.get(Prefs.SWIM_UNIT) == 0) { v = v / 0.9144; }
        return Math.round(v / 5.0).toNumber() * 5;
    }
}
