import Toybox.Lang;
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Math;

class Gauges {
    private var counter as Graphics.BitmapType or Null = null;
    private var fonts as FaceFonts;
    private var data as FaceData;
    private var accent as Number = Draw.INK;
    private var ink as Number = Draw.PAPER;
    private var metal as Number = 0;
    private var night as Boolean = false;
    private var counterTheme as Number = -1;
    private const counters as Array<ResourceId> = [
        Rez.Drawables.Counter6, Rez.Drawables.Counter7, Rez.Drawables.Counter8,
        Rez.Drawables.Counter9, Rez.Drawables.Counter10, Rez.Drawables.Counter11,
        Rez.Drawables.Counter12
    ];

    function configure(theme as Number, color as Number, isNight as Boolean, finish as Number) as Void {
        metal = finish;
        night = isNight;
        accent = color;
        var light = theme == FaceSettings.CHAMPAGNE || theme == FaceSettings.ICE_BLUE ||
                    theme == FaceSettings.REVERSE;
        ink = night ? color : (light ? Draw.INK : Draw.PAPER);
        if (!night && theme != counterTheme) {
            var id = theme < FaceSettings.TITANIUM ? Rez.Drawables.Counter : counters[theme-6];
            counter = WatchUi.loadResource(id) as Graphics.BitmapType;
            counterTheme = theme;
        }
    }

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
        if (night) {
            dc.setPenWidth(1);
            dc.setStroke(ink | 0x66000000);
            dc.drawCircle(x,y,61);
            for (var j = -12; j <= 12; j++) {
                var major = j % 3 == 0;
                Draw.stroke(dc,x,y,j*10,major ? 48 : 52,56,major ? 2.5 : 1.5,ink | 0x99000000);
            }
        } else {
            dc.drawBitmap(x - 64, y - 64, counter as Graphics.BitmapType);
            dc.setPenWidth(3);
            dc.setStroke(FaceSettings.shadows[metal] | 0xff000000);
            dc.drawCircle(x,y,62);
            dc.setPenWidth(1);
            dc.setStroke(FaceSettings.highlights[metal] | 0xff000000);
            dc.drawCircle(x,y,63);
            dc.setPenWidth(2);
            dc.setStroke(metal==4 ? 0x55ffffff : 0xbfffffff);
            dc.drawArc(x,y,62,Graphics.ARC_COUNTER_CLOCKWISE,108,146);
            dc.drawArc(x,y,62,Graphics.ARC_COUNTER_CLOCKWISE,298,316);
            dc.setStroke(0x77000000);
            dc.drawArc(x,y,62,Graphics.ARC_COUNTER_CLOCKWISE,205,257);
        }
        if (ratio != null) {
            var pos = ratio > 1 ? 1 : (ratio < 0 ? 0 : ratio);
            Draw.stroke(dc, x, y, pos * 240 - 120, 36, 59, 4, accent);
        }
        if (secondRow) {
            Draw.calories(dc, y+33, ink, data.calorieText, fonts.titleFont, night);
            y -= 12;
        }
        Draw.label(dc, x, y - 3, value, value.length() > 5 ? fonts.calendarFont : fonts.valueFont, ink);
    }

    private function drawUnit(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        id as FaceSettings.Metric,
        metric as MetricValue
    ) as Void {
        dc.setFill(ink | 0xff000000);
        if (id == FaceSettings.HEART) {
            dc.fillCircle(x-4, y-2, 4);
            dc.fillCircle(x+4, y-2, 4);
            dc.fillPolygon([[x-8,y-1],[x,y-3],[x+8,y-1],[x,y+7]]);
        } else if (id == FaceSettings.BATTERY) {
            dc.setPenWidth(2);
            dc.setStroke(0xff000000 | ink);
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
            Draw.label(dc, x, y, metric.unit, fonts.detailFont, ink);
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
