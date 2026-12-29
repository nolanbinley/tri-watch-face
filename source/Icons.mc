import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Small pictures made from lines and shapes, each centered on (cx, cy)
module Icons {
    // Two waves
    function swim(dc, cx, cy, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        for (var row = -1; row <= 1; row += 2) {
            var base = cy + row * 5;
            var px = cx - 12;
            var py = base;
            for (var i = 1; i <= 12; i++) {
                var nx = cx - 12 + i * 2;
                var ny = base - 3.0 * Math.sin(i * Math.PI / 4.0);
                dc.drawLine(px, py, nx, ny);
                px = nx;
                py = ny;
            }
        }
    }

    // A bicycle
    function ride(dc, cx, cy, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawCircle(cx - 9, cy + 5, 5);
        dc.drawCircle(cx + 9, cy + 5, 5);
        dc.drawLine(cx - 9, cy + 5, cx - 4, cy - 5);
        dc.drawLine(cx - 4, cy - 5, cx + 5, cy - 5);
        dc.drawLine(cx + 5, cy - 5, cx + 9, cy + 5);
        dc.drawLine(cx - 9, cy + 5, cx + 1, cy + 5);
        dc.drawLine(cx + 1, cy + 5, cx + 5, cy - 5);
        dc.drawLine(cx - 4, cy - 5, cx + 1, cy + 5);
        dc.drawLine(cx - 4, cy - 5, cx - 4, cy - 9);
        dc.drawLine(cx - 7, cy - 9, cx - 1, cy - 9);
        dc.drawLine(cx + 5, cy - 5, cx + 4, cy - 9);
        dc.drawLine(cx + 4, cy - 9, cx + 8, cy - 9);
    }

    // A dumbbell
    function lift(dc, cx, cy, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawLine(cx - 8, cy, cx + 8, cy);
        dc.drawLine(cx - 8, cy - 7, cx - 8, cy + 8);
        dc.drawLine(cx + 8, cy - 7, cx + 8, cy + 8);
        dc.drawLine(cx - 12, cy - 3, cx - 12, cy + 4);
        dc.drawLine(cx + 12, cy - 3, cx + 12, cy + 4);
    }

    function heart(dc, cx, cy, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 5, cy - 3, 5.5);
        dc.fillCircle(cx + 5, cy - 3, 5.5);
        dc.fillPolygon([[cx - 10, cy - 1], [cx + 10, cy - 1], [cx, cy + 10]]);
    }

    // A running shoe, for steps
    function shoe(dc, cx, cy, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[cx - 12, cy + 6], [cx + 12, cy + 6], [cx + 12, cy + 3], [cx + 8, cy], [cx + 3, cy - 1],
                        [cx, cy - 6], [cx - 4, cy - 6], [cx - 6, cy - 4], [cx - 12, cy - 3]]);
    }

    // A check mark, for a goal that has been met
    function check(dc, cx, cy, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        dc.drawLine(cx - 6, cy, cx - 2, cy + 5);
        dc.drawLine(cx - 2, cy + 5, cx + 6, cy - 5);
    }

    function battery(dc, cx, cy, percent, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(cx - 12, cy - 6, 21, 12, 3);
        dc.fillRectangle(cx + 10, cy - 2, 2, 4);
        var level = 15 * percent / 100;
        if (level < 2) { level = 2; }
        dc.fillRectangle(cx - 9, cy - 3, level, 6);
    }

    // A raindrop, for the chance of rain
    function drop(dc, cx, cy, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy + 3, 5.5);
        dc.fillPolygon([[cx - 5, cy + 1], [cx + 5, cy + 1], [cx, cy - 9]]);
    }

    // One of the eight weather pictures in Today
    function weather(dc, cx, cy, kind) {
        if (kind == Today.SUN) {
            sun(dc, cx, cy, 7);
        } else if (kind == Today.PARTLY) {
            sun(dc, cx - 5, cy - 5, 5);
            cloud(dc, cx + 2, cy + 3);
        } else if (kind == Today.CLOUD) {
            cloud(dc, cx, cy);
        } else if (kind == Today.RAIN) {
            cloud(dc, cx, cy - 4);
            dc.setColor(0x3CC8F0, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            for (var k = 0; k < 3; k++) {
                dc.drawLine(cx - 5 + k * 6, cy + 5, cx - 8 + k * 6, cy + 12);
            }
        } else if (kind == Today.STORM) {
            cloud(dc, cx, cy - 4);
            dc.setColor(0xFFD25A, Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon([[cx + 2, cy + 3], [cx - 5, cy + 10], [cx - 1, cy + 10], [cx - 3, cy + 16],
                            [cx + 5, cy + 8], [cx + 1, cy + 8], [cx + 4, cy + 3]]);
        } else if (kind == Today.SNOW) {
            cloud(dc, cx, cy - 4);
            dc.setColor(0xFFFFFF, Graphics.COLOR_TRANSPARENT);
            for (var k = 0; k < 3; k++) {
                dc.fillCircle(cx - 6 + k * 6, cy + 7 + (k % 2) * 5, 2);
            }
        } else if (kind == Today.FOG) {
            dc.setColor(0xB9C1CC, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(3);
            dc.drawLine(cx - 11, cy - 7, cx + 11, cy - 7);
            dc.drawLine(cx - 7, cy, cx + 11, cy);
            dc.drawLine(cx - 11, cy + 7, cx + 7, cy + 7);
        } else {
            dc.setColor(0xDDE3EA, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(3);
            dc.drawLine(cx - 11, cy - 7, cx + 5, cy - 7);
            dc.drawLine(cx - 11, cy, cx + 12, cy);
            dc.drawLine(cx - 11, cy + 7, cx + 1, cy + 7);
        }
    }

    function sun(dc, cx, cy, r) {
        dc.setColor(0xFFD25A, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx, cy, r);
        dc.setPenWidth(2);
        for (var k = 0; k < 8; k++) {
            var a = k * Math.PI / 4.0;
            dc.drawLine(cx + (r + 3) * Math.cos(a), cy + (r + 3) * Math.sin(a),
                        cx + (r + 6) * Math.cos(a), cy + (r + 6) * Math.sin(a));
        }
    }

    function cloud(dc, cx, cy) {
        dc.setColor(0xDDE3EA, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx - 6, cy + 1, 5);
        dc.fillCircle(cx, cy - 3, 7);
        dc.fillCircle(cx + 7, cy + 1, 5);
        dc.fillRectangle(cx - 6, cy + 1, 13, 6);
    }
}
