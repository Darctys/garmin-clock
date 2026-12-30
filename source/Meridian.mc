import Toybox.UserProfile;
import Toybox.Timer;
import Toybox.Application;
import Toybox.Weather;
import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

var revision = 0;

class MeridianApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onSettingsChanged() as Void {
        revision++;
        WatchUi.requestUpdate();
    }

    function getSettingsView() {
        var menu = new WatchUi.Menu2({:title => "Meridian 73"});
        return [menu, new MeridianSettings(menu)];
    }

    function getInitialView() {
        return [new MeridianFace()];
    }
}

class MeridianFace extends WatchUi.WatchFace {
    const PAPER = 0xefdfbe;
    const INK = 0x162433;
    private var accent = 0xee3915;
    private var info = null;
    private var temperature = "--";
    private var symbol = null;
    private var weatherKey = -1;
    private const accents = [0xee3915, 0xefb567, 0xff9135, 0xf9f6e6, 0x55d6c4, 0x86bcff];
    private const days = ["ВС", "ПН", "ВТ", "СР", "ЧТ", "ПТ", "СБ"];
    private const plates = [
        Rez.Drawables.Ivory, Rez.Drawables.Rim,
        Rez.Drawables.Palette0, Rez.Drawables.Palette1,
        Rez.Drawables.Palette2, Rez.Drawables.Palette3,
        Rez.Drawables.Palette4, Rez.Drawables.Palette5,
        Rez.Drawables.Palette6, Rez.Drawables.Palette7,
        Rez.Drawables.Palette8, Rez.Drawables.Palette9
    ];
    private var plate = null;
    private var plateId = null;
    private var counter = null;
    private var sleeping = false;
    private var minuteKey = -1;
    private var bpm = null;
    private var steps = null;
    private var goal = 10000;
    private var charge = 0;

    private var titleFont = Graphics.FONT_TINY;
    private var valueFont = Graphics.FONT_SMALL;
    private var detailFont = Graphics.FONT_XTINY;
    private var calendarFont = Graphics.FONT_TINY;

    private function sizedFont(size, fallback) {
        if (Graphics has :getVectorFont) {
            var face = Graphics.getVectorFont({:face => "RobotoMedium", :size => size});
            if (face != null) { return face; }
        }
        return fallback;
    }

    function initialize() {
        WatchFace.initialize();
        titleFont = sizedFont(19, titleFont);
        valueFont = sizedFont(26, valueFont);
        detailFont = sizedFont(14, detailFont);
        calendarFont = sizedFont(20, calendarFont);
    }

    private var ticker = null;
    private var tickFailed = false;
    private var lastSecond = -1;
    private var epoch = 0;
    private var frame = null;
    private var rendered = -1;

    function tick() as Void {
        WatchUi.requestUpdate();
    }

    private function stopSweep() {
        if (ticker != null) { ticker.stop(); ticker = null; }
        lastSecond = -1;
    }

    function onHide() as Void {
        stopSweep();
        frame = null;
    }

    private function sweep(second) {
        if (ticker == null && !tickFailed) {
            try {
                ticker = new Timer.Timer();
                ticker.start(method(:tick), 100, true);
            } catch (ex) {
                ticker = null;
                tickFailed = true;
            }
        }
        var t = System.getTimer();
        if (lastSecond != second) {
            lastSecond = second;
            epoch = t;
        }
        var ms = t - epoch;
        return second * 6 + (ms < 0 ? 0 : (ms >= 1000 ? 5.99 : ms * 0.006));
    }

    function onEnterSleep() as Void {
        sleeping = true;
        stopSweep();
        frame = null;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        sleeping = false;
        minuteKey = -1;
        WatchUi.requestUpdate();
    }

    private function readData() {
        info = ActivityMonitor.getInfo();
        steps = info.steps;
        if (info.stepGoal != null && info.stepGoal > 0) {
            goal = info.stepGoal;
        }
        charge = System.getSystemStats().battery.toNumber();
        var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
        bpm = null;
        if (sample != null && sample.heartRate != null &&
            sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE && sample.heartRate > 0) {
            bpm = sample.heartRate;
        }
    }

    private function stroke(dc, x, y, degrees, start, end, width, color) {
        var angle = degrees * 0.017453293;
        var dx = Math.sin(angle);
        var dy = -Math.cos(angle);
        dc.setPenWidth(width);
        dc.setStroke((color & 0xff000000) != 0 ? color : (color | 0xff000000));
        dc.drawLine(x + start * dx, y + start * dy, x + end * dx, y + end * dy);
    }

