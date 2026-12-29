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
        var bx = c - (36 + dc.getTextWidthInPixels(battText, Fonts.f26)) / 2;
        Icons.battery(dc, bx + 15, 30, batt, 0xC3CAD4, 1.2);
        Draw.text(dc, bx + 36, 30, Fonts.f26, battText, 0xC3CAD4, Draw.LEFT);

        // Date
        var d = Time.Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var date = d.day_of_week.toUpper() + " " + d.day.toString() + " " + d.month.toUpper();
        Draw.text(dc, c, 66, Fonts.f32, date, 0xD5DAE2, Draw.CENTER);

        // The time, with steps over heart rate to its right. The pair is centered together.
        var clock = Draw.clock(t.hour * 60 + t.min);
        var steps = Today.steps();
        var stepText = steps == null ? "--" : Draw.compact(steps);
        var hr = Today.heartRate();
        var hrText = hr == null ? "--" : hr.toString();
        // Once the day's step goal is met, the count turns green
        var stepGoal = Today.stepGoal();
        var stepsMet = steps != null && stepGoal != null && stepGoal > 0 && steps >= stepGoal;
        var timeWidth = dc.getTextWidthInPixels(clock, Fonts.time);
        var sideWidth = dc.getTextWidthInPixels(stepText, Fonts.f32);
        var hrWidth = dc.getTextWidthInPixels(hrText, Fonts.f32);
        if (hrWidth > sideWidth) { sideWidth = hrWidth; }
        var tx = c - (timeWidth + 12 + 36 + sideWidth) / 2;
        Draw.text(dc, tx, 139, Fonts.time, clock, 0xFFFFFF, Draw.LEFT);
        var sx = tx + timeWidth + 12;
        Icons.shoe(dc, sx + 15, 122, 0x6BE38F, 1.2);
        Draw.text(dc, sx + 36, 122, Fonts.f32, stepText, stepsMet ? 0x6BE38F : 0xFFFFFF, Draw.LEFT);
        Icons.heart(dc, sx + 15, 157, 0xFF6B7A, 1.2);
        Draw.text(dc, sx + 36, 157, Fonts.f32, hrText, 0xFFFFFF, Draw.LEFT);

        // A line, then "THIS WEEK" with training time and sessions
        dc.setColor(0x3A404A, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(50, 186, 354, 2);
        var n = Week.sessions;
        var summary = Draw.hoursMinutes(Week.seconds) + " · " + n.toString() + (n == 1 ? " session" : " sessions");
        var labelWidth = dc.getTextWidthInPixels("THIS WEEK", Fonts.f26);
        var lx = c - (labelWidth + 10 + dc.getTextWidthInPixels(summary, Fonts.f32)) / 2;
        Draw.text(dc, lx, 213, Fonts.f26, "THIS WEEK", 0xB9C1CC, Draw.LEFT);
        Draw.text(dc, lx + labelWidth + 10, 211, Fonts.f32, summary, 0xFFFFFF, Draw.LEFT);

        // Swim, ride and lifts against this week's targets
        var week = Plan.weekNumber();
        row(dc, 253, 0, Week.swimShown(), Plan.swimTarget(week), Prefs.get(Prefs.SWIM_UNIT) == 0 ? " yd" : " m");
        row(dc, 298, 1, Week.rideShown(), Plan.rideTarget(week), Prefs.metric() ? " km" : " mi");
        row(dc, 343, 2, Week.lifts, Plan.liftTarget(week), "");

        // Weather: picture, temperature, chance of rain
        var w = Today.weather();
        if (w == null) {
            Draw.text(dc, c, 390, Fonts.f32, "NO WEATHER YET", 0x8E97A4, Draw.CENTER);
            return;
        }
        var temp = w[0].toString() + "°";
        var tempWidth = dc.getTextWidthInPixels(temp, Fonts.f40);
        var rain = w[1] == null ? null : w[1].toString() + "%";
        var rainWidth = rain == null ? 0 : 42 + dc.getTextWidthInPixels(rain, Fonts.f40);
        var wx = c - (48 + tempWidth + rainWidth) / 2;
        Icons.weather(dc, wx + 19, 390, w[2], 1.3);
        Draw.text(dc, wx + 48, 391, Fonts.f40, temp, 0xFFFFFF, Draw.LEFT);
        if (rain != null) {
            wx += 48 + tempWidth + 16;
            Icons.drop(dc, wx + 9, 391, 0x3CC8F0, 1.3);
            Draw.text(dc, wx + 26, 391, Fonts.f40, rain, 0xFFFFFF, Draw.LEFT);
        }
    }

    // One sport: picture, progress bar, then "done / target unit"
    function row(dc, y, sport, done, target, unit) {
        var color = SPORT_COLORS[sport];
        if (sport == 0) {
            Icons.swim(dc, 62, y, color, 1.3);
        } else if (sport == 1) {
            Icons.ride(dc, 62, y, color, 1.3);
        } else {
            Icons.lift(dc, 62, y, color, 1.3);
        }

        // Numbers sit against the right edge: target and unit in grey, the
        // amount done in white, or in the sport's color once the target is met
        var goal = "/ " + Draw.commas(target) + unit;
        var amount = Draw.commas(done);
        var met = target > 0 && done >= target;
        var amountRight = 400 - dc.getTextWidthInPixels(goal, Fonts.f32);
        Draw.text(dc, 406, y + 3, Fonts.f32, goal, 0xC3CAD4, Draw.RIGHT);
        Draw.text(dc, amountRight, y, Fonts.f40, amount, met ? color : 0xFFFFFF, Draw.RIGHT);

        // The bar fills the space between the picture and the numbers
        var left = 92;
        var width = amountRight - dc.getTextWidthInPixels(amount, Fonts.f40) - 12 - left;
        if (width > 150) { width = 150; }
        if (width < 40) { return; }
        if (sport == 2 && target > 0) {
            // One block per lift planned
            var gap = 7;
            var block = (width - gap * (target - 1)) / target;
            for (var i = 0; i < target; i++) {
                dc.setColor(i < done ? color : 0x2A2F37, Graphics.COLOR_TRANSPARENT);
                dc.fillRoundedRectangle(left + i * (block + gap), y - 9, block, 18, 9);
            }
            return;
        }
        dc.setColor(0x2A2F37, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(left, y - 9, width, 18, 9);
        if (target > 0 && done > 0) {
            var fill = met ? width : width * done / target;
            if (fill < 18) { fill = 18; }
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(left, y - 9, fill, 18, 9);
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
        Draw.text(dc, c + dx, c + dy + 60, Fonts.f26, d.day_of_week.toUpper() + " " + d.day.toString(), 0x707070, Draw.CENTER);
    }
}
