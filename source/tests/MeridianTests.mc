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
    for (var i = 0; i < 12; i++) {
        options.theme = i / 2;
        options.rim = i % 2 == 1;
        options.position = (i % 4) as FaceSettings.Position;
        options.calendar = (i % 4) as FaceSettings.Calendar;
        options.left = (i % 8) as FaceSettings.Metric;
        options.bottom = i == 2 ? FaceSettings.OFF : FaceSettings.STEPS;
        data.refresh(date, 0, options, i == 0);
        dial.paint(dc, date, options);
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
