import Toybox.Lang;
import Toybox.Complications;
import Toybox.Time.Gregorian;
import Toybox.ActivityMonitor;
import Toybox.System;
import Toybox.Weather;
import Toybox.Math;

class FaceData {
    // Rebuild these regions only when the cached dial is redrawn.
    private var targets as Array<Array<Number>> = [];

    function clearTargets() as Void { targets=[]; }

    function target(kind as Complications.Type,x as Number,y as Number,w as Number,h as Number) as Void {
        if (kind!=Complications.COMPLICATION_TYPE_INVALID) { targets.add([kind,x,y,w,h]); }
    }

    function at(x as Number,y as Number) as Complications.Type or Null {
        for (var i=targets.size()-1;i>=0;i--) {
            var t=targets[i];
            var dx=x-t[1];
            var dy=y-t[2];
            if (Math.abs(dx)>t[3] || Math.abs(dy)>t[4]) { continue; }
            if (t[3]==t[4] && dx*dx+dy*dy>t[3]*t[3]) { continue; }
            return t[0] as Complications.Type;
        }
        return null;
    }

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
