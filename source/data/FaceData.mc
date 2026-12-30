import Toybox.Lang;
import Toybox.Time.Gregorian;
import Toybox.ActivityMonitor;
import Toybox.System;
import Toybox.Weather;
import Toybox.Math;

class FaceData {
    var steps as Number or Null;
    var distance as Number or Null;
    var floorsClimbed as Number or Null;
    private var total as Number or Null;
    var temperature as String = "--";
    var symbol as WeatherSymbols.WeatherSymbol or Null = null;
    var calorieText as String = "--";
    var bpm as Number or Null = null;
    var goal as Number = 10000;
    var charge as Number = 0;
    private var weatherKey as Number = -1;

    function refresh(
        date as Gregorian.Info,
        key as Number,
        options as FaceOptions,
        newMinute as Boolean
    ) as Void {
        if (newMinute) { readData(); }
        if (options.position != FaceSettings.HIDDEN || options.shows(FaceSettings.CALORIES)) {
            calorieText = Calories.format(total, date, options.calorieType);
        }
        if ((options.weather || options.shows(FaceSettings.WEATHER)) && weatherKey != key) {
            readWeather();
            weatherKey = key;
        }
    }

    private function readWeather() as Void {
        var current = Weather.getCurrentConditions();
        temperature = "--";
        symbol = current == null ? null : WeatherSymbols.fromCondition(current.condition);
        var degrees = current == null ? null : current.temperature;
        if (degrees != null) {
            temperature = Math.round(degrees).toNumber().toString() + "°C";
        }
    }

    private function readData() as Void {
        var info = ActivityMonitor.getInfo();
        total = info.calories;
        steps = info.steps;
        distance = info.distance;
        floorsClimbed = info.floorsClimbed;
        var target = info.stepGoal;
        if (target != null && target > 0) {
            goal = target;
        }
        charge = System.getSystemStats().battery.toNumber();
        var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
        var rate = sample == null ? null : sample.heartRate;
        bpm = rate != null && rate != ActivityMonitor.INVALID_HR_SAMPLE && rate > 0 ? rate : null;
    }
}
