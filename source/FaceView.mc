import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

// The face. The watch redraws it every second for about ten seconds after you
// raise your wrist, and once a minute the rest of the time. Every redraw reads
// steps, heart rate, battery, weather and ride distance fresh.
class FaceView extends WatchUi.WatchFace {
    const SPORT_COLORS = [0x3CC8F0, 0xFFA033, 0xC79BFF]; // swim, ride, lifts
    var _awake = true;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        Fonts.load();
    }

    // Coming back to the face, for example after saving a workout
    function onShow() as Void {
        Week.refreshIfOlder(0);
    }

    function onExitSleep() as Void {
        _awake = true;
        Week.refreshIfOlder(120);
        WatchUi.requestUpdate();
    }

    function onEnterSleep() as Void {
        _awake = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.clearClip();
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setAntiAlias(true);

        // Read more of the workout history: a little each second while awake,
        // a bigger piece on the once-a-minute refresh
        Week.step(_awake ? 25 : 60);

        var t = System.getClockTime();
        if (!_awake && System.getDeviceSettings().requiresBurnInProtection) {
            drawAlwaysOn(dc, t);
            return;
        }
        drawFace(dc, t);
    }

    function drawFace(dc, t) {
        var c = 227;

        // Battery, small, at the top
        var batt = Today.battery();
        var battText = batt.toString() + "%";
        var bx = c - (30 + dc.getTextWidthInPixels(battText, Fonts.f20)) / 2;
        Icons.battery(dc, bx + 12, 29, batt, 0xB9C1CC);
        Draw.text(dc, bx + 30, 29, Fonts.f20, battText, 0xB9C1CC, Draw.LEFT);

        // Date and time
        var d = Time.Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var date = d.day_of_week.toUpper() + " " + d.day.toString() + " " + d.month.toUpper();
        Draw.text(dc, c, 55, Fonts.f24, date, 0xC3CAD4, Draw.CENTER);
        Draw.text(dc, c, 112, Fonts.time, Draw.clock(t.hour * 60 + t.min), 0xFFFFFF, Draw.CENTER);

        // Steps and heart rate
        var steps = Today.steps();
        var stepText = steps == null ? "--" : Draw.commas(steps);
        var hr = Today.heartRate();
        var hrText = hr == null ? "--" : hr.toString();
        // Once the day's step goal is met, the count turns green and gains a check mark
        var stepGoal = Today.stepGoal();
        var stepsMet = steps != null && stepGoal != null && stepGoal > 0 && steps >= stepGoal;
        var stepWidth = dc.getTextWidthInPixels(stepText, Fonts.f30);
        if (stepsMet) { stepWidth += 22; }
        var sx = c - (38 + stepWidth + 26 + 34 + dc.getTextWidthInPixels(hrText, Fonts.f30)) / 2;
        Icons.shoe(dc, sx + 15, 175, 0x6BE38F);
        Draw.text(dc, sx + 38, 175, Fonts.f30, stepText, stepsMet ? 0x6BE38F : 0xFFFFFF, Draw.LEFT);
        if (stepsMet) { Icons.check(dc, sx + 38 + stepWidth - 8, 175, 0x6BE38F); }
        sx += 38 + stepWidth + 26;
        Icons.heart(dc, sx + 13, 175, 0xFF6B7A);
        Draw.text(dc, sx + 34, 175, Fonts.f30, hrText, 0xFFFFFF, Draw.LEFT);

        // A line, then "THIS WEEK" with training time and sessions
        dc.setColor(0x3A404A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(62, 200, 330, 2);
        var n = Week.sessions;
        var summary = Draw.hoursMinutes(Week.seconds) + " · " + n.toString() + (n == 1 ? " session" : " sessions");
        var labelWidth = dc.getTextWidthInPixels("THIS WEEK", Fonts.f20);
        var lx = c - (labelWidth + 10 + dc.getTextWidthInPixels(summary, Fonts.f28)) / 2;
        Draw.text(dc, lx, 225, Fonts.f20, "THIS WEEK", 0xAEB6C2, Draw.LEFT);
        Draw.text(dc, lx + labelWidth + 10, 222, Fonts.f28, summary, 0xFFFFFF, Draw.LEFT);

        // Swim, ride and lifts against this week's targets
        var week = Plan.weekNumber();
        row(dc, 263, 0, Week.swimShown(), Plan.swimTarget(week), Prefs.get(Prefs.SWIM_UNIT) == 0 ? " yd" : " m");
        row(dc, 303, 1, Week.rideShown(), Plan.rideTarget(week), Prefs.metric() ? " km" : " mi");
        row(dc, 343, 2, Week.lifts, Plan.liftTarget(week), "");

        // Weather: picture, temperature, chance of rain
        var w = Today.weather();
        if (w == null) {
            Draw.text(dc, c, 386, Fonts.f24, "NO WEATHER YET", 0x8E97A4, Draw.CENTER);
            return;
        }
        var temp = w[0].toString() + "°";
        var tempWidth = dc.getTextWidthInPixels(temp, Fonts.f30);
        var rain = w[1] == null ? null : w[1].toString() + "%";
        var rainWidth = rain == null ? 0 : 34 + dc.getTextWidthInPixels(rain, Fonts.f30);
        var wx = c - (40 + tempWidth + rainWidth) / 2;
        Icons.weather(dc, wx + 16, 385, w[2]);
        Draw.text(dc, wx + 40, 386, Fonts.f30, temp, 0xFFFFFF, Draw.LEFT);
        if (rain != null) {
            wx += 40 + tempWidth + 14;
            Icons.drop(dc, wx + 7, 386, 0x3CC8F0);
            Draw.text(dc, wx + 20, 386, Fonts.f30, rain, 0xFFFFFF, Draw.LEFT);
        }
    }

    // One sport: picture, progress bar, then "done / target unit"
    function row(dc, y, sport, done, target, unit) {
        var color = SPORT_COLORS[sport];
        if (sport == 0) {
            Icons.swim(dc, 74, y, color);
        } else if (sport == 1) {
            Icons.ride(dc, 74, y, color);
        } else {
            Icons.lift(dc, 74, y, color);
        }

        // Numbers sit against the right edge: target and unit in grey, the
        // amount done in white, or in the sport's color once the target is met
        var goal = "/ " + Draw.commas(target) + unit;
        var amount = Draw.commas(done);
        var met = target > 0 && done >= target;
        var amountRight = 390 - dc.getTextWidthInPixels(goal, Fonts.f24);
        Draw.text(dc, 395, y + 2, Fonts.f24, goal, 0xB9C1CC, Draw.RIGHT);
        Draw.text(dc, amountRight, y, Fonts.f30, amount, met ? color : 0xFFFFFF, Draw.RIGHT);

        // The bar fills the space between the picture and the numbers
        var left = 99;
        var width = amountRight - dc.getTextWidthInPixels(amount, Fonts.f30) - 10 - left;
        if (width > 133) { width = 133; }
        if (width < 40) { return; }
        if (sport == 2 && target > 0) {
            // One block per lift planned
            var gap = 6;
            var block = (width - gap * (target - 1)) / target;
            for (var i = 0; i < target; i++) {
                dc.setColor(i < done ? color : 0x2A2F37, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(left + i * (block + gap), y - 7, block, 14, 7);
            }
            return;
        }
        dc.setColor(0x2A2F37, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(left, y - 7, width, 14, 7);
        if (target > 0 && done > 0) {
            var fill = met ? width : width * done / target;
            if (fill < 14) { fill = 14; }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(left, y - 7, fill, 14, 7);
        }
    }

    // Always-on mode: thin, dim, and never in the same place two minutes
    // running, so no pixel stays lit. Keep it this sparse to protect the screen.
    function drawAlwaysOn(dc, t) {
        var c = 227;
        var dx = (t.min * 7) % 25 - 12;
        var dy = (t.min % 3) * 110 - 120;
        Draw.text(dc, c + dx, c + dy, Fonts.timeThin, Draw.clock(t.hour * 60 + t.min), 0x9A9A9A, Draw.CENTER);
        var d = Time.Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        Draw.text(dc, c + dx, c + dy + 60, Fonts.f24, d.day_of_week.toUpper() + " " + d.day.toString(), 0x707070, Draw.CENTER);
    }
}
