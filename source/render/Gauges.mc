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
    private var surface as Number = -1;
    private var ticks as Boolean = true;
    private var analog as Boolean = false;
    private var ring as Number = 2;
    private var theme as Number = 0;
    private var shared as Number = 0;
    private var lightDial as Boolean = false;
    private var fill as Number = 0;
    private const colors as Array<Number> = [0,0x101217,0xf4ecd6,0x102c47,0x082d24,0x383b40];
    private const themes as Array<Number> = [
        0x151c24,0x151c24,0x151c24,0x151c24,0x151c24,0x151c24,
        0x25282c,0xf4dba0,0x07241d,0xcae8f3,0x140f12,0x131518,0xf1ecd8
    ];

    function configure(options as FaceOptions, color as Number, isNight as Boolean) as Void {
        metal = options.metal;
        night = isNight;
        accent = color;
        ticks = night || options.subTicks==1;
        analog = !night && options.subMode==1;
        ring = options.subRing;
        theme = options.theme;
        shared = options.subColor;
        lightDial = options.lightDial();
        if (!night && surface != options.subSurface) {
            var id = options.subSurface==1 ? Rez.Drawables.Lathe : Rez.Drawables.Satin;
            counter = WatchUi.loadResource(id) as Graphics.BitmapType;
            surface = options.subSurface;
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
        id as FaceSettings.Metric,
        secondRow as Boolean
    ) as Void {
        var ratio = metric.ratio;
        var value = metric.value;
        if (night) {
            dc.setPenWidth(1);
            dc.setStroke(ink | 0x66000000);
            dc.drawCircle(x,y,61);
        } else {
            Draw.disk(dc,x,y,61,fill);
            dc.drawBitmap(x-64,y-64,counter as Graphics.BitmapType);
            if (ring>0) {
                var width = ring==1 ? 1 : (ring==2 ? 3 : 5);
                var r = ring==3 ? 61 : 62;
                dc.setPenWidth(width);
                dc.setStroke((ring==1 ? FaceSettings.highlights[metal] : FaceSettings.shadows[metal]) | 0xff000000);
                dc.drawCircle(x,y,r);
                dc.setPenWidth(1);
                dc.setStroke(FaceSettings.highlights[metal] | 0xff000000);
                if (ring>1) { dc.drawCircle(x,y,63); }
                dc.setPenWidth(width);
                dc.setStroke(metal==4 ? 0x55ffffff : 0xbfffffff);
                dc.drawArc(x,y,r,Graphics.ARC_COUNTER_CLOCKWISE,108,146);
                dc.drawArc(x,y,r,Graphics.ARC_COUNTER_CLOCKWISE,298,316);
                dc.setStroke(0x77000000);
                dc.drawArc(x,y,r,Graphics.ARC_COUNTER_CLOCKWISE,205,257);
            }
        }
        if (ticks) {
            for (var j=-12; j<=12; j++) {
                var major = j%3==0;
                Draw.stroke(dc,x,y,j*10,major ? 48 : 52,56,major ? 2.5 : 1.5,ink | (night ? 0x99000000 : 0xdf000000));
            }
        }
        if (ratio != null) {
            var pos = ratio > 1 ? 1 : (ratio < 0 ? 0 : ratio);
            var angle = pos*240-120;
            if (analog && !secondRow) {
                var heart = id==FaceSettings.HEART;
                Draw.label(dc,x-28,y+32,heart ? "30" : "0",fonts.detailFont,ink);
                Draw.label(dc,x+28,y+32,heart ? "200" : "100",fonts.detailFont,ink);
                Draw.stroke(dc,x,y,angle,-7,53,5,ink);
                Draw.stroke(dc,x,y,angle,-7,53,3,accent);
                Draw.disk(dc,x,y,6,ink);
                Draw.disk(dc,x,y,4,accent);
                return;
            }
            Draw.stroke(dc,x,y,angle,36,59,4,accent);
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
        secondRow as Boolean,
        background as Number
    ) as Void {
        var choice = background==0 ? shared : background;
        if (choice==6) { choice = lightDial ? 1 : 2; }
        fill = choice==0 ? themes[theme] : colors[choice];
        ink = night ? accent : ((fill & 0x800000)!=0 ? Draw.INK : Draw.PAPER);
        if (id == FaceSettings.OFF) { return; }
        data.target(MetricTarget.types[id],x,y,64,64);
        if (secondRow) { data.target(MetricTarget.types[FaceSettings.CALORIES],x,y+35,48,15); }
        var metric = new MetricValue(id, data);
        gauge(dc, x, y, metric, id, secondRow);
        drawUnit(dc, x, y + (secondRow ? 10 : 22), id, metric);
    }
}
