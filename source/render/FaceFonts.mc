import Toybox.Lang;
import Toybox.Graphics;

class FaceFonts {
    var titleFont as Graphics.FontType = Graphics.FONT_TINY;
    var valueFont as Graphics.FontType = Graphics.FONT_SMALL;
    var detailFont as Graphics.FontType = Graphics.FONT_XTINY;
    var calendarFont as Graphics.FontType = Graphics.FONT_TINY;

    private function sizedFont(size as Number, fallback as Graphics.FontType) as Graphics.FontType {
        if (Graphics has :getVectorFont) {
            var face = Graphics.getVectorFont({:face => "RobotoMedium", :size => size});
            if (face != null) { return face; }
        }
        return fallback;
    }

    function initialize() {
        titleFont = sizedFont(19, titleFont);
        valueFont = sizedFont(26, valueFont);
        detailFont = sizedFont(14, detailFont);
        calendarFont = sizedFont(20, calendarFont);
    }
}
