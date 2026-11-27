import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Mint Time 2.3 RedBlack, Venu 3, 454 x 454. Local-only, no permissions.
// Updated: larger centered emblem that no longer depends on a hardcoded width.
class MintTimeView extends WatchUi.WatchFace {
    const DAY_COLOR = 0xFF6268;
    const MINT = 0x60D9AD;
    const WHITE = 0xFFFFFF;
    const BLACK = 0x000000;
    const DATE_COLOR = 0xE0E5E9;
    const TRACK = 0x303936;
    const DIVIDER = 0x414545;
    const HEART = 0xFF6268;
    const LABEL = 0xADB7BD;
    const AOD_COLOR = 0x777777;
    const BATTERY_LOW = 0xFF6268;
    const BATTERY_WARN = 0xFFC568;
    const REFRESH_SECONDS = 15;
    const HR_MAX_AGE = 300;
    const HR_SAMPLE_LIMIT = 5;
    const SCREEN_WIDTH = 454;
    const CENTER = 227;
    const ARC_RADIUS = 202;
    const EMBLEM_Y = 294; // tuned for a larger 78 x 108 emblem

    private var _timeFont;
    private var _dateFont;
    private var _valueFont;
    private var _stepFont;
    private var _labelFont;
    private var _batteryFont;
    private var _aodFont;
    private var _background = null;
    private var _emblem = null;
    private var _lastRefresh = null;
    private var _battery = 0;
    private var _batteryText = "--%";
    private var _batteryWidth = 0;
    private var _steps = null;
    private var _stepGoal = null;
    private var _stepsText = "--";
    private var _progress = 0;
    private var _heartTime = null;
    private var _heartText = "--";
    private var _dateKey = -1;
    private var _clockKey = -1;
    private var _clockText = "00:00";
    private var _dayName = "";
    private var _dateValue = "";
    private var _dayWidth = 0;
    private var _dateStart = 0;
    private var _days as Lang.Array<Lang.String> = ["НЕДІЛЯ", "ПОНЕДІЛОК", "ВІВТОРОК", "СЕРЕДА", "ЧЕТВЕР", "П'ЯТНИЦЯ", "СУБОТА"] as Lang.Array<Lang.String>;
    private var _months as Lang.Array<Lang.String> = ["СІЧ", "ЛЮТ", "БЕР", "КВІ", "ТРА", "ЧЕР", "ЛИП", "СЕР", "ВЕР", "ЖОВ", "ЛИС", "ГРУ"] as Lang.Array<Lang.String>;

    function initialize() { WatchFace.initialize(); }

    private function font(size, fallback) {
        var f = Graphics.getVectorFont({:face => "RobotoRegular", :size => size});
        if (f == null) { return fallback; }
        return f;
    }

    private function widestDigit(dc, f) {
        var digit = "0";
        var maxWidth = 0;
        for (var i = 0; i < 10; i += 1) {
            var s = i.toString();
            var w = dc.getTextWidthInPixels(s, f);
            if (w > maxWidth) {
                digit = s;
                maxWidth = w;
            }
        }
        return digit;
    }

    private function fitClock(dc, size, minSize, maxWidth, maxHeight, fallback) {
        var f = font(size, fallback);
        while (size > minSize && f != fallback) {
            var d = widestDigit(dc, f);
            if (dc.getTextWidthInPixels(d + d + ":" + d + d, f) <= maxWidth &&
                Graphics.getFontHeight(f) <= maxHeight) {
                break;
            }
            size -= 2;
            if (size < minSize) { size = minSize; }
            f = font(size, fallback);
        }
        return f;
    }

    private function dateWidth(dc, f) {
        var maxDay = 0;
        var maxRest = 0;
        var d = widestDigit(dc, f);
        for (var i = 0; i < _days.size(); i += 1) {
            var w = dc.getTextWidthInPixels(_days[i], f);
            if (w > maxDay) { maxDay = w; }
        }
        for (var j = 0; j < _months.size(); j += 1) {
            var r = dc.getTextWidthInPixels(" · " + d + d + " " + _months[j] + " " + d + d, f);
            if (r > maxRest) { maxRest = r; }
        }
        return maxDay + maxRest;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        _background = Application.loadResource(Rez.Drawables.Background);
        _emblem = Application.loadResource(Rez.Drawables.Emblem);

        _timeFont = fitClock(dc, 146, 80, 366, 134, Graphics.FONT_NUMBER_MEDIUM);
        _aodFont = fitClock(dc, 44, 24, 210, 58, Graphics.FONT_XTINY);

        var size = 34;
        _dateFont = font(size, Graphics.FONT_XTINY);
        while (size > 22 && _dateFont != Graphics.FONT_XTINY &&
            (dateWidth(dc, _dateFont) > 360 || Graphics.getFontHeight(_dateFont) > 36)) {
            size -= 2;
            _dateFont = font(size, Graphics.FONT_XTINY);
        }

        _valueFont = font(44, Graphics.FONT_XTINY);
        _stepFont = _valueFont;
        size = 44;
        while (size > 24 && _stepFont != Graphics.FONT_XTINY) {
            var d = widestDigit(dc, _stepFont);
            if (dc.getTextWidthInPixels(d + d + " " + d + d + d, _stepFont) <= 128) { break; }
            size -= 2;
            _stepFont = font(size, Graphics.FONT_XTINY);
        }

        _labelFont = font(19, Graphics.FONT_XTINY);
        _batteryFont = font(22, Graphics.FONT_XTINY);
        _dateKey = -1;
        _clockKey = -1;
        _lastRefresh = null;
        _batteryWidth = 0;
    }

