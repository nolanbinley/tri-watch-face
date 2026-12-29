import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Fonts are bitmap files in resources/fonts. Digits and capitals sit exactly
// mid-line in each, so TEXT_JUSTIFY_VCENTER centers them on the given y.
module Fonts {
    var time;     // Jost 500, 92 px: the time
    var timeThin; // Jost 300, 92 px: the always-on time
    var f40;      // Barlow Condensed 600: row numbers and weather
    var f32;      // date, steps, heart rate, training time, targets
    var f26;      // battery and "THIS WEEK"

    function load() {
        time = WatchUi.loadResource(Rez.Fonts.Time);
        timeThin = WatchUi.loadResource(Rez.Fonts.TimeThin);
        f40 = WatchUi.loadResource(Rez.Fonts.F40);
        f32 = WatchUi.loadResource(Rez.Fonts.F32);
        f26 = WatchUi.loadResource(Rez.Fonts.F26);
    }
}

module Draw {
    const CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
    const LEFT = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
    const RIGHT = Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER;

    function text(dc, x, y, font, str, color, just) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, str, just);
    }

    // 12345 -> "12,345"
    function commas(n) {
        if (n < 1000) { return n.toString(); }
        return (n / 1000).toString() + "," + (n % 1000).format("%03d");
    }

    // Short enough to sit beside the time: 9876 -> "9,876", 12345 -> "12.3k"
    function compact(n) {
        if (n < 10000) { return commas(n); }
        if (n >= 100000) { return (n / 1000).toString() + "k"; }
        return (n / 1000).toString() + "." + (n % 1000 / 100).toString() + "k";
    }

    // Minutes after midnight -> "4:58" or "16:58"
    function clock(minutes) {
        var h = minutes / 60;
        var m = minutes % 60;
        if (System.getDeviceSettings().is24Hour) {
            return h.format("%02d") + ":" + m.format("%02d");
        }
        h = h % 12;
        if (h == 0) { h = 12; }
        return h.toString() + ":" + m.format("%02d");
    }

    // Seconds -> "5h 40m", or "40m" under an hour
    function hoursMinutes(secs) {
        var h = secs / 3600;
        var m = (secs % 3600) / 60;
        if (h == 0) { return m.toString() + "m"; }
        return h.toString() + "h " + m.format("%02d") + "m";
    }
}
