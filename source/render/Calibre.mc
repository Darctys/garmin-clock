import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Lang;
import Toybox.Math;

// The rotating parts share three small sprites. Pivots and bridges stay stationary.
class Calibre {
    private var large as Graphics.BitmapType;
    private var small as Graphics.BitmapType;
    private var spring as Graphics.BitmapType;
    private var font as Graphics.FontType;
    function initialize() {
        large=WatchUi.loadResource(Rez.Drawables.Wheel20) as Graphics.BitmapType;
        small=WatchUi.loadResource(Rez.Drawables.Wheel16) as Graphics.BitmapType;
        spring=WatchUi.loadResource(Rez.Drawables.Spring) as Graphics.BitmapType;
        var smallFont=Graphics.getVectorFont({:face=>"RobotoMedium",:size=>10});
        font=smallFont==null ? Graphics.FONT_XTINY : smallFont;
    }

    private function spin(dc as Graphics.Dc,image as Graphics.BitmapType,x as Number,y as Number,
                          radius as Float,angle as Float,tint as Number) as Void {
        var half=image.getWidth()*0.5;
        var tx=new Graphics.AffineTransform();
        tx.translate(x.toFloat(),y.toFloat());
        tx.rotate(angle);
        tx.scale(radius/half,radius/half);
        tx.translate(-half,-half);
        dc.drawBitmap2(0,0,image,{:transform=>tx,:filterMode=>Graphics.FILTER_MODE_BILINEAR,:tintColor=>tint});
    }

    private function jewel(dc as Graphics.Dc,x as Number,y as Number,r as Number,hi as Number) as Void {
        Draw.disk(dc,x,y,r+1,0x200e13);
        Draw.disk(dc,x,y,r,hi);
        Draw.disk(dc,x,y,r*0.76,0x580823);
        Draw.disk(dc,x,y,r*0.53,0xb11141);
        Draw.disk(dc,x-r/4,y-r/4,r*0.22,0xffcabb);
    }

    function paint(dc as Graphics.Dc,o as FaceOptions,ms as Number) as Void {
        var tour=o.layout==FaceSettings.TOURBILLON;
        var skeleton=o.layout==FaceSettings.GRAND || (!tour && o.engine==3);
        var cx=tour ? 227+o.offset(18) : 227;
        var cy=tour ? 319+o.offset(19) : (skeleton ? 227 : (o.engine==2 ? 300 : 321));
        var r=tour ? (71*o.scalePart(6)).toNumber() : (skeleton ? (o.rim ? 147 : 155) : 81);
        var phase=tour ? (ms%60000)*0.00010471976 : 0.0;
        if (tour || o.layout==FaceSettings.GRAND) {
            dc.setFill(Hands.finish(o.metal));
            dc.fillCircle(cx,cy,r+4);
            Draw.disk(dc,cx,cy,r+1,0x080f18);
        }
        var hi=FaceSettings.highlights[o.metal];
        var lo=FaceSettings.shadows[o.metal];
        var tint=o.metal==4 ? 0xb0bbc3 : hi;
        if (tour || o.layout==FaceSettings.GRAND) { tint=Atelier.level(tint,72); }
        var rot=(ms%40000)*0.00062831853;
        var beat=Math.sin((ms%1000)*0.01256637).toFloat();
        for (var j=0;j<8;j++) {
            var a=j*0.785398163+phase;
            var x=cx+Math.round(r*0.665*Math.sin(a)).toNumber();
            var y=cy-Math.round(r*0.665*Math.cos(a)).toNumber();
            var big=j%2==0;
            spin(dc,big ? large : small,x,y,r*(big ? 0.331 : 0.265),big ? rot : -rot*1.25+0.13,tint);
            jewel(dc,x,y,skeleton ? 8 : 5,hi);
        }
        var size=(r*0.424).toNumber();
        Draw.disk(dc,cx,cy,size+3,0x080f17);
        spin(dc,spring,cx,cy,size*(0.94+0.06*beat),beat*0.35,0x9ebfdc);
        dc.setPenWidth(skeleton ? 6 : 4);
        dc.setStroke(0xff000000|lo);
        dc.drawCircle(cx,cy,size);
        dc.setStroke(0xff000000|hi);
        dc.drawArc(cx,cy,size,Graphics.ARC_COUNTER_CLOCKWISE,55,164);
        for (var i=0;i<3;i++) {
            var t=beat*69+i*120;
            Draw.stroke(dc,cx,cy,t,6,size,5,lo);
            Draw.stroke(dc,cx,cy-1,t,6,size,2,hi);
            Draw.stroke(dc,cx,cy,t,size-4,size+3,5,hi);
        }
        if (tour || o.layout==FaceSettings.GRAND) {
            var arms=tour ? 2 : 3;
            for (var arm=0;arm<arms;arm++) {
                var direction=phase*57.29578+arm*360/arms+39;
                Draw.stroke(dc,cx,cy,direction,0,r,11,lo);
                Draw.stroke(dc,cx,cy-1,direction,0,r,5,hi);
                jewel(dc,cx+((r-8)*Math.sin(direction*0.017453293)).toNumber(),
                    cy-((r-8)*Math.cos(direction*0.017453293)).toNumber(),5,hi);
            }
            jewel(dc,cx,cy,9,hi);
            return;
        }
        var end=o.engine==1 ? 9 : r;
        var slope=o.engine==2 ? -0.28 : 0.0;
        var y1=cy-(r*slope).toNumber();
        var y2=cy+(end*slope).toNumber();
        dc.setFill(Hands.finish(o.metal));
        dc.fillPolygon([[cx-r,y1-10],[cx+end,y2-8],[cx+end,y2+8],[cx-r,y1+10]]);
        dc.setPenWidth(1.5);
        dc.setStroke(hi|0xff000000);
        dc.drawLine(cx-r,y1-9,cx+end,y2-8);
        if (o.engine==2) {
            Draw.disk(dc,190,cy+10,7,lo);
            Draw.disk(dc,264,cy-10,7,lo);
            Draw.label(dc,190,cy+10,"M",font,Draw.INK);
            Draw.label(dc,264,cy-10,"73",font,Draw.INK);
        } else {
            Draw.label(dc,skeleton ? 154 : 184,cy,skeleton ? "MERIDIAN 73" : "MERIDIAN",font,Draw.INK);
        }
        for (var k=-1;k<=1;k+=2) {
            if (k==1 && o.engine==1) { break; }
            var sx=cx+k*(r-9);
            var sy=cy+((sx-cx)*slope).toNumber();
            Draw.disk(dc,sx,sy,5,0x142433);
            dc.setStroke(0xffbfcad5);
            dc.drawLine(sx-3,sy+2,sx+3,sy-2);
        }
        jewel(dc,cx,cy,skeleton ? 14 : 10,hi);
    }
}
