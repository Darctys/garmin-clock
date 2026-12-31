import Toybox.Lang;
import Toybox.Complications;
import Toybox.Math;
import Toybox.UserProfile;
import Toybox.System;
// Formatting and scale are shared by all three subdials.
class MetricValue {
    var value as String = "--";
    var unit as String = "";
    var ratio as Float or Null = null;

    function initialize(id as FaceSettings.Metric, data as FaceData) {
        if (id==FaceSettings.OFF || id>FaceSettings.BREATH) { return; }
        switch (id) {
            case FaceSettings.HEART:
                var bpm = data.bpm;
                if (bpm != null) {
                    value = bpm.toString();
                    ratio = (bpm - 30) / 170.0;
                }
                break;
            case FaceSettings.BATTERY:
                value = data.charge.toString() + "%";
                ratio = data.charge / 100.0;
                break;
            case FaceSettings.STEPS:
                var steps = data.steps;
                if (steps != null) {
                    value = steps.toString();
                    ratio = steps.toFloat() / data.goal;
                }
                break;
            case FaceSettings.DISTANCE:
                unit = "KM";
                var distance = data.distance;
                if (distance != null) {
                    value = (distance / 100000.0).format("%.1f");
                }
                break;
            case FaceSettings.CALORIES:
                unit = "KCAL";
                value = data.calorieText;
                break;
            case FaceSettings.FLOORS:
                unit = "FLOORS";
                var floorsClimbed = data.floorsClimbed;
                if (floorsClimbed != null) { value = floorsClimbed.toString(); }
                break;
            case FaceSettings.WEATHER:
                unit = "TEMP";
                value = data.temperature;
                break;
            default:
                extra(id,data);
        }
    }

    function extra(id as FaceSettings.Metric,data as FaceData) as Void {
        var names=["BODY","СТРЕСС","ПОКОЙ","SpO2","ВОССТ","МИН","СОН","М","гПа","ВОСХОД","ЗАКАТ","ДО ЦЕЛИ","ДНЕЙ","ВД/МИН"];
        unit=names[id-8];
        try {
            if (id==FaceSettings.REMAIN) {
                var steps=data.steps;
                if (steps!=null) { value=(steps>=data.goal ? 0 : data.goal-steps).toString(); }
                return;
            }
            if (id==FaceSettings.DAYS) {
                var days=System.getSystemStats().batteryInDays;
                if (days>=0) { value=days.format("%.1f"); }
                return;
            }
            if (id==FaceSettings.REST_HR) {
                var rest=UserProfile.getProfile().restingHeartRate;
                if (rest!=null && rest>0) { value=rest.toString(); }
                return;
            }
            var raw=Complications.getComplication(new Complications.Id(MetricTarget.types[id])).value;
            if (!(raw instanceof Number || raw instanceof Float)) { return; }
            var n=Math.round(raw.toFloat()).toNumber();
            if (n<0 && id!=FaceSettings.ALTITUDE) { return; }
            if (id==FaceSettings.PRESSURE) { n=Math.round(n/100.0).toNumber(); }
            if (id==FaceSettings.SUNRISE || id==FaceSettings.SUNSET || id==FaceSettings.RECOVERY) {
                if (id!=FaceSettings.RECOVERY) { n=n/60; }
                value=(n/60).format("%02d")+":"+(n%60).format("%02d");
            } else {
                value=n.toString()+(id==FaceSettings.OXYGEN ? "%" : "");
                if (id==FaceSettings.BODY || id==FaceSettings.STRESS || id==FaceSettings.SLEEP_SCORE || id==FaceSettings.OXYGEN) {
                    ratio=n/100.0;
                }
            }
        } catch (e instanceof Lang.Exception) {
            value="--";
        }
    }
}

// Keep data reads and navigation on the same Garmin complication IDs.
module MetricTarget {
    const types as Array<Complications.Type> = [
        Complications.COMPLICATION_TYPE_INVALID,
        Complications.COMPLICATION_TYPE_HEART_RATE,
        Complications.COMPLICATION_TYPE_BATTERY,
        Complications.COMPLICATION_TYPE_STEPS,
        Complications.COMPLICATION_TYPE_STEPS,
        Complications.COMPLICATION_TYPE_CALORIES,
        Complications.COMPLICATION_TYPE_FLOORS_CLIMBED,
        Complications.COMPLICATION_TYPE_CURRENT_WEATHER,
        Complications.COMPLICATION_TYPE_BODY_BATTERY,Complications.COMPLICATION_TYPE_STRESS,
                Complications.COMPLICATION_TYPE_HEART_RATE,Complications.COMPLICATION_TYPE_PULSE_OX,
                Complications.COMPLICATION_TYPE_RECOVERY_TIME,Complications.COMPLICATION_TYPE_INTENSITY_MINUTES,
                Complications.COMPLICATION_TYPE_SLEEP_SCORE,Complications.COMPLICATION_TYPE_ALTITUDE,
                Complications.COMPLICATION_TYPE_SEA_LEVEL_PRESSURE,Complications.COMPLICATION_TYPE_SUNRISE,
                Complications.COMPLICATION_TYPE_SUNSET,Complications.COMPLICATION_TYPE_STEPS,
                Complications.COMPLICATION_TYPE_BATTERY,Complications.COMPLICATION_TYPE_RESPIRATION_RATE
    ];
}
