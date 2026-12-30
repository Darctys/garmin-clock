import Toybox.Lang;
import Toybox.System;
import Toybox.Math;
import Toybox.Graphics;

module Hands {
    const maps as Array<ResourceId> = [
        Rez.Drawables.Metal0, Rez.Drawables.Metal1, Rez.Drawables.Metal2,
        Rez.Drawables.Metal3, Rez.Drawables.Metal4
    ];
    function finish(metal as Number) as Graphics.BitmapTexture {
        return new Graphics.BitmapTexture({:bitmap=>maps[metal], :offsetX=>0, :offsetY=>0});
    }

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
        dc.setFill((color & 0xff000000) != 0 ? color : (color | 0xff000000));
        dc.fillPolygon([
            [bx + left*dy, by - left*dx], [sx + left*dy, sy - left*dx],
            [cx + tip*dx, cy + tip*dy],
            [sx - right*dy, sy + right*dx], [bx - right*dy, by + right*dx]
        ]);
    }

    function hand(dc as Graphics.Dc, angle as Numeric, radius as Number, sleeping as Boolean, options as FaceOptions, glow as Number, polish as Graphics.BitmapTexture or Null) as Void {
        var dx = Math.sin(angle * 0.017453293);
        var dy = -Math.cos(angle * 0.017453293);
        var s = radius - 22;
        if (sleeping) {
            blade(dc,dx,dy,-16,s,radius,4,4,0,glow == 0 ? 0x999999 : glow);
            return;
        }
        if (glow != 0) {
            blade(dc,dx,dy,-10,s,radius,10,10,0,glow | 0x10000000);
            blade(dc,dx,dy,-10,s,radius,7,7,0,glow | 0x26000000);
            blade(dc,dx,dy,-10,s,radius,5,5,0,0x081417);
            blade(dc,dx,dy,9,s,radius-3,3.7,3.7,0,glow);
            return;
        }
        var r = radius;
        var style = options.handStyle;
        var body = [] as Array<Number>;
        var insert = [] as Array<Number>;
        if (style == 0) { // Dauphine
            body = [0,-15,6,-15,10,23,0,r];
            insert = [0,23,4,23,0,r-19];
        } else if (style == 1) { // Baton
            body = [0,-16,5,-16,5,r-5,0,r];
            insert = [0,14,2,14,2,r-9,0,r-9];
        } else if (style == 2) { // Sword
            body = [0,-15,4,-15,6,19,10,r-31,0,r];
            insert = [0,20,3,20,6,r-31,0,r-10];
        } else if (style == 3) { // Skeleton
            body = [0,-14,6,-14,8,r-25,0,r,0,r-27,4,r-27,3,16,0,16];
            insert = [0,r-23,4,r-23,0,r-8];
        } else if (style == 4) { // Leaf
            body = [0,-14,3,-14,3,12,7,r*3/10,10,r/2,10,r*6/10,9,r*7/10,6,r*84/100,0,r];
            insert = [0,22,4,r*4/10,5,r*6/10,4,r*7/10,0,r-17];
        } else { // Cathedral
            body = [0,-16,4,-16,5,18,9,r-44,13,r-34,10,r-24,4,r-17,0,r];
            insert = [0,18,3,18,6,r-46,0,r-46];
        }
        var lume = options.lightDial() && options.metal != 4 ? Draw.INK : 0xfff1ca;
        for (var side=-1; side<=1; side+=2) {
            // Feather the cast shadow in the cached minute layer.
            facet(dc,dx,dy,body,side,4,0x16000000);
            facet(dc,dx,dy,body,side,3,0x2a000000);
            facet(dc,dx,dy,body,side,2,0x40000000);
            facet(dc,dx,dy,body,side,1,0x48000000);
        }
        var lit = dy < dx ? -1 : 1;
        // The highlight follows the bevel as the hand rotates under fixed light.
        var glint = (dx-dy)*(dx-dy)*0.5;
        var strength = options.lighting==0 ? 0 : (options.lighting==1 ? 90 : 148);
        var alpha = options.metal==4 ? 55 : 105;
        var shine = Graphics.createColor(alpha+(strength*glint).toNumber(),255,255,255);
        for (var side=-1; side<=1; side+=2) {
            if (polish != null) {
                facet(dc,dx,dy,body,side,0,polish);
                facet(dc,dx,dy,body,side,0,side==lit ? 0x22ffffff : 0x59000000);
            }
            // Trace the outer bevel up to the tip, including open hands.
            dc.setPenWidth(1.2);
            dc.setStroke(side==lit ? shine : 0x80000000);
            for (var j=2; j<body.size()-2; j+=2) {
                var x = side*body[j];
                var y = body[j+1];
                var nx = side*body[j+2];
                var ny = body[j+3];
                dc.drawLine(227+dx*y-dy*x,227+dy*y+dx*x,227+dx*ny-dy*nx,227+dy*ny+dx*nx);
                if (ny == r) { break; }
            }
            facet(dc,dx,dy,insert,side,0,lume);
            if (style == 5) {
                facet(dc,dx,dy,[1,r-42,6,r-42,10,r-34,7,r-25,1,r-20],side,0,lume);
            }
        }
    }

    // Local coordinates alternate transverse distance and distance along the hand.
    function facet(dc as Graphics.Dc, dx as Decimal, dy as Decimal, profile as Array<Number>,
                   side as Number, offset as Number, color as Number or Graphics.BitmapTexture) as Void {
        var points = [] as Array<[Numeric, Numeric]>;
        for (var i=0; i<profile.size(); i+=2) {
            var x = side*profile[i];
            var y = profile[i+1];
            points.add([227+offset+dx*y-dy*x,227+offset*1.5+dy*y+dx*x]);
        }
        if (color instanceof Graphics.BitmapTexture) { dc.setFill(color); }
        else { dc.setFill((color & 0xff000000) != 0 ? color : (color | 0xff000000)); }
        dc.fillPolygon(points);
    }

    function paint(dc as Graphics.Dc, clock as System.ClockTime, sleeping as Boolean, options as FaceOptions, glow as Number) as Void {
        var polish = sleeping || glow!=0 ? null : finish(options.metal);
        hand(dc, clock.hour * 30 + clock.min * 0.5, 112, sleeping, options, glow, polish);
        hand(dc, clock.min * 6, 185, sleeping, options, glow, polish);
    }

    function seconds(dc as Graphics.Dc, angle as Numeric, accent as Number) as Void {
        Draw.stroke(dc, 228, 229, angle, -44, 188, 4, Graphics.createColor(64,0,0,0));
        Draw.stroke(dc, 227, 227, angle, -45, 188, 2, accent);
        Draw.stroke(dc, 227, 227, angle, -44, -27, 4, accent);
    }

    function pivot(dc as Graphics.Dc, accent as Number, metal as Number, night as Boolean) as Void {
        Draw.disk(dc, 227, 227, 10, Draw.INK);
        Draw.disk(dc, 227, 227, 8, night ? accent : FaceSettings.highlights[metal]);
        if (!night) {
            dc.setPenWidth(1.5);
            dc.setStroke(0xdfffffff);
            dc.drawArc(227,227,8,Graphics.ARC_COUNTER_CLOCKWISE,95,160);
        }
        Draw.disk(dc, 227, 227, 6, night ? Draw.INK : accent);
        Draw.disk(dc, 227, 227, 2, night ? accent : Draw.INK);
    }
}
