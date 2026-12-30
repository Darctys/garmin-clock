import Toybox.Lang;
// Formatting and scale are shared by all three subdials.
class MetricValue {
    var value as String = "--";
    var unit as String = "";
    var ratio as Float or Null = null;

    function initialize(id as FaceSettings.Metric, data as FaceData) {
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
        }
    }
}
