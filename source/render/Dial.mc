import Toybox.Lang;
import Toybox.Math;
import Toybox.Time.Gregorian;
import Toybox.Graphics;
import Toybox.WatchUi;

class Dial {
    private const accents as Array<Number> = [0xee3915, 0xefb567, 0xff9135, 0xf9f6e6, 0x55d6c4, 0x86bcff];
    // Reconstruct each palette from a shared luminance map.
    private const bases as Array<Number> = [0xdabd8f, 0x000d0b, 0x010711, 0x040507, 0x140109, 0x010617, 0x353b42, 0xd1ae79, 0x001610, 0x8eb4c4, 0x020205, 0xd6d3ca, 0x050708];
    private const spans as Array<Number> = [0x253744, 0x026a49, 0x074772, 0x4a4f54, 0x83102c, 0x0b53b1, 0x727470, 0x2e434e, 0x075a39, 0x50463b, 0x232325, 0x292927, 0x2a2d30];
    private const plates as Array<ResourceId> = [
        Rez.Drawables.Texture0,
        Rez.Drawables.Texture1,
        Rez.Drawables.Texture2,
        Rez.Drawables.Texture3,
        Rez.Drawables.Texture4,
        Rez.Drawables.Texture5,
        Rez.Drawables.Texture6
    ];
    private var plate as Graphics.BitmapType or Null = null;
    private var plateId as ResourceId or Null = null;
    private var fonts as FaceFonts = new FaceFonts();
    private var data as FaceData;
    private var gauges as Gauges;

    function initialize(faceData as FaceData) {
        data = faceData;
        gauges = new Gauges(fonts, data);
    }

    private const themeAccents as Array<Number> = [
        0xff6629, 0xa1220f, 0xffbb56, 0x00568c, 0xff9066, 0xe32b17, 0xff452a
    ];
    private const glowColors as Array<Number> = [
        0x85ffc5, 0x70ffeb, 0x65dfff, 0xffcf80, 0xff855e, 0xff5447
    ];
    private const themeGlow as Array<Number> = [
        0xffcf80, 0x85ffc5, 0x81deff, 0xbcf5ff, 0xff855e, 0x65dfff,
        0xbcf5ff, 0xffcf80, 0x85ffc5, 0x65dfff, 0xff9462, 0xa8ff94, 0x70ffeb
    ];

    function accentColor(options as FaceOptions) as Number {
        if (options.night != FaceSettings.DAYLIGHT) {
            return options.glow == 0 ? themeGlow[options.theme] : glowColors[options.glow-1];
        }
        if (options.accent < accents.size()) { return accents[options.accent]; }
        return options.theme < FaceSettings.TITANIUM ? accents[0] : themeAccents[options.theme-6];
    }

    function paint(dc as Graphics.Dc, date as Gregorian.Info, options as FaceOptions) as Void {
        var night = options.night != FaceSettings.DAYLIGHT;
        var accent = accentColor(options);
        var ink = options.lightDial() ? Draw.INK : Draw.PAPER;
        if (options.theme == FaceSettings.OBSIDIAN) { ink = 0xffd1b0; }
        if (night) {
            ink = accent;
            nightPlate(dc, accent, options.night);
            if (options.night == FaceSettings.MINIMAL) { return; }
        } else {
            background(dc, options, ink);
        }
        var calendar = options.calendar;
        if (options.night == FaceSettings.DATE_ONLY && calendar == FaceSettings.NO_DATE) {
            calendar = FaceSettings.BOTH;
        }
        CalendarWindow.paint(dc, date, calendar, fonts.calendarFont, night ? ink : 0);
        if (options.night == FaceSettings.DATE_ONLY) { return; }
        gauges.configure(options.theme, accent, night, options.metal);
        header(dc, options, ink);
        indicators(dc, options, ink);
    }

