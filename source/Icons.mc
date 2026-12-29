import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Small pictures made from lines and shapes, each centered on (cx, cy).
// s is the size: 1 is about 24 px wide.
module Icons {
    // A line width that grows with the icon
    function pen(w, s) {
        return (w * s + 0.5).toNumber();
    }

    // Two waves
    function swim(dc, cx, cy, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen(3, s));
        for (var row = -1; row <= 1; row += 2) {
            var base = cy + row * 5 * s;
            var px = cx - 12 * s;
            var py = base;
            for (var i = 1; i <= 12; i++) {
                var nx = cx - 12 * s + i * 2 * s;
                var ny = base - 3.0 * s * Math.sin(i * Math.PI / 4.0);
                dc.drawLine(px, py, nx, ny);
                px = nx;
                py = ny;
            }
        }
    }

    // A bicycle
    function ride(dc, cx, cy, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen(2, s));
        dc.drawCircle(cx - 9 * s, cy + 5 * s, 5 * s);
        dc.drawCircle(cx + 9 * s, cy + 5 * s, 5 * s);
        dc.drawLine(cx - 9 * s, cy + 5 * s, cx - 4 * s, cy - 5 * s);
        dc.drawLine(cx - 4 * s, cy - 5 * s, cx + 5 * s, cy - 5 * s);
        dc.drawLine(cx + 5 * s, cy - 5 * s, cx + 9 * s, cy + 5 * s);
        dc.drawLine(cx - 9 * s, cy + 5 * s, cx + 1 * s, cy + 5 * s);
        dc.drawLine(cx + 1 * s, cy + 5 * s, cx + 5 * s, cy - 5 * s);
        dc.drawLine(cx - 4 * s, cy - 5 * s, cx + 1 * s, cy + 5 * s);
        dc.drawLine(cx - 4 * s, cy - 5 * s, cx - 4 * s, cy - 9 * s);
        dc.drawLine(cx - 7 * s, cy - 9 * s, cx - 1 * s, cy - 9 * s);
        dc.drawLine(cx + 5 * s, cy - 5 * s, cx + 4 * s, cy - 9 * s);
        dc.drawLine(cx + 4 * s, cy - 9 * s, cx + 8 * s, cy - 9 * s);
    }

    // A dumbbell
    function lift(dc, cx, cy, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen(3, s));
        dc.drawLine(cx - 8 * s, cy, cx + 8 * s, cy);
        dc.drawLine(cx - 8 * s, cy - 7 * s, cx - 8 * s, cy + 8 * s);
        dc.drawLine(cx + 8 * s, cy - 7 * s, cx + 8 * s, cy + 8 * s);
        dc.drawLine(cx - 12 * s, cy - 3 * s, cx - 12 * s, cy + 4 * s);
        dc.drawLine(cx + 12 * s, cy - 3 * s, cx + 12 * s, cy + 4 * s);
    }

    function heart(dc, cx, cy, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 5 * s, cy - 3 * s, 5.5 * s);
        dc.fillCircle(cx + 5 * s, cy - 3 * s, 5.5 * s);
        dc.fillPolygon([[cx - 10 * s, cy - 1 * s], [cx + 10 * s, cy - 1 * s], [cx, cy + 10 * s]]);
    }

    // A running shoe, for steps
    function shoe(dc, cx, cy, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[cx - 12 * s, cy + 6 * s], [cx + 12 * s, cy + 6 * s], [cx + 12 * s, cy + 3 * s], [cx + 8 * s, cy], [cx + 3 * s, cy - 1 * s],
                        [cx, cy - 6 * s], [cx - 4 * s, cy - 6 * s], [cx - 6 * s, cy - 4 * s], [cx - 12 * s, cy - 3 * s]]);
    }

    // A check mark, for a goal that has been met
    function check(dc, cx, cy, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen(3, s));
        dc.drawLine(cx - 6 * s, cy, cx - 2 * s, cy + 5 * s);
        dc.drawLine(cx - 2 * s, cy + 5 * s, cx + 6 * s, cy - 5 * s);
    }

    function battery(dc, cx, cy, percent, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen(2, s));
        dc.drawRoundedRectangle(cx - 12 * s, cy - 6 * s, 21 * s, 12 * s, 3 * s);
        dc.fillRectangle(cx + 10 * s, cy - 2 * s, 2 * s, 4 * s);
        var level = 15 * s * percent / 100;
        if (level < 2) { level = 2; }
        dc.fillRectangle(cx - 9 * s, cy - 3 * s, level, 6 * s);
    }

    // A raindrop, for the chance of rain
    function drop(dc, cx, cy, color, s) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy + 3 * s, 5.5 * s);
        dc.fillPolygon([[cx - 5 * s, cy + 1 * s], [cx + 5 * s, cy + 1 * s], [cx, cy - 9 * s]]);
    }

    // One of the eight weather pictures in Today
    function weather(dc, cx, cy, kind, s) {
        if (kind == Today.SUN) {
            sun(dc, cx, cy, 7 * s, s);
        } else if (kind == Today.PARTLY) {
            sun(dc, cx - 5 * s, cy - 5 * s, 5 * s, s);
            cloud(dc, cx + 2 * s, cy + 3 * s, s);
        } else if (kind == Today.CLOUD) {
            cloud(dc, cx, cy, s);
        } else if (kind == Today.RAIN) {
            cloud(dc, cx, cy - 4 * s, s);
            dc.setColor(0x3CC8F0, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(pen(2, s));
            for (var k = 0; k < 3; k++) {
                dc.drawLine(cx - 5 * s + k * 6 * s, cy + 5 * s, cx - 8 * s + k * 6 * s, cy + 12 * s);
            }
        } else if (kind == Today.STORM) {
            cloud(dc, cx, cy - 4 * s, s);
            dc.setColor(0xFFD25A, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx + 2 * s, cy + 3 * s], [cx - 5 * s, cy + 10 * s], [cx - 1 * s, cy + 10 * s], [cx - 3 * s, cy + 16 * s],
                            [cx + 5 * s, cy + 8 * s], [cx + 1 * s, cy + 8 * s], [cx + 4 * s, cy + 3 * s]]);
        } else if (kind == Today.SNOW) {
            cloud(dc, cx, cy - 4 * s, s);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            for (var k = 0; k < 3; k++) {
                dc.fillCircle(cx - 6 * s + k * 6 * s, cy + 7 * s + (k % 2) * 5 * s, 2 * s);
            }
        } else if (kind == Today.FOG) {
            dc.setColor(0xB9C1CC, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(pen(3, s));
            dc.drawLine(cx - 11 * s, cy - 7 * s, cx + 11 * s, cy - 7 * s);
            dc.drawLine(cx - 7 * s, cy, cx + 11 * s, cy);
            dc.drawLine(cx - 11 * s, cy + 7 * s, cx + 7 * s, cy + 7 * s);
        } else {
            dc.setColor(0xDDE3EA, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(pen(3, s));
            dc.drawLine(cx - 11 * s, cy - 7 * s, cx + 5 * s, cy - 7 * s);
            dc.drawLine(cx - 11 * s, cy, cx + 12 * s, cy);
            dc.drawLine(cx - 11 * s, cy + 7 * s, cx + 1 * s, cy + 7 * s);
        }
    }

    function sun(dc, cx, cy, r, s) {
        dc.setColor(0xFFD25A, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);
        dc.setPenWidth(pen(2, s));
        for (var k = 0; k < 8; k++) {
            var a = k * Math.PI / 4.0;
            dc.drawLine(cx + (r + 3 * s) * Math.cos(a), cy + (r + 3 * s) * Math.sin(a),
                        cx + (r + 6 * s) * Math.cos(a), cy + (r + 6 * s) * Math.sin(a));
        }
    }

    function cloud(dc, cx, cy, s) {
        dc.setColor(0xDDE3EA, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 6 * s, cy + 1 * s, 5 * s);
        dc.fillCircle(cx, cy - 3 * s, 7 * s);
        dc.fillCircle(cx + 7 * s, cy + 1 * s, 5 * s);
        dc.fillRectangle(cx - 6 * s, cy + 1 * s, 13 * s, 6 * s);
    }
}
