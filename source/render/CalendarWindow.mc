import Toybox.Lang;
import Toybox.Time.Gregorian;
import Toybox.Graphics;

module CalendarWindow {
    const days as Array<String> = ["ВС", "ПН", "ВТ", "СР", "ЧТ", "ПТ", "СБ"];

    function paint(
        dc as Graphics.Dc,
        date as Gregorian.Info,
        calendar as FaceSettings.Calendar,
        calendarFont as Graphics.FontType,
        metal as Number,
        glow as Number
    ) as Void {
        if (calendar != FaceSettings.NO_DATE) {
            var w = calendar == FaceSettings.BOTH ? 92 : 52;
            var x = 227 - w/2;
            var ink = glow == 0 ? Draw.INK : glow;
            if (glow != 0) {
                dc.setStroke(glow | 0x99000000);
                dc.setPenWidth(1);
                dc.drawRoundedRectangle(x,120,w,34,3);
            } else {
                // A polished outer lip and a recessed paper date wheel.
                dc.setFill(0x66000000);
                dc.fillRoundedRectangle(x-3,120,w+8,38,6);
                dc.setFill(0xff11151a);
                dc.fillRoundedRectangle(x-4,118,w+8,37,5);
                dc.setFill(Hands.finish(metal));
                dc.fillRoundedRectangle(x-3,119,w+6,35,4);
                dc.setFill(FaceSettings.highlights[metal] | 0xff000000);
                dc.fillPolygon([[x,119],[x+w,119],[x+w-3,121],[x+3,121]]);
                dc.setFill(0x75000000);
                dc.fillPolygon([[x,154],[x+w,154],[x+w-3,152],[x+3,152]]);
                dc.setFill(0xff191c20);
                dc.fillRoundedRectangle(x,122,w,29,2);
                dc.setFill(0xff978875);
                dc.fillRoundedRectangle(x+1,123,w-2,27,2);
                dc.setFill(0xffd7c7aa);
                dc.fillRoundedRectangle(x+2,124,w-3,26,2);
                dc.setFill(0xfff5e9cf);
                dc.fillRoundedRectangle(x+2,126,w-3,24,2);
            }
            if (calendar == FaceSettings.BOTH) {
                dc.setFill(glow == 0 ? 0xffb2a58e : (glow | 0x66000000));
                dc.fillRectangle(227,124,1,27);
            }
            if (calendar != FaceSettings.DAY) {
                Draw.label(dc, calendar == FaceSettings.BOTH ? 204 : 227, 137, days[(date.day_of_week as Number) - 1], calendarFont, ink);
            }
            if (calendar != FaceSettings.WEEKDAY) {
                Draw.label(dc, calendar == FaceSettings.BOTH ? 250 : 227, 137, date.day.toString(), calendarFont, ink);
            }
        }
    }
}
