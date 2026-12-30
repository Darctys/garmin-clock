import Toybox.Lang;
import Toybox.Graphics;
import Toybox.Math;
import Toybox.WatchUi;

module LayoutArt {
    const moons as Array<ResourceId> = [Rez.Drawables.Moon0,Rez.Drawables.Moon1,Rez.Drawables.Moon2,
        Rez.Drawables.Moon3,Rez.Drawables.Moon4];
    const movements as Array<ResourceId> = [Rez.Drawables.Movement0,Rez.Drawables.Movement1,
        Rez.Drawables.Movement2,Rez.Drawables.Movement3,Rez.Drawables.Movement4];

    function movement(dc as Graphics.Dc, metal as Number) as Void {
        dc.drawBitmap(147,245,WatchUi.loadResource(movements[metal]) as Graphics.BitmapType);
    }

    // Mean lunation from the new moon of 2000-01-06 18:14 UTC.
    function phase(seconds as Number) as Float {
        var elapsed = (seconds-947182440)%2551443;
        if (elapsed<0) { elapsed+=2551443; }
        return elapsed/2551443.0;
    }

    function lunarText(fraction as Float) as String {
        var names = ["НОВОЛУНИЕ","РАСТЁТ","I ЧЕТВ.","РАСТЁТ","ПОЛНОЛУНИЕ","УБЫВАЕТ","III ЧЕТВ.","УБЫВАЕТ"];
        var index = Math.round(fraction*8).toNumber()%8;
        var percent = Math.round(50-50*Math.cos(fraction*6.2831853)).toNumber();
        if (index%2==0 && Math.abs(fraction*8-Math.round(fraction*8))>0.14) {
            index = fraction<0.5 ? 1 : 5;
        }
        return names[index]+"  "+percent+"%";
    }

    function balance(dc as Graphics.Dc,metal as Number,ms as Number) as Void {
        var hi = FaceSettings.highlights[metal];
        var lo = FaceSettings.shadows[metal];
        var angle = 53*Math.sin((ms%1000)*0.01256637);
        Draw.disk(dc,227,331,40,0x0d141e);
        dc.setPenWidth(1);
        dc.setStroke(0xff57616a);
        for (var r=10;r<36;r+=4) { dc.drawCircle(227,331,r); }
        dc.setPenWidth(4);
        dc.setStroke(0xff000000|lo);
        dc.drawCircle(227,331,37);
        dc.setStroke(0xff000000|hi);
        dc.drawArc(227,331,37,Graphics.ARC_COUNTER_CLOCKWISE,60,173);
        for (var i=0;i<3;i++) {
            var a = angle+i*120;
            Draw.stroke(dc,227,331,a,6,36,5,lo);
            Draw.stroke(dc,227,330,a,6,36,2,hi);
            Draw.stroke(dc,227,331,a,33,40,5,hi);
            Draw.stroke(dc,227,331,a+60,35,40,3,Draw.INK);
        }
        dc.setFill(0xff000000|lo);
        dc.fillPolygon([[185,326],[229,320],[230,342],[185,340]]);
        dc.setFill(0xff000000|hi);
        dc.fillPolygon([[185,326],[229,320],[225,331],[185,331]]);
        Draw.disk(dc,227,331,12,lo);
        Draw.disk(dc,227,330,10,hi);
        Draw.disk(dc,227,330,7,0x440a1a);
        Draw.disk(dc,227,330,5,0x9a1438);
        Draw.disk(dc,225,328,2,0xffc1be);
    }

    function moon(dc as Graphics.Dc, metal as Number, seconds as Number) as Void {
        dc.drawBitmap(136,274,WatchUi.loadResource(moons[metal]) as Graphics.BitmapType);
        var fraction = phase(seconds);
        var side = fraction<0.5 ? 1 : -1;
        var curve = Math.cos(fraction*6.2831853);
        var shadow = [] as Array<[Numeric,Numeric]>;
        for (var i=0; i<=24; i++) {
            var a = i*0.130899694;
            shadow.add([227-side*32*Math.sin(a),320-32*Math.cos(a)]);
        }
        for (var j=24; j>=0; j--) {
            var angle = j*0.130899694;
            shadow.add([227+side*32*curve*Math.sin(angle),320-32*Math.cos(angle)]);
        }
        dc.setFill(0xe508142e);
        dc.fillPolygon(shadow);
    }

