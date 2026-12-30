import Toybox.Lang;
import Toybox.Test;
import Toybox.UserProfile;
import Toybox.Weather;
import Toybox.Graphics;
import Toybox.Time;
import Toybox.Time.Gregorian;

(:test)
function calorieModes(logger as Test.Logger) as Boolean {
    var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
    Test.assertEqual("1200", Calories.format(1200, date, 0));
    Test.assertEqual("--", Calories.format(null, date, FaceSettings.ACTIVE));
    Test.assertEqual("~360", Calories.estimate(1200, 43200, 30, 70000, 180, UserProfile.GENDER_MALE));
    Test.assertEqual("~0", Calories.estimate(10, 43200, 30, 70000, 180, UserProfile.GENDER_MALE));
    Test.assertEqual("--", Calories.estimate(1200, 43200, 30, 70000, null, UserProfile.GENDER_MALE));
    return true;
}

(:test)
function weatherGroups(logger as Test.Logger) as Boolean {
    Test.assertEqual(WeatherSymbols.SUN, WeatherSymbols.fromCondition(Weather.CONDITION_CLEAR));
    Test.assertEqual(WeatherSymbols.RAIN, WeatherSymbols.fromCondition(Weather.CONDITION_DRIZZLE));
    Test.assertEqual(WeatherSymbols.MIX, WeatherSymbols.fromCondition(Weather.CONDITION_WINTRY_MIX));
    Test.assert(WeatherSymbols.fromCondition(null) == null);
    return true;
}

(:test)
function gaugeValues(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    data.charge = 50;
    var battery = new MetricValue(FaceSettings.BATTERY, data);
    Test.assertEqual("50%", battery.value);
    Test.assertEqual(0.5, battery.ratio);
    var pulse = new MetricValue(FaceSettings.HEART, data);
    Test.assertEqual("--", pulse.value);
    Test.assert(pulse.ratio == null);
    return true;
}

(:test)
function dialLayouts(logger as Test.Logger) as Boolean {
    var frame = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    var options = new FaceOptions();
    var data = new FaceData();
    var dial = new Dial(data);
    var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
    for (var i = 0; i < 26; i++) {
        options.night = FaceSettings.DAYLIGHT;
        options.accent = 6;
        options.texture = i % 7;
        options.handStyle = i % 6;
        options.metal = i % 5;
        options.theme = i / 2;
        options.rim = i % 2 == 1;
        options.position = (i % 4) as FaceSettings.Position;
        options.calendar = (i % 4) as FaceSettings.Calendar;
        options.left = (i % 8) as FaceSettings.Metric;
        options.bottom = i == 2 ? FaceSettings.OFF : FaceSettings.STEPS;
        data.refresh(date, 0, options, i == 0);
        dial.paint(dc, date, options);
        Hands.paint(dc, Toybox.System.getClockTime(), false, options, 0);
    }
    return true;
}

(:test)
function faceLifecycle(logger as Test.Logger) as Boolean {
    var frame = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    var face = new MeridianFace();
    face.onUpdate(dc);
    face.onUpdate(dc);
    FaceSettings.invalidate();
    face.onUpdate(dc);
    face.onEnterSleep();
    face.onUpdate(dc);
    face.onExitSleep();
    face.onUpdate(dc);
    face.onHide();
    return true;
}

(:test)
function nightLayouts(logger as Test.Logger) as Boolean {
    var frame = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    var options = new FaceOptions();
    var dial = new Dial(new FaceData());
    var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
    options.theme = FaceSettings.RACING;
    options.night = FaceSettings.FULL;
    options.glow = 0;
    Test.assertEqual(0x85ffc5, dial.accentColor(options));
    options.glow = 6;
    Test.assertEqual(0xff5447, dial.accentColor(options));
    for (var i=0; i<21; i++) {
        options.night = (1 + i/7) as FaceSettings.Night;
        options.glow = i%7;
        options.calendar = (i%4) as FaceSettings.Calendar;
        options.position = (i%4) as FaceSettings.Position;
        dial.paint(dc, date, options);
    }
    options.night = FaceSettings.DAYLIGHT;
    options.accent = 6;
    Test.assertEqual(0xffbb56, dial.accentColor(options));
    return true;
}

(:test)
function scheduleBoundaries(logger as Test.Logger) as Boolean {
    var options = new FaceOptions();
    options.style = FaceSettings.MINIMAL;
    options.trigger = FaceSettings.MANUAL;
    Test.assertEqual(FaceSettings.MINIMAL, NightSchedule.resolve(options, 720));
    options.trigger = FaceSettings.CUSTOM;
    options.startMinute = 1320;
    options.endMinute = 420;
    Test.assertEqual(FaceSettings.DAYLIGHT, NightSchedule.resolve(options, 1319));
    Test.assertEqual(FaceSettings.MINIMAL, NightSchedule.resolve(options, 1320));
    Test.assertEqual(FaceSettings.MINIMAL, NightSchedule.resolve(options, 0));
    Test.assertEqual(FaceSettings.MINIMAL, NightSchedule.resolve(options, 419));
    Test.assertEqual(FaceSettings.DAYLIGHT, NightSchedule.resolve(options, 420));
    options.style = FaceSettings.DAYLIGHT;
    Test.assertEqual(FaceSettings.DAYLIGHT, NightSchedule.resolve(options, 0));
    Test.assert(!NightSchedule.contains(720, 720, 720));
    Test.assert(NightSchedule.contains(720, 700, 780));
    Test.assert(!NightSchedule.contains(780, 700, 780));
    return true;
}

(:test)
function garminSchedules(logger as Test.Logger) as Boolean {
    Test.assertEqual(true, NightSchedule.solarWindow(1080, 64800, 21600));
    Test.assertEqual(false, NightSchedule.solarWindow(360, 64800, 21600));
    Test.assert(NightSchedule.solarWindow(0, null, 21600) == null);
    Test.assert(NightSchedule.solarWindow(0, 0, 0) == null);
    var early = new Time.Moment(21600);
    var late = new Time.Moment(79200);
    Test.assertEqual(true, NightSchedule.sleepWindow(60,late,early,null,null));
    Test.assertEqual(false, NightSchedule.sleepWindow(720,early,late,null,null));
    Test.assertEqual(true, NightSchedule.sleepWindow(60,null,null,new Time.Duration(79200),new Time.Duration(21600)));
    Test.assert(NightSchedule.sleepWindow(60,null,null,null,null) == null);
    Test.assertEqual(true, NightSchedule.solarWindow(720, 14694, 67006));
    Test.assertEqual(false, NightSchedule.solarWindow(1200, 14694, 67006));
    var options = new FaceOptions();
    options.style = FaceSettings.DATE_ONLY;
    options.trigger = FaceSettings.SOLAR;
    var mode = NightSchedule.resolve(options, 720);
    Test.assert(mode == FaceSettings.DATE_ONLY || mode == FaceSettings.DAYLIGHT);
    options.trigger = FaceSettings.SLEEP_PLAN;
    mode = NightSchedule.resolve(options, 720);
    Test.assert(mode == FaceSettings.DATE_ONLY || mode == FaceSettings.DAYLIGHT);
    return true;
}
