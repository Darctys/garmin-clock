import Toybox.Lang;
import Toybox.System;
import Toybox.Math;
import Toybox.Graphics;

module Hands {
    function blade(
        dc as Graphics.Dc,
        dx as Decimal,
        dy as Decimal,
        base as Number,
        shoulder as Number,
        tip as Number,
        left as Numeric,
        right as Numeric,
        offset as Numeric,
        color as Number
    ) as Void {
        var cx = 227 + offset;
        var cy = 227 + offset * 1.5;
        var sx = cx + shoulder * dx;
        var sy = cy + shoulder * dy;
        var bx = cx + base * dx;
        var by = cy + base * dy;
        dc.setFill(offset > 0 ? color : (color | 0xff000000));
        dc.fillPolygon([
            [bx + left*dy, by - left*dx], [sx + left*dy, sy - left*dx],
            [cx + tip*dx, cy + tip*dy],
            [sx - right*dy, sy + right*dx], [bx - right*dy, by + right*dx]
        ]);
    }

    function hand(dc as Graphics.Dc, angle as Numeric, radius as Number, sleeping as Boolean) as Void {
        var dx = Math.sin(angle * 0.017453293);
        var dy = -Math.cos(angle * 0.017453293);
        var s = radius - 22;
        if (sleeping) {
            blade(dc,dx,dy,-16,s,radius,4,4,0,0x999999);
            return;
        }
        blade(dc,dx,dy,-19,s,radius+2,9,9,3,Graphics.createColor(24,0,0,0));
        blade(dc,dx,dy,-18,s,radius+1,8,8,2.5,Graphics.createColor(38,0,0,0));
        blade(dc,dx,dy,-18,s,radius,7,7,2,Graphics.createColor(64,0,0,0));
        blade(dc,dx,dy,-18,s,radius,6.5,6.5,0,0x080e16);
        blade(dc,dx,dy,-17,s,radius-3,5.4,5.4,0,0x838992);
        blade(dc,dx,dy,-17,s,radius-3,5.4,0,0,0xfff9ea);
        blade(dc,dx,dy,17,s-2,radius-10,3.6,3.6,0,0x514e49);
        blade(dc,dx,dy,19,s-3,radius-13,2.7,2.7,0,0xfff1ca);
    }

    function paint(dc as Graphics.Dc, clock as System.ClockTime, sleeping as Boolean) as Void {
        hand(dc, clock.hour * 30 + clock.min * 0.5, 112, sleeping);
        hand(dc, clock.min * 6, 185, sleeping);
    }

    function seconds(dc as Graphics.Dc, angle as Numeric, accent as Number) as Void {
        Draw.stroke(dc, 228, 229, angle, -44, 188, 4, Graphics.createColor(64,0,0,0));
        Draw.stroke(dc, 227, 227, angle, -45, 188, 2, accent);
        Draw.stroke(dc, 227, 227, angle, -44, -27, 4, accent);
    }

    function pivot(dc as Graphics.Dc, accent as Number) as Void {
        Draw.disk(dc, 227, 227, 10, Draw.INK);
        Draw.disk(dc, 227, 227, 8, 0xc8c2b5);
        Draw.disk(dc, 227, 227, 6, accent);
        Draw.disk(dc, 227, 227, 2, Draw.INK);
    }
}
