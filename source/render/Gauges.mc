import Toybox.Lang;
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Math;

class Gauges {
    private var counter as Graphics.BitmapType or Null = null;
    private var fonts as FaceFonts;
    private var data as FaceData;
    var accent as Number = Draw.INK;

    function initialize(faceFonts as FaceFonts, faceData as FaceData) {
        fonts = faceFonts;
        data = faceData;
    }

    private function gauge(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        metric as MetricValue,
        secondRow as Boolean
    ) as Void {
        var ratio = metric.ratio;
        var value = metric.value;
        if (counter == null) {
            counter = WatchUi.loadResource(Rez.Drawables.Counter) as Graphics.BitmapType;
        }
        dc.drawBitmap(x - 64, y - 64, counter);
        if (ratio != null) {
            var pos = ratio > 1 ? 1 : (ratio < 0 ? 0 : ratio);
            Draw.stroke(dc, x, y, pos * 240 - 120, 36, 59, 4, accent);
        }
        if (secondRow) {
            Draw.calories(dc, y+33, Draw.PAPER, data.calorieText, fonts.titleFont);
            y -= 12;
        }
        Draw.label(dc, x, y - 3, value, value.length() > 5 ? fonts.calendarFont : fonts.valueFont, Draw.PAPER);
    }

    private function drawUnit(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        id as FaceSettings.Metric,
        metric as MetricValue
    ) as Void {
        dc.setFill(Draw.PAPER | 0xff000000);
        if (id == FaceSettings.HEART) {
            dc.fillCircle(x-4, y-2, 4);
            dc.fillCircle(x+4, y-2, 4);
            dc.fillPolygon([[x-8,y-1],[x,y-3],[x+8,y-1],[x,y+7]]);
        } else if (id == FaceSettings.BATTERY) {
            dc.setPenWidth(2);
            dc.setStroke(0xff000000 | Draw.PAPER);
            dc.drawRoundedRectangle(x-10,y-5,17,10,2);
            dc.fillRectangle(x+9,y-2,2,5);
            var ratio = metric.ratio;
            if (data.charge >= 8 && ratio != null) {
                dc.fillRectangle(x-7,y-2,Math.round(12 * ratio),5);
            }
        } else if (id == FaceSettings.STEPS) {
            for (var i = 0; i < 2; i++) {
                var a = x + (i == 0 ? -4 : 4);
                var b = y + (i == 0 ? -4 : 0);
                dc.fillRoundedRectangle(a-3,b-5,6,9,3);
                dc.fillRoundedRectangle(a-2,b+5,4,4,2);
            }
        } else {
            Draw.label(dc, x, y, metric.unit, fonts.detailFont, Draw.PAPER);
        }
    }

    function slot(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        id as FaceSettings.Metric,
        secondRow as Boolean
    ) as Void {
        if (id == FaceSettings.OFF) { return; }
        var metric = new MetricValue(id, data);
        gauge(dc, x, y, metric, secondRow);
        drawUnit(dc, x, y + (secondRow ? 10 : 22), id, metric);
    }
}
