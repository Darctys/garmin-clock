import Toybox.Lang;
import Toybox.Time.Gregorian;
import Toybox.Graphics;
import Toybox.WatchUi;

class Dial {
    private const accents as Array<Number> = [0xee3915, 0xefb567, 0xff9135, 0xf9f6e6, 0x55d6c4, 0x86bcff];
    private const plates as Array<ResourceId> = [
        Rez.Drawables.Ivory, Rez.Drawables.Rim,
        Rez.Drawables.Palette0, Rez.Drawables.Palette1,
        Rez.Drawables.Palette2, Rez.Drawables.Palette3,
        Rez.Drawables.Palette4, Rez.Drawables.Palette5,
        Rez.Drawables.Palette6, Rez.Drawables.Palette7,
        Rez.Drawables.Palette8, Rez.Drawables.Palette9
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

    function accentColor(index as Number) as Number {
        return accents[index];
    }

    function paint(dc as Graphics.Dc, date as Gregorian.Info, options as FaceOptions) as Void {
        var ink = options.theme == 0 ? Draw.INK : Draw.PAPER;
        gauges.accent = accentColor(options.accent);
        background(dc, options.theme, options.rim);
        header(dc, options, ink);
        CalendarWindow.paint(dc, date, options.calendar, fonts.calendarFont);
        indicators(dc, options, ink);
    }

    private function background(dc as Graphics.Dc, theme as Number, rim as Boolean) as Void {
        var id = plates[theme * 2 + (rim ? 1 : 0)];
        if (plate == null || plateId != id) {
            plate = WatchUi.loadResource(id) as Graphics.BitmapType;
            plateId = id;
        }
        dc.drawBitmap(0, 0, plate);
    }

    private function header(dc as Graphics.Dc, options as FaceOptions, ink as Number) as Void {
        if (options.position == FaceSettings.TITLE) {
            Draw.calories(dc, 84, ink, data.calorieText, fonts.titleFont);
        } else {
            Draw.label(dc, 227, 84, "M E R I D I A N", fonts.titleFont, ink);
        }
        var symbol = data.symbol;
        if (options.weather && symbol != null) {
            var width = dc.getTextWidthInPixels(data.temperature, fonts.calendarFont);
            WeatherIcon.paint(dc, 224 - width/2, 104, symbol, options.theme == 0);
            Draw.label(dc, 240, 103, data.temperature, fonts.calendarFont, ink);
        } else {
            Draw.label(dc, 227, 103, options.weather ? data.temperature : "SERIES 73", fonts.calendarFont, ink);
        }
    }

    private function indicators(dc as Graphics.Dc, options as FaceOptions, ink as Number) as Void {
        gauges.slot(dc, 130, 227, options.left, false);
        gauges.slot(dc, 324, 227, options.right, false);
        var below = options.position == FaceSettings.BELOW && options.bottom != FaceSettings.CALORIES;
        var inside = options.position == FaceSettings.INSIDE && options.bottom != FaceSettings.CALORIES;
        if (inside && options.bottom == FaceSettings.OFF) {
            gauges.slot(dc, 227, 324, FaceSettings.CALORIES, false);
        } else {
            gauges.slot(dc, 227, below && options.rim ? 314 : 324, options.bottom, inside);
        }
        if (below) { Draw.calories(dc, options.rim ? 391 : 403, ink, data.calorieText, fonts.titleFont); }
    }
}
