import Toybox.Lang;
import Toybox.Math;
import Toybox.Graphics;

module Draw {
    const PAPER as Number = 0xefdfbe;
    const INK as Number = 0x162433;

    function stroke(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        degrees as Numeric,
        start as Numeric,
        end as Numeric,
        width as Numeric,
        color as Number
    ) as Void {
        var angle = degrees * 0.017453293;
        var dx = Math.sin(angle);
        var dy = -Math.cos(angle);
        dc.setPenWidth(width);
        dc.setStroke((color & 0xff000000) != 0 ? color : (color | 0xff000000));
        dc.drawLine(x + start * dx, y + start * dy, x + end * dx, y + end * dy);
    }

    function disk(dc as Graphics.Dc, x as Number, y as Number, r as Numeric, color as Number) as Void {
        dc.setFill(color | 0xff000000);
        dc.fillCircle(x, y, r);
    }

    function label(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        value as String,
        font as Graphics.FontType,
        color as Number
    ) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, font, value, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function calories(
        dc as Graphics.Dc,
        y as Number,
        ink as Number,
        value as String,
        titleFont as Graphics.FontType,
        night as Boolean
    ) as Void {
        var x = 221 - dc.getTextWidthInPixels(value, titleFont)/2;
        dc.setFill(night ? (ink | 0x99000000) : ink == INK ? 0xffba410e : 0xffff963e);
        dc.fillPolygon([[x-6,y+1],[x-4,y-4],[x-2,y-1],[x,y-9],
            [x+5,y-2],[x+6,y+2],[x+4,y+6],[x,y+8],[x-4,y+6]]);
        dc.setFill(night ? (ink | 0xff000000) : 0xffffdf8a);
        dc.fillPolygon([[x-3,y+5],[x,y-1],[x+3,y+5],[x,y+7]]);
        label(dc, 235, y, value, titleFont, ink);
    }
}