    function onExitSleep() as Void { _lastRefresh = null; }
    function onEnterSleep() as Void {}

    private function centered(dc, x, y, f, s, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, f, s, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function bold(dc, x, y, f, s, color, weight) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var j = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.drawText(x, y, f, s, j);
        dc.drawText(x - weight, y, f, s, j);
        dc.drawText(x + weight, y, f, s, j);
    }

    private function stepText(n) {
        if (n == null || n < 0) { return "--"; }
        if (n >= 100000) { return (n / 1000).toString() + "k"; }
        if (n >= 1000) { return (n / 1000).toString() + " " + (n % 1000).format("%03d"); }
        return n.toString();
    }

    private function refreshData(dc, stamp) {
        if (_lastRefresh != null && stamp >= _lastRefresh && stamp - _lastRefresh < REFRESH_SECONDS) { return; }
        _lastRefresh = stamp;

        var b = (System.getSystemStats().battery + 0.5).toNumber();
        if (b < 0) { b = 0; }
        if (b > 100) { b = 100; }
        if (b != _battery || _batteryWidth == 0) {
            _battery = b;
            _batteryText = b.toString() + "%";
            _batteryWidth = dc.getTextWidthInPixels(_batteryText, _batteryFont);
        }

        var info = ActivityMonitor.getInfo();
        if (info.steps != _steps) {
            _steps = info.steps;
            _stepsText = stepText(_steps);
        }
        _stepGoal = info.stepGoal;
        _progress = 0;
        if (_steps != null && _steps >= 0 && _stepGoal != null && _stepGoal > 0) {
            if (_steps >= _stepGoal) { _progress = 80; }
            else { _progress = (80.0 * _steps / _stepGoal + 0.5).toNumber(); }
        }

        _heartTime = null;
        _heartText = "--";
        var iterator = ActivityMonitor.getHeartRateHistory(HR_SAMPLE_LIMIT, true);
        for (var i = 0; i < HR_SAMPLE_LIMIT; i += 1) {
            var sample = iterator.next();
            if (sample == null) { break; }
            var rate = sample.heartRate;
            var sampleTime = sample.when;
            if (rate == null || sampleTime == null) { continue; }
            var age = stamp - sampleTime.value();
            if (age >= 0 && age <= HR_MAX_AGE && rate > 0 && rate != ActivityMonitor.INVALID_HR_SAMPLE) {
                _heartTime = sampleTime.value();
                _heartText = rate.toString();
                break;
            }
        }
    }

    private function heartText(stamp) {
        if (_heartTime == null) { return "--"; }
        var age = stamp - _heartTime;
        if (age < 0 || age > HR_MAX_AGE) { return "--"; }
        return _heartText;
    }

    private function updateDate(dc, date as Gregorian.Info) {
        var month = date.month as Lang.Number;
        var dow = date.day_of_week as Lang.Number;
        var key = date.year * 10000 + month * 100 + date.day;
        if (_dateKey == key) { return; }
        _dateKey = key;
        _dayName = _days[dow - 1];
        _dateValue = " · " + date.day.format("%02d") + " " + _months[month - 1] + " " + (date.year % 100).format("%02d");
        _dayWidth = dc.getTextWidthInPixels(_dayName, _dateFont);
        _dateStart = (SCREEN_WIDTH - _dayWidth - dc.getTextWidthInPixels(_dateValue, _dateFont)) / 2;
    }

    private function drawDate(dc, date as Gregorian.Info) {
        updateDate(dc, date);
        var j = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        dc.setColor(DAY_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_dateStart, 118, _dateFont, _dayName, j);
        dc.setColor(DATE_COLOR, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_dateStart + _dayWidth, 118, _dateFont, _dateValue, j);
    }

    private function batteryColor() {
        if (_battery <= 15) { return BATTERY_LOW; }
        if (_battery <= 30) { return BATTERY_WARN; }
        return MINT;
    }

