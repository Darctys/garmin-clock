import Toybox.Lang;
import Toybox.Time.Gregorian;
import Toybox.Graphics;

module CalendarWindow {
    const days as Array<String> = ["ВС", "ПН", "ВТ", "СР", "ЧТ", "ПТ", "СБ"];

    function paint(
        dc as Graphics.Dc,
        date as Gregorian.Info,
        calendar as FaceSettings.Calendar,
        calendarFont as Graphics.FontType
    ) as Void {
        if (calendar != FaceSettings.NO_DATE) {
            var w = calendar == FaceSettings.BOTH ? 92 : 52;
            var x = 227 - w/2;
            dc.setFill(0xc7bda7 | 0xff000000);
            dc.fillRoundedRectangle(x-2,120,w+4,35,5);
            dc.setFill(0x0c141c | 0xff000000);
            dc.fillRoundedRectangle(x-2,119,w+4,34,5);
            dc.setFill(0x847c70 | 0xff000000);
            dc.fillRoundedRectangle(x,121,w,30,3);
            dc.setFill(0xc6b89e | 0xff000000);
            dc.fillRoundedRectangle(x+1,123,w-2,28,2);
            dc.setFill(0xf5e9cf | 0xff000000);
            dc.fillRoundedRectangle(x+1,125,w-2,26,2);
            if (calendar == FaceSettings.BOTH) {
                dc.setFill(0xb2a58e | 0xff000000);
                dc.fillRectangle(227,124,1,27);
            }
            if (calendar != FaceSettings.DAY) {
                Draw.label(dc, calendar == FaceSettings.BOTH ? 204 : 227, 137, days[(date.day_of_week as Number) - 1], calendarFont, Draw.INK);
            }
            if (calendar != FaceSettings.WEEKDAY) {
                Draw.label(dc, calendar == FaceSettings.BOTH ? 250 : 227, 137, date.day.toString(), calendarFont, Draw.INK);
            }
        }
    }
}