    private function nightPlate(dc as Graphics.Dc, color as Number, mode as FaceSettings.Night) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        for (var i = 0; i < 60; i++) {
            if (i % 5 != 0) {
                if (mode != FaceSettings.MINIMAL) {
                    Draw.stroke(dc,227,227,i*6,215,220,1.5,color | 0x66000000);
                }
                continue;
            }
            for (var k = 0; k < (i == 0 ? 2 : 1); k++) {
                var x = i == 0 ? (k == 0 ? 220 : 234) : 227;
                Draw.stroke(dc,x,227,i*6,202,217,16,color | 0x0c000000);
                Draw.stroke(dc,x,227,i*6,202,217,12,color | 0x26000000);
                Draw.stroke(dc,x,227,i*6,203,216,8,color);
            }
        }
    }

    private function background(dc as Graphics.Dc, options as FaceOptions, ink as Number) as Void {
        var id = plates[options.texture];
        if (plate == null || plateId != id) {
            plate = WatchUi.loadResource(id) as Graphics.BitmapType;
            plateId = id;
        }
        var base = bases[options.theme];
        dc.setColor(Graphics.COLOR_WHITE, base);
        dc.clear();
        dc.drawBitmap2(0,0,plate as Graphics.BitmapType,{:tintColor => base + spans[options.theme]});
        if (options.rim) {
            dc.drawBitmap(0,0,WatchUi.loadResource(Rez.Drawables.Bezel) as Graphics.BitmapType);
        }
        var edge = options.rim ? 206 : 227;
        for (var i=0; i<60; i++) {
            if (i%5 != 0) {
                Draw.stroke(dc,227,227,i*6,edge-12,edge-5,2,ink);
                continue;
            }
            var dx = Math.sin(i*0.104719755);
            var dy = -Math.cos(i*0.104719755);
            for (var x=(i==0 ? -7 : 0); x<=7; x+=14) {
                var a = edge-30;
                var b = edge-6;
                Hands.facet(dc,dx,dy,[x-7,a,x-7,b,x+7,b,x+7,a],1,1,0x99000000);
                Hands.facet(dc,dx,dy,[x-6,a,x-6,b,x+6,b,x+6,a],1,0,FaceSettings.shadows[options.metal]);
                var side = dy < dx ? -1 : 1;
                var outer = x+side*6;
                var inner = x+side*3;
                var top = dx+dy < 0 ? b : a;
                var end = a+b-top;
                var shine = options.metal==4 ? 0x66ffffff : 0xdfffffff;
                Hands.facet(dc,dx,dy,[outer,a,outer,b,inner,b,inner,a],1,0,FaceSettings.highlights[options.metal]);
                Hands.facet(dc,dx,dy,[x-6,top,x+6,top,x+4,(top*7+end)/8,x-4,(top*7+end)/8],1,0,FaceSettings.highlights[options.metal]);
                Hands.facet(dc,dx,dy,[outer,top,outer,(top+end)/2,inner,(top*3+end)/4,inner,top],1,0,shine);
                Hands.facet(dc,dx,dy,[x-6,end,x+6,end,x+4,(end*11+top)/12,x-4,(end*11+top)/12],1,0,0x80000000);
                Hands.facet(dc,dx,dy,[x-3,a+3,x-3,b-3,x+3,b-3,x+3,a+3],1,0,ink);
            }
        }
    }

    private function header(dc as Graphics.Dc, options as FaceOptions, ink as Number) as Void {
        if (options.position == FaceSettings.TITLE) {
            Draw.calories(dc, 84, ink, data.calorieText, fonts.titleFont, options.night == FaceSettings.FULL);
        } else {
            Draw.label(dc, 227, 84, "M E R I D I A N", fonts.titleFont, ink);
        }
        var symbol = data.symbol;
        if (options.weather && symbol != null) {
            var width = dc.getTextWidthInPixels(data.temperature, fonts.calendarFont);
            WeatherIcon.paint(dc, 224 - width/2, 104, symbol, options.lightDial(), options.night == FaceSettings.FULL ? ink : 0);
            Draw.label(dc, 240, 103, data.temperature, fonts.calendarFont, ink);
        } else {
            Draw.label(dc, 227, 103, options.weather ? data.temperature : "SERIES 73", fonts.calendarFont, ink);
        }
    }

    private function indicators(dc as Graphics.Dc, options as FaceOptions, ink as Number) as Void {
        gauges.slot(dc, 130, 227, options.left, false);
        gauges.slot(dc, 324, 227, options.right, false);
        var rim = options.rim && options.night == FaceSettings.DAYLIGHT;
        var below = options.position == FaceSettings.BELOW && options.bottom != FaceSettings.CALORIES;
        var inside = options.position == FaceSettings.INSIDE && options.bottom != FaceSettings.CALORIES;
        if (inside && options.bottom == FaceSettings.OFF) {
            gauges.slot(dc, 227, 324, FaceSettings.CALORIES, false);
        } else {
            gauges.slot(dc, 227, below && rim ? 314 : 324, options.bottom, inside);
        }
        if (below) { Draw.calories(dc, rim ? 391 : 403, ink, data.calorieText, fonts.titleFont, options.night == FaceSettings.FULL); }
    }
}