    function diverRing(dc as Graphics.Dc, fonts as FaceFonts, metal as Number, accent as Number) as Void {
        dc.setPenWidth(40);
        dc.setStroke(0xff10171d);
        dc.drawCircle(227,227,207);
        dc.setPenWidth(2);
        dc.setStroke(0xff000000|FaceSettings.highlights[metal]);
        dc.drawCircle(227,227,188);
        dc.setFill(0xfff9ebca);
        dc.fillPolygon([[217,10],[237,10],[227,30]]);
        Draw.disk(dc,227,16,3,Draw.INK);
        for (var i=1; i<60; i++) {
            if (i%10==0) {
                var a = i*0.104719755;
                Draw.label(dc,227+Math.round(206*Math.sin(a)).toNumber(),227-Math.round(206*Math.cos(a)).toNumber(),
                           i.toString(),fonts.titleFont,Draw.PAPER);
            } else if (i%5==0 || i<15) {
                Draw.stroke(dc,227,227,i*6,i%5==0 ? 201 : 211,218,i%5==0 ? 3 : 2,i<15 ? accent : Draw.PAPER);
            }
        }
    }

    function reserve(dc as Graphics.Dc, fonts as FaceFonts, charge as Number, ink as Number, accent as Number) as Void {
        Draw.label(dc,227,281,"S E R I E S   7 3",fonts.detailFont,ink);
        Draw.label(dc,227,312,charge.toString()+"%",fonts.titleFont,ink);
        dc.setPenWidth(6);
        dc.setStroke(0x66000000);
        dc.drawArc(227,224,117,Graphics.ARC_COUNTER_CLOCKWISE,240,300);
        if (charge>0) {
            dc.setPenWidth(4);
            dc.setStroke(0xff000000|accent);
            dc.drawArc(227,224,117,Graphics.ARC_COUNTER_CLOCKWISE,240,240+charge*0.6);
        }
        for (var i=-5; i<=5; i++) { Draw.stroke(dc,227,224,180+i*6,109,117,2,ink); }
    }

    function pilot(dc as Graphics.Dc, fonts as FaceFonts, rim as Boolean, ink as Number) as Void {
        var r = rim ? 148 : 165;
        dc.setStroke(0x88000000|ink);
        dc.setPenWidth(1);
        dc.drawCircle(227,227,r-13);
        for (var i=0; i<12; i++) {
            var a = i*0.523598776;
            Draw.label(dc,227+Math.round(r*Math.sin(a)).toNumber(),227-Math.round(r*Math.cos(a)).toNumber(),
                (i==0 ? 24 : i+12).toString(),fonts.detailFont,ink);
        }
        Draw.label(dc,227,rim ? 347 : 354,"P I L O T",fonts.detailFont,ink);
    }

    function register(dc as Graphics.Dc, fonts as FaceFonts, cy as Number, hours as Boolean, metal as Number) as Void {
        dc.setFill(Hands.finish(metal));
        dc.fillCircle(227,cy,70);
        Draw.disk(dc,227,cy,67,0x111720);
        dc.drawBitmap(163,cy-64,WatchUi.loadResource(Rez.Drawables.Lathe) as Graphics.BitmapType);
        for (var i=0; i<60; i++) {
            Draw.stroke(dc,227,cy,i*6,i%5==0 ? 55 : 60,63,i%5==0 ? 2 : 1,Draw.PAPER);
        }
        Draw.label(dc,227,cy-42,hours ? "12" : "60",fonts.detailFont,Draw.PAPER);
        Draw.label(dc,269,cy,hours ? "3" : "15",fonts.detailFont,Draw.PAPER);
        Draw.label(dc,227,cy+42,hours ? "6" : "30",fonts.detailFont,Draw.PAPER);
        Draw.label(dc,185,cy,hours ? "9" : "45",fonts.detailFont,Draw.PAPER);
    }
}
