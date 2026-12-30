import Toybox.Lang;
import Toybox.Application.Properties;
import Toybox.WatchUi;

// Numeric values match the persisted keys in resources/preferences.xml.
module FaceSettings {
    enum Layout { CHRONOGRAPH = 0, DRESS, DIVER, PILOT, BICOMPAX, MOONPHASE, REGULATOR, OPEN_HEART, TOURBILLON, GMT, BIG_DATE, DAY_NIGHT, RESERVE, TRIPLE, GRAND, SECTOR }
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
    enum Metric { OFF = 0, HEART, BATTERY, STEPS, DISTANCE, CALORIES, FLOORS, WEATHER, BODY, STRESS, REST_HR, OXYGEN, RECOVERY, INTENSITY, SLEEP_SCORE, ALTITUDE, PRESSURE, SUNRISE, SUNSET, REMAIN, DAYS, BREATH }
    enum Position { HIDDEN = 0, BELOW, INSIDE, TITLE }
    enum Calendar { NO_DATE = 0, DAY, BOTH, WEEKDAY }
    const ACTIVE as Number = 1;
    const highlights as Array<Number> = [0xecfaff, 0xffe8a2, 0xffd3ae, 0xc4c2b7, 0x62676b];
    const shadows as Array<Number> = [0x838e98, 0xb27a23, 0xbc6a51, 0x767570, 0x131920];
    var readRequested as Boolean=false;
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
    var engine as Number;
    var depth as Number;
    var beam as Number;
    var bearing as Number;
    var dome as Boolean;
    var markLume as Number;
    var handLume as Number;
    var dimLume as Boolean;
    var profile as Number;
    var autoEco as Boolean;
    var lens as Number;
    var curve as Number;
    var reflect as Number;
    var flash as Number;
    var grain as Number;
    var chroma as Number;
    var bladeWidth as Number;
    var bladeLength as Number;
    var secForm as Number;
    var tail as Number;
    var secMetal as Number;
    var secTip as Number;
    var secWidth as Number;
    var secColor as Number;
    var zone as Number;
    var logo as Number;
    var cage as Number;
    var parts as Array<Number> =[];
    function offset(i as Number) as Number { return parts[i]*6; }
    function scalePart(i as Number) as Float { return 1.0+parts[i*3+2]*0.04; }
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
        engine = Properties.getValue("Engine") as Number;
        depth = Properties.getValue("Depth") as Number;
        beam = Properties.getValue("Beam") as Number;
        bearing = Properties.getValue("Bearing") as Number;
        dome = Properties.getValue("Dome") as Boolean;
        markLume = Properties.getValue("MarkLume") as Number;
        handLume = Properties.getValue("HandLume") as Number;
        dimLume = Properties.getValue("DimLume") as Boolean;
        profile = Properties.getValue("Profile") as Number;
        autoEco = Properties.getValue("AutoEco") as Boolean;
        lens = Properties.getValue("Lens") as Number;
        curve = Properties.getValue("Curve") as Number;
        reflect = Properties.getValue("Reflect") as Number;
        flash = Properties.getValue("Flash") as Number;
        grain = Properties.getValue("Grain") as Number;
        chroma = Properties.getValue("Chroma") as Number;
        bladeWidth = Properties.getValue("BladeWidth") as Number;
        bladeLength = Properties.getValue("BladeLength") as Number;
        secForm = Properties.getValue("SecForm") as Number;
        tail = Properties.getValue("Tail") as Number;
        secMetal = Properties.getValue("SecMetal") as Number;
        secTip = Properties.getValue("SecTip") as Number;
        secWidth = Properties.getValue("SecWidth") as Number;
        secColor = Properties.getValue("SecColor") as Number;
        zone = Properties.getValue("Zone") as Number;
        logo = Properties.getValue("Logo") as Number;
        cage = Properties.getValue("Cage") as Number;
        for (var i=0;i<21;i++) { parts.add((Properties.getValue("Part"+i) as Number)-10); }
        seconds = Properties.getValue("Seconds") as Boolean;
    }

    var effective as Number=0;
    var lightX as Float=-0.7071;
    var lightY as Float=-0.7071;
    var dim as Number=100;
    var spread as Float=0.0;

    function resolve(minute as Number,charge as Number) as Void {
        effective=autoEco && charge<15 ? 1 : profile;
        var angle=bearing==8 ? minute*0.25+195 : bearing*45.0-45;
        lightX=Toybox.Math.sin(angle*0.017453293).toFloat();
        lightY=-Toybox.Math.cos(angle*0.017453293).toFloat();
        var elapsed=(minute+180)%1440;
        dim=!dimLume || elapsed>=600 ? 100 : (elapsed<=540 ? 100-elapsed*58/540 : 42+(elapsed-540)*58/60);
    }

    function strength() as Number {
        return lighting==0 ? 0 : (lighting==1 ? beam*2/3 : beam);
    }

    function cadence() as Number {
        return effective==1 ? 0 : (effective==2 ? 1 : (effective==3 ? 2 : speed));
    }

    function lightDial() as Boolean {
        if (texture>=18) { return texture==22 || texture==23 || texture==29; }
        return theme == FaceSettings.IVORY || theme == FaceSettings.CHAMPAGNE ||
               theme == FaceSettings.ICE_BLUE || theme == FaceSettings.PANDA;
    }

    function shows(metric as FaceSettings.Metric) as Boolean {
        return left == metric || right == metric || bottom == metric;
    }
}
