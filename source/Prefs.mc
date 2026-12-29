import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Everything the owner can change on the watch. Each setting is a whole number.
module Prefs {
    const MODE = 0;          // 0 ramp plan, 1 the same goals every week
    const WEEK_NOW = 1;      // which plan week this is
    const WEEKS = 2;         // plan length
    const DELOAD_EVERY = 3;  // 0 for no deload weeks
    const DELOAD_PCT = 4;
    const RIDE_START = 5;    // miles or kilometers, following the watch
    const RIDE_PEAK = 6;     // also the ride goal when the goals are fixed
    const SWIM_START = 7;    // yards or meters, following SWIM_UNIT
    const SWIM_PEAK = 8;     // also the swim goal when the goals are fixed
    const LIFTS = 9;
    const SWIM_UNIT = 10;    // 0 yards, 1 meters
    const RIDE_SOURCE = 11;  // 0 Garmin's weekly total, 1 this watch only
    const COUNT = 12;

    const KEYS = ["mode", "weekNow", "weeks", "deloadEvery", "deloadPct", "rideStart", "ridePeak",
                  "swimStart", "swimPeak", "lifts", "swimUnit", "rideSource"];
    const TITLES = ["Goals", "This week is", "Plan length", "Deload", "Deload size", "Ride start", "Ride peak",
                    "Swim start", "Swim peak", "Lifts a week", "Swim units", "Ride data"];
    const DEFAULTS = [0, 1, 10, 4, 65, 40, 100, 3000, 6000, 3, 0, 0];

    function metric() {
        return System.getDeviceSettings().distanceUnits == System.UNIT_METRIC;
    }

    // True when the goals stay the same every week
    function fixed() {
        return get(MODE) == 1;
    }

    function get(which) {
        if (which == WEEK_NOW) { return Plan.weekNumber(); }
        var v = Application.Storage.getValue(KEYS[which]);
        if (v == null) {
            if (which == SWIM_UNIT) { return metric() ? 1 : 0; }
            return DEFAULTS[which];
        }
        return v;
    }

    function set(which, v) {
        if (which == WEEK_NOW) {
            Plan.setWeekNumber(v);
            return;
        }
        Application.Storage.setValue(KEYS[which], v);
    }

    // With fixed goals the ramp's own settings are hidden
    function shown(which) {
        if (!fixed()) { return true; }
        return which != WEEK_NOW && which != WEEKS && which != DELOAD_EVERY && which != DELOAD_PCT
            && which != RIDE_START && which != SWIM_START;
    }

    function title(which) {
        if (fixed() && which == RIDE_PEAK) { return "Ride goal"; }
        if (fixed() && which == SWIM_PEAK) { return "Swim goal"; }
        return TITLES[which];
    }

    // The values offered for a setting
    function choices(which) {
        var list = [];
        if (which == WEEK_NOW) {
            var n = get(WEEKS);
            for (var i = 1; i <= n; i++) { list.add(i); }
        } else if (which == WEEKS) {
            for (var i = 4; i <= 24; i++) { list.add(i); }
        } else if (which == DELOAD_EVERY) {
            list = [0, 3, 4, 5];
        } else if (which == DELOAD_PCT) {
            for (var i = 50; i <= 80; i += 5) { list.add(i); }
        } else if (which == RIDE_START || which == RIDE_PEAK) {
            for (var i = 0; i <= 300; i += 5) { list.add(i); }
        } else if (which == SWIM_START || which == SWIM_PEAK) {
            for (var i = 0; i <= 12000; i += 250) { list.add(i); }
        } else if (which == LIFTS) {
            for (var i = 0; i <= 7; i++) { list.add(i); }
        } else {
            list = [0, 1];
        }
        return list;
    }

    // How a value reads in the menu
    function label(which, v) {
        if (which == MODE) { return v == 0 ? "Ramp plan" : "Same every week"; }
        if (which == WEEK_NOW) {
            if (v < 1) { return "Not started"; }
            if (v > get(WEEKS)) { return "Finished"; }
            return "Week " + v.toString() + " of " + get(WEEKS).toString();
        }
        if (which == WEEKS) { return v.toString() + " weeks"; }
        if (which == DELOAD_EVERY) {
            if (v == 0) { return "Off"; }
            return "Every " + v.toString() + (v == 3 ? "rd" : "th") + " week";
        }
        if (which == DELOAD_PCT) { return v.toString() + "% of the week before"; }
        if (which == RIDE_START || which == RIDE_PEAK) { return v.toString() + (metric() ? " km" : " mi"); }
        if (which == SWIM_START || which == SWIM_PEAK) { return Draw.commas(v) + (get(SWIM_UNIT) == 0 ? " yd" : " m"); }
        if (which == LIFTS) { return v.toString(); }
        if (which == SWIM_UNIT) { return v == 0 ? "Yards" : "Meters"; }
        return v == 0 ? "Garmin weekly total" : "This watch only";
    }

    // Empty the list and write it again, so it always matches the settings
    function fillMenu(menu) {
        while (menu.getItem(0) != null) { menu.deleteItem(0); }
        for (var i = 0; i < COUNT; i++) {
            if (shown(i)) { menu.addItem(new WatchUi.MenuItem(title(i), label(i, get(i)), i, {})); }
        }
    }

    function buildMenu() {
        var menu = new WatchUi.Menu2({:title => "Ramp"});
        fillMenu(menu);
        return menu;
    }
}

// The settings list. Choosing a line opens that setting's choices.
class PrefsDelegate extends WatchUi.Menu2InputDelegate {
    var _menu;

    function initialize(menu) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function onSelect(item as MenuItem) as Void {
        var which = item.getId() as Number;
        var list = Prefs.choices(which);
        var current = Prefs.get(which);
        var focus = 0;
        var sub = new WatchUi.Menu2({:title => Prefs.title(which)});
        for (var i = 0; i < list.size(); i++) {
            sub.addItem(new WatchUi.MenuItem(Prefs.label(which, list[i]), null, list[i], {}));
            if (list[i] <= current) { focus = i; }
        }
        sub.setFocus(focus);
        WatchUi.pushView(sub, new ChoiceDelegate(which, _menu), WatchUi.SLIDE_LEFT);
    }
}

// One setting's choices. Choosing one saves it and goes back to the list.
class ChoiceDelegate extends WatchUi.Menu2InputDelegate {
    var _which;
    var _menu;

    function initialize(which, menu) {
        Menu2InputDelegate.initialize();
        _which = which;
        _menu = menu;
    }

    function onSelect(item as MenuItem) as Void {
        Prefs.set(_which, item.getId() as Number);
        // Rewrite the whole list: one choice can change or hide other lines
        Prefs.fillMenu(_menu);
        var at = _menu.findItemById(_which);
        if (at >= 0) { _menu.setFocus(at); }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        WatchUi.requestUpdate();
    }
}