    private function arcCap(dc, degree) {
        var a = degree * Math.PI / 180.0;
        dc.fillCircle(CENTER + (ARC_RADIUS * Math.cos(a)).toNumber(), CENTER - (ARC_RADIUS * Math.sin(a)).toNumber(), 3);
    }

    private function drawBattery(dc) {
        var color = batteryColor();
        dc.setPenWidth(7);
        dc.setColor(TRACK, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(CENTER, CENTER, ARC_RADIUS, Graphics.ARC_CLOCKWISE, 117, 63);
        arcCap(dc, 117);
        arcCap(dc, 63);

        if (_battery > 0) {
            var sweep = (54 * _battery + 50) / 100;
            if (sweep < 1) { sweep = 1; }
            var end = 117 - sweep;
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(CENTER, CENTER, ARC_RADIUS, Graphics.ARC_CLOCKWISE, 117, end);
            arcCap(dc, 117);
            arcCap(dc, end);
        }

        var x = (SCREEN_WIDTH - 44 - _batteryWidth) / 2;
        dc.setPenWidth(2);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x, 63, 30, 15, 3);
        dc.fillRoundedRectangle(x + 30, 67, 4, 7, 1);
        var filled = (22 * _battery + 50) / 100;
        if (filled > 0) { dc.fillRectangle(x + 4, 67, filled, 7); }
        dc.drawText(x + 44, 71, _batteryFont, _batteryText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function drawHeart(dc) {
        dc.setColor(HEART, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(124, 306, 8);
        dc.fillCircle(140, 306, 8);
        dc.fillPolygon([[116, 307], [148, 307], [132, 325]]);
    }

    private function drawFootprints(dc) {
        dc.setColor(MINT, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[307, 300], [319, 296], [325, 315], [313, 319]]);
        dc.fillCircle(313, 298, 6);
        dc.fillCircle(319, 317, 6);
        dc.fillPolygon([[326, 310], [338, 306], [344, 325], [332, 329]]);
        dc.fillCircle(332, 308, 6);
        dc.fillCircle(338, 327, 6);
    }

    private function drawStepProgress(dc) {
        if (_steps == null || _steps < 0 || _stepGoal == null || _stepGoal <= 0) { return; }
        dc.setColor(TRACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(282, 400, 80, 5, 2);
        if (_progress > 0) {
            dc.setColor(MINT, Graphics.COLOR_TRANSPARENT);
            if (_progress < 5) {
                dc.fillRectangle(282, 400, _progress, 5);
            } else {
                dc.fillRoundedRectangle(282, 400, _progress, 5, 2);
            }
        }
    }

    private function drawEmblem(dc) {
        if (_emblem == null) { return; }
        var x = (SCREEN_WIDTH - _emblem.getWidth()) / 2.2;
        dc.drawBitmap(x, EMBLEM_Y, _emblem);
    }

    private function drawAod(dc, s, minute) {
        var w = dc.getTextWidthInPixels(s, _aodFont) + 8;
        var h = Graphics.getFontHeight(_aodFont) + 8;
        if (w * h > 10000 || w > 240 || h > 74) { return; }
        var y = 180;
        if (minute % 2 != 0) { y = 274; }
        centered(dc, CENTER, y, _aodFont, s, AOD_COLOR);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(BLACK, BLACK);
        dc.clear();

        var mode = System.getDisplayMode();
        if (mode == System.DISPLAY_MODE_OFF) { return; }

        var now = Time.now();
        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        var key = date.hour * 60 + date.min;
        if (key != _clockKey) {
            _clockKey = key;
            _clockText = date.hour.format("%02d") + ":" + date.min.format("%02d");
        }

        if (mode != System.DISPLAY_MODE_HIGH_POWER) {
            drawAod(dc, _clockText, date.min);
            return;
        }

        if (_background != null) { dc.drawBitmap(0, 0, _background); }
        dc.setAntiAlias(true);

        refreshData(dc, now.value());
        drawBattery(dc);
        drawDate(dc, date);
        bold(dc, CENTER, 207, _timeFont, _clockText, WHITE, 2);

        dc.setColor(DIVIDER, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        dc.drawLine(62, 279, 392, 279);

        drawEmblem(dc);
        drawHeart(dc);
        drawFootprints(dc);
        bold(dc, 132, 351, _valueFont, heartText(now.value()), WHITE, 1);
        bold(dc, 322, 351, _stepFont, _stepsText, WHITE, 1);
        centered(dc, 132, 383, _labelFont, "ПУЛЬС", LABEL);
        centered(dc, 322, 383, _labelFont, "КРОКИ", LABEL);
        drawStepProgress(dc);
    }
}
