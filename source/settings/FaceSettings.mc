import Toybox.Lang;
import Toybox.Application.Properties;
import Toybox.WatchUi;

// Numeric values match the persisted keys in resources/preferences.xml.
module FaceSettings {
    enum Metric { OFF = 0, HEART, BATTERY, STEPS, DISTANCE, CALORIES, FLOORS, WEATHER }
    enum Position { HIDDEN = 0, BELOW, INSIDE, TITLE }
    enum Calendar { NO_DATE = 0, DAY, BOTH, WEEKDAY }
    const ACTIVE as Number = 1;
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
    var theme as Number;
    var accent as Number;
    var rim as Boolean;
    var left as FaceSettings.Metric;
    var right as FaceSettings.Metric;
    var bottom as FaceSettings.Metric;
    var weather as Boolean;
    var position as FaceSettings.Position;
    var calorieType as Number;
    var calendar as FaceSettings.Calendar;
    var seconds as Boolean;

    function initialize() {
        theme = Properties.getValue("DialColor") as Number;
        accent = Properties.getValue("Accent") as Number;
        rim = Properties.getValue("Rim") as Boolean;
        left = Properties.getValue("Left") as FaceSettings.Metric;
        right = Properties.getValue("Right") as FaceSettings.Metric;
        bottom = Properties.getValue("Bottom") as FaceSettings.Metric;
        weather = Properties.getValue("TopWeather") as Boolean;
        position = Properties.getValue("CaloriesPosition") as FaceSettings.Position;
        calorieType = Properties.getValue("CalorieType") as Number;
        calendar = Properties.getValue("Calendar") as FaceSettings.Calendar;
        seconds = Properties.getValue("Seconds") as Boolean;
    }

    function shows(metric as FaceSettings.Metric) as Boolean {
        return left == metric || right == metric || bottom == metric;
    }
}