    private function disk(dc, x, y, r, color) {
        dc.setFill(color | 0xff000000);
        dc.fillCircle(x, y, r);
    }

    private function label(dc, x, y, value, font, color) {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private var calorieText = "--";

    // Mifflin-St Jeor resting expenditure, prorated since local midnight.
    private function dailyCalories(total, date) {
        if (total == null) { return "--"; }
        if (Application.Properties.getValue("CalorieType") != 1) {
            return total.toString();
        }
        var profile = UserProfile.getProfile();
        if (profile == null || profile.weight == null || profile.weight <= 0 ||
            profile.height == null || profile.height <= 0 ||
            profile.birthYear == null || profile.birthYear <= 0 ||
            profile.birthYear >= date.year ||
            (profile.gender != UserProfile.GENDER_MALE &&
             profile.gender != UserProfile.GENDER_FEMALE)) {
            return "--";
        }
        var rest = profile.weight / 100.0 + 6.25 * profile.height
            - 5 * (date.year - profile.birthYear)
            + (profile.gender == UserProfile.GENDER_MALE ? 5 : -161);
        if (rest <= 0) { return "--"; }
        var seconds = date.hour * 3600 + date.min * 60 + date.sec;
        var active = total - Math.round(rest * seconds / 86400.0).toNumber();
        return "~" + (active > 0 ? active : 0).toString();
    }

    private function calories(dc, y, ink) {
        var value = calorieText;
        var x = 221 - dc.getTextWidthInPixels(value, titleFont)/2;
        dc.setFill(ink == INK ? 0xffba410e : 0xffff963e);
        dc.fillPolygon([[x-6,y+1],[x-4,y-4],[x-2,y-1],[x,y-9],
            [x+5,y-2],[x+6,y+2],[x+4,y+6],[x,y+8],[x-4,y+6]]);
        dc.setFill(0xffffdf8a);
        dc.fillPolygon([[x-3,y+5],[x,y-1],[x+3,y+5],[x,y+7]]);
        label(dc, 235, y, value, titleFont, ink);
    }

    private function gauge(dc, x, y, value, unit, ratio, secondRow) {
        if (counter == null) {
            counter = WatchUi.loadResource(Rez.Drawables.Counter);
        }
        dc.drawBitmap(x - 64, y - 64, counter);
        if (ratio != null) {
            var pos = ratio > 1 ? 1 : (ratio < 0 ? 0 : ratio);
            stroke(dc, x, y, pos * 240 - 120, 36, 59, 4, accent);
        }
        if (secondRow) {
            calories(dc, y+33, PAPER);
            y -= 12;
        }
        label(dc, x, y - 3, value, value.length() > 5 ? calendarFont : valueFont, PAPER);
        y += 22;
        dc.setFill(PAPER | 0xff000000);
        if (unit == 1) {
            dc.fillCircle(x-4, y-2, 4);
            dc.fillCircle(x+4, y-2, 4);
            dc.fillPolygon([[x-8,y-1],[x,y-3],[x+8,y-1],[x,y+7]]);
        } else if (unit == 2) {
            dc.setPenWidth(2);
            dc.setStroke(0xff000000 | PAPER);
            dc.drawRoundedRectangle(x-10,y-5,17,10,2);
            dc.fillRectangle(x+9,y-2,2,5);
            if (charge >= 8) { dc.fillRectangle(x-7,y-2,Math.round(12*ratio),5); }
        } else if (unit == 3) {
            for (var i = 0; i < 2; i++) {
                var a = x + (i == 0 ? -4 : 4);
                var b = y + (i == 0 ? -4 : 0);
                dc.fillRoundedRectangle(a-3,b-5,6,9,3);
                dc.fillRoundedRectangle(a-2,b+5,4,4,2);
            }
        } else {
            label(dc, x, y, unit, detailFont, PAPER);
        }
    }

    private function slot(dc, x, y, id, secondRow) {
        if (id == 0) { return; }
        var value = "--";
        var unit = "";
        var ratio = null;
        switch (id) {
            case 1:
                unit = id;
                if (bpm != null) {
                    value = bpm.toString();
                    ratio = (bpm - 30) / 170.0;
                }
                break;
            case 2:
                unit = id;
                value = charge.toString() + "%";
                ratio = charge / 100.0;
                break;
            case 3:
                unit = id;
                if (steps != null) {
                    value = steps.toString();
                    ratio = steps.toFloat() / goal;
                }
                break;
            case 4:
                unit = "KM";
                if (info.distance != null) {
                    value = (info.distance / 100000.0).format("%.1f");
                }
                break;
            case 5:
                unit = "KCAL";
                value = calorieText;
                break;
            case 6:
                unit = "FLOORS";
                if (info.floorsClimbed != null) { value = info.floorsClimbed.toString(); }
                break;
            case 7:
                unit = "TEMP";
                value = temperature;
                break;
        }
        gauge(dc, x, y, value, unit, ratio, secondRow);
    }

    enum WeatherSymbol { SUN, PARTIAL, CLOUD, RAIN, SNOW, MIX, STORM, FOG, WIND }

    private function weatherSymbol(condition) {
        switch (condition) {
            case Weather.CONDITION_CLEAR:
            case Weather.CONDITION_FAIR:
            case Weather.CONDITION_MOSTLY_CLEAR:
                return SUN;
            case Weather.CONDITION_PARTLY_CLOUDY:
            case Weather.CONDITION_PARTLY_CLEAR:
            case Weather.CONDITION_THIN_CLOUDS:
                return PARTIAL;
            case Weather.CONDITION_CLOUDY:
            case Weather.CONDITION_MOSTLY_CLOUDY:
                return CLOUD;
            case Weather.CONDITION_RAIN:
            case Weather.CONDITION_LIGHT_RAIN:
            case Weather.CONDITION_HEAVY_RAIN:
            case Weather.CONDITION_DRIZZLE:
            case Weather.CONDITION_SHOWERS:
            case Weather.CONDITION_LIGHT_SHOWERS:
            case Weather.CONDITION_HEAVY_SHOWERS:
            case Weather.CONDITION_SCATTERED_SHOWERS:
            case Weather.CONDITION_CHANCE_OF_SHOWERS:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN:
            case Weather.CONDITION_FREEZING_RAIN:
                return RAIN;
            case Weather.CONDITION_SNOW:
            case Weather.CONDITION_LIGHT_SNOW:
            case Weather.CONDITION_HEAVY_SNOW:
            case Weather.CONDITION_CHANCE_OF_SNOW:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_SNOW:
            case Weather.CONDITION_FLURRIES:
            case Weather.CONDITION_ICE:
            case Weather.CONDITION_ICE_SNOW:
            case Weather.CONDITION_HAIL:
                return SNOW;
            case Weather.CONDITION_RAIN_SNOW:
            case Weather.CONDITION_LIGHT_RAIN_SNOW:
            case Weather.CONDITION_HEAVY_RAIN_SNOW:
            case Weather.CONDITION_WINTRY_MIX:
            case Weather.CONDITION_CHANCE_OF_RAIN_SNOW:
            case Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN_SNOW:
            case Weather.CONDITION_SLEET:
                return MIX;
            case Weather.CONDITION_THUNDERSTORMS:
            case Weather.CONDITION_SCATTERED_THUNDERSTORMS:
            case Weather.CONDITION_CHANCE_OF_THUNDERSTORMS:
                return STORM;
            case Weather.CONDITION_FOG:
            case Weather.CONDITION_MIST:
            case Weather.CONDITION_HAZY:
            case Weather.CONDITION_HAZE:
            case Weather.CONDITION_DUST:
            case Weather.CONDITION_SMOKE:
            case Weather.CONDITION_SAND:
            case Weather.CONDITION_SANDSTORM:
            case Weather.CONDITION_VOLCANIC_ASH:
                return FOG;
            case Weather.CONDITION_WINDY:
            case Weather.CONDITION_SQUALL:
            case Weather.CONDITION_TORNADO:
            case Weather.CONDITION_HURRICANE:
            case Weather.CONDITION_TROPICAL_STORM:
                return WIND;
        }
        return null;
    }

    private function weatherIcon(dc, x, y, kind, light) {
        var cloud = light ? INK : 0xf3f1e7;
        var sun = light ? 0xc05d00 : 0xffc341;
        var water = light ? 0x0564a0 : 0x75dfff;
        if (kind == SUN || kind == PARTIAL) {
            var cx = kind == SUN ? x : x-4;
            var cy = kind == SUN ? y : y-3;
            var r = kind == SUN ? 5 : 4;
            disk(dc,cx,cy,r,sun);
            for (var i=0; i<8; i++) {
                stroke(dc,cx,cy,i*45,r+2,r+3.7,1.6,sun);
            }
            if (kind == SUN) { return; }
        }
        if (kind == FOG || kind == WIND) {
            dc.setStroke(cloud | 0xff000000);
            dc.setPenWidth(2);
            dc.drawLine(x-8,y-5,x+4,y-5);
            dc.drawLine(x-9,y,x+9,y);
            dc.drawLine(x-5,y+5,x+6,y+5);
            if (kind == WIND) {
                dc.drawArc(x+4,y-7,2,Graphics.ARC_COUNTER_CLOCKWISE,0,270);
                dc.drawArc(x+6,y+7,2,Graphics.ARC_CLOCKWISE,90,-90);
            }
            return;
        }
        var h = kind == PARTIAL ? y+4 : (kind == CLOUD ? y+1 : y-2);
        var a = kind == PARTIAL ? x+2 : x;
        disk(dc,a-5,h,4,cloud);
        disk(dc,a+1,h-2,5,cloud);
        disk(dc,a+6,h,3.8,cloud);
        dc.fillRectangle(a-5,h,11,4);
        if (kind == STORM) {
            dc.setFill(sun | 0xff000000);
            dc.fillPolygon([[x,y+3],[x+4,y+3],[x+1,y+6],[x+3,y+6],[x-3,y+11],[x-1,y+7],[x-3,y+7]]);
        } else if (kind == RAIN || kind == MIX || kind == SNOW) {
            for (var j=-1; j<=1; j++) {
                if (kind == SNOW || (kind == MIX && j == 0)) {
                    disk(dc,x+6*j,y+(j == 0 ? 8 : 6),1.7,cloud);
                } else {
                    stroke(dc,x+6*j,y+5,205,0,3.5,2,water);
                }
            }
        }
    }

    private function dial(dc, date) {
        var theme = Application.Properties.getValue("DialColor");
        var ink = theme == 0 ? INK : PAPER;
        var rim = Application.Properties.getValue("Rim");
        var left = Application.Properties.getValue("Left");
        var right = Application.Properties.getValue("Right");
        var bottom = Application.Properties.getValue("Bottom");
        var weather = Application.Properties.getValue("TopWeather");
        if ((weather || left == 7 || right == 7 || bottom == 7) && weatherKey != minuteKey) {
            var current = Weather.getCurrentConditions();
            temperature = "--";
            symbol = current == null ? null : weatherSymbol(current.condition);
            if (current != null && current.temperature != null) {
                temperature = Math.round(current.temperature).toNumber().toString() + "°C";
            }
            weatherKey = minuteKey;
        }
        var id = plates[theme * 2 + (rim ? 1 : 0)];
        if (plateId != id) {
            plate = WatchUi.loadResource(id);
            plateId = id;
        }
        dc.drawBitmap(0, 0, plate);
        var position = Application.Properties.getValue("CaloriesPosition");
        if (position != 0 || left == 5 || right == 5 || bottom == 5) {
            calorieText = dailyCalories(info.calories, date);
        }
        if (position == 3) {
            calories(dc, 84, ink);
        } else {
            label(dc, 227, 84, "M E R I D I A N", titleFont, ink);
        }
        if (weather && symbol != null) {
            var width = dc.getTextWidthInPixels(temperature, calendarFont);
            weatherIcon(dc, 224 - width/2, 104, symbol, theme == 0);
            label(dc, 240, 103, temperature, calendarFont, ink);
        } else {
            label(dc, 227, 103, weather ? temperature : "SERIES 73", calendarFont, ink);
        }
        var calendar = Application.Properties.getValue("Calendar");
        if (calendar != 0) {
            var w = calendar == 2 ? 92 : 52;
            var x = 227 - w/2;
            dc.setFill(0xc7bda7 | 0xff000000);
            dc.fillRoundedRectangle(x-2,120,w+4,35,5);
            dc.setFill(0x0c141c | 0xff000000);
            dc.fillRoundedRectangle(x-2,119,w+4,34,5);
            dc.setFill(0x847c70 | 0xff000000);
            dc.fillRoundedRectangle(x,121,w,30,3);
            dc.setFill(0xc6b89e | 0xff000000);
            dc.fillRoundedRectangle(x+1,123,w-2,28,2);
            dc.setFill(0xf5e9cf | 0xff000000);
            dc.fillRoundedRectangle(x+1,125,w-2,26,2);
            if (calendar == 2) {
                dc.setFill(0xb2a58e | 0xff000000);
                dc.fillRectangle(227,124,1,27);
            }
            if (calendar != 1) {
                label(dc, calendar == 2 ? 204 : 227, 137, days[date.day_of_week-1], calendarFont, INK);
            }
            if (calendar != 3) {
                label(dc, calendar == 2 ? 250 : 227, 137, date.day.toString(), calendarFont, INK);
            }
        }
        slot(dc, 130, 227, left, false);
        slot(dc, 324, 227, right, false);
        var below = position == 1 && bottom != 5;
        var inside = position == 2 && bottom != 5;
        if (inside && bottom == 0) {
            slot(dc, 227, 324, 5, false);
        } else {
            slot(dc, 227, below && rim ? 314 : 324, bottom, inside);
        }
        if (below) { calories(dc, rim ? 391 : 403, ink); }
    }

    private function blade(dc, dx, dy, base, shoulder, tip, left, right, offset, color) {
        var cx = 227 + offset;
        var cy = 227 + offset * 1.5;
        var sx = cx + shoulder * dx;
        var sy = cy + shoulder * dy;
        var bx = cx + base * dx;
        var by = cy + base * dy;
        dc.setFill(offset > 0 ? color : (color | 0xff000000));
        dc.fillPolygon([
            [bx + left*dy, by - left*dx], [sx + left*dy, sy - left*dx],
            [cx + tip*dx, cy + tip*dy],
            [sx - right*dy, sy + right*dx], [bx - right*dy, by + right*dx]
        ]);
    }

    private function hand(dc, angle, radius) {
        var dx = Math.sin(angle * 0.017453293);
        var dy = -Math.cos(angle * 0.017453293);
        var s = radius - 22;
        if (sleeping) {
            blade(dc,dx,dy,-16,s,radius,4,4,0,0x999999);
            return;
        }
        blade(dc,dx,dy,-19,s,radius+2,9,9,3,Graphics.createColor(24,0,0,0));
        blade(dc,dx,dy,-18,s,radius+1,8,8,2.5,Graphics.createColor(38,0,0,0));
        blade(dc,dx,dy,-18,s,radius,7,7,2,Graphics.createColor(64,0,0,0));
        blade(dc,dx,dy,-18,s,radius,6.5,6.5,0,0x080e16);
        blade(dc,dx,dy,-17,s,radius-3,5.4,5.4,0,0x838992);
        blade(dc,dx,dy,-17,s,radius-3,5.4,0,0,0xfff9ea);
        blade(dc,dx,dy,17,s-2,radius-10,3.6,3.6,0,0x514e49);
        blade(dc,dx,dy,19,s-3,radius-13,2.7,2.7,0,0xfff1ca);
    }

    private function paint(dc, clock, now) {
        dc.setAntiAlias(true);
        if (!sleeping) {
            dial(dc, Gregorian.info(now, Time.FORMAT_SHORT));
        }
        hand(dc, clock.hour * 30 + clock.min * 0.5, 112);
        hand(dc, clock.min * 6, 185);
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var clock = System.getClockTime();
        dc.setAntiAlias(true);
        if (sleeping) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.clear();
            paint(dc, clock, null);
        } else {
            var now = Time.now();
            var key = now.value() / 60;
            if (minuteKey != key || rendered != revision || frame == null) {
                accent = accents[Application.Properties.getValue("Accent")];
                if (minuteKey != key) {
                    readData();
                    minuteKey = key;
                }
                if (frame == null) {
                    frame = Graphics.createBufferedBitmap({:width=>454, :height=>454});
                }
                paint(frame.get().getDc(), clock, now);
                rendered = revision;
            }
            dc.drawBitmap(0,0,frame);
            if (Application.Properties.getValue("Seconds")) {
                var angle = sweep(clock.sec);
                stroke(dc, 228, 229, angle, -44, 188, 4, Graphics.createColor(64,0,0,0));
                stroke(dc, 227, 227, angle, -45, 188, 2, accent);
                stroke(dc, 227, 227, angle, -44, -27, 4, accent);
            } else { stopSweep(); }
        }
        disk(dc, 227, 227, 10, INK);
        disk(dc, 227, 227, 8, 0xc8c2b5);
        disk(dc, 227, 227, 6, accent);
        disk(dc, 227, 227, 2, INK);
    }
}
