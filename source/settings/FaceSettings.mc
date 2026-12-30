import Toybox.Lang;
import Toybox.Application.Properties;
import Toybox.WatchUi;

// Numeric values match the persisted keys in resources/preferences.xml.
module FaceSettings {
    enum Layout { CHRONOGRAPH = 0, DRESS, DIVER, PILOT, BICOMPAX, MOONPHASE, REGULATOR, OPEN_HEART }
    enum Trigger { MANUAL = 0, SOLAR, SLEEP_PLAN, CUSTOM }

    function minutes(key as String) as Number {
        return (Properties.getValue(key+"Hour") as Number)*60 + (Properties.getValue(key+"Minute") as Number);
    }

    function timeLabel(key as String) as String {
        var time = minutes(key);
        return (time/60).format("%02d") + ":" + (time%60).format("%02d");
    }

    enum Night { DAYLIGHT = 0, FULL, DATE_ONLY, MINIMAL }
    enum Theme { IVORY = 0, EMERALD, OCEAN, GRAPHITE, BORDEAUX, COBALT,
                 TITANIUM, CHAMPAGNE, RACING, ICE_BLUE, OBSIDIAN, PANDA, REVERSE }
    enum Metric { OFF = 0, HEART, BATTERY, STEPS, DISTANCE, CALORIES, FLOORS, WEATHER }
    enum Position { HIDDEN = 0, BELOW, INSIDE, TITLE }
    enum Calendar { NO_DATE = 0, DAY, BOTH, WEEKDAY }
    const ACTIVE as Number = 1;
    const highlights as Array<Number> = [0xecfaff, 0xffe8a2, 0xffd3ae, 0xc4c2b7, 0x62676b];
    const shadows as Array<Number> = [0x838e98, 0xb27a23, 0xbc6a51, 0x767570, 0x131920];
    var revision as Number = 0;

    function save(key as String, value as Number or Boolean) as Void {
        Properties.setValue(key, value);
        invalidate();
    }

    function invalidate() as Void {
        revision++;
        WatchUi.requestUpdate();
    }
}

class FaceOptions {
    var style as FaceSettings.Night;
    var trigger as FaceSettings.Trigger;
    var startMinute as Number;
    var endMinute as Number;
    var night as FaceSettings.Night;
    var glow as Number;
    var layout as FaceSettings.Layout;
    var theme as Number;
    var texture as Number;
    var handStyle as Number;
    var metal as Number;
    var markers as Number;
    var lighting as Number;
    var subColor as Number;
    var subSurface as Number;
    var subRing as Number;
    var subTicks as Number;
    var subMode as Number;
    var subLeft as Number;
    var subRight as Number;
    var subBottom as Number;
    var accent as Number;
    var rim as Boolean;
    var left as FaceSettings.Metric;
    var right as FaceSettings.Metric;
    var bottom as FaceSettings.Metric;
    var weather as Boolean;
    var position as FaceSettings.Position;
    var calorieType as Number;
    var calendar as FaceSettings.Calendar;
    var touch as Boolean;
    var lunarInfo as Boolean;
    var balance as Boolean;
    var fade as Number;
    var speed as Number;
    var seconds as Boolean;

    function initialize() {
        style = Properties.getValue("NightMode") as FaceSettings.Night;
        night = style;
        trigger = Properties.getValue("NightTrigger") as FaceSettings.Trigger;
        startMinute = FaceSettings.minutes("NightStart");
        endMinute = FaceSettings.minutes("NightEnd");
        glow = Properties.getValue("Glow") as Number;
        layout = Properties.getValue("Layout") as FaceSettings.Layout;
        theme = Properties.getValue("DialColor") as Number;
        texture = Properties.getValue("Texture") as Number;
        handStyle = Properties.getValue("HandStyle") as Number;
        metal = Properties.getValue("Metal") as Number;
        markers = Properties.getValue("Markers") as Number;
        lighting = Properties.getValue("Lighting") as Number;
        subColor = Properties.getValue("SubColor") as Number;
        subSurface = Properties.getValue("SubSurface") as Number;
        subRing = Properties.getValue("SubRing") as Number;
        subTicks = Properties.getValue("SubTicks") as Number;
        subMode = Properties.getValue("SubMode") as Number;
        subLeft = Properties.getValue("SubLeft") as Number;
        subRight = Properties.getValue("SubRight") as Number;
        subBottom = Properties.getValue("SubBottom") as Number;
        accent = Properties.getValue("Accent") as Number;
        rim = Properties.getValue("Rim") as Boolean;
        left = Properties.getValue("Left") as FaceSettings.Metric;
        right = Properties.getValue("Right") as FaceSettings.Metric;
        bottom = Properties.getValue("Bottom") as FaceSettings.Metric;
        weather = Properties.getValue("TopWeather") as Boolean;
        position = Properties.getValue("CaloriesPosition") as FaceSettings.Position;
        calorieType = Properties.getValue("CalorieType") as Number;
        calendar = Properties.getValue("Calendar") as FaceSettings.Calendar;
        touch = Properties.getValue("Touch") as Boolean;
        lunarInfo = Properties.getValue("LunarInfo") as Boolean;
        balance = Properties.getValue("Balance") as Boolean;
        fade = Properties.getValue("HandFade") as Number;
        speed = Properties.getValue("Speed") as Number;
        seconds = Properties.getValue("Seconds") as Boolean;
    }

    function lightDial() as Boolean {
        return theme == FaceSettings.IVORY || theme == FaceSettings.CHAMPAGNE ||
               theme == FaceSettings.ICE_BLUE || theme == FaceSettings.PANDA;
    }

    function shows(metric as FaceSettings.Metric) as Boolean {
        return left == metric || right == metric || bottom == metric;
    }
}
