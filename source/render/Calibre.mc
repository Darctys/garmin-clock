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
        var skeleton=o.engine==3;
        var cy=skeleton ? 227 : (o.engine==2 ? 300 : 321);
        var r=skeleton ? (o.rim ? 147 : 161) : 81;
        var hi=FaceSettings.highlights[o.metal];
        var lo=FaceSettings.shadows[o.metal];
        var tint=o.metal==4 ? 0xb0bbc3 : hi;
        var rot=(ms%40000)*0.00062831853;
        var beat=Math.sin((ms%1000)*0.01256637).toFloat();
        for (var j=0;j<8;j++) {
            var a=j*0.785398163;
            var x=227+Math.round(r*0.665*Math.sin(a)).toNumber();
            var y=cy-Math.round(r*0.665*Math.cos(a)).toNumber();
            var big=j%2==0;
            spin(dc,big ? large : small,x,y,r*(big ? 0.331 : 0.265),big ? rot : -rot*1.25+0.13,tint);
            jewel(dc,x,y,skeleton ? 8 : 5,hi);
        }
        var size=(r*0.424).toNumber();
        Draw.disk(dc,227,cy,size+3,0x080f17);
        spin(dc,spring,227,cy,size*(0.94+0.06*beat),beat*0.35,0x9ebfdc);
        dc.setPenWidth(skeleton ? 6 : 4);
        dc.setStroke(0xff000000|lo);
        dc.drawCircle(227,cy,size);
        dc.setStroke(0xff000000|hi);
        dc.drawArc(227,cy,size,Graphics.ARC_COUNTER_CLOCKWISE,55,164);
        for (var i=0;i<3;i++) {
            var t=beat*69+i*120;
            Draw.stroke(dc,227,cy,t,6,size,5,lo);
            Draw.stroke(dc,227,cy-1,t,6,size,2,hi);
            Draw.stroke(dc,227,cy,t,size-4,size+3,5,hi);
        }
        var end=o.engine==1 ? 9 : r;
        var slope=o.engine==2 ? -0.28 : 0.0;
        var y1=cy-(r*slope).toNumber();
        var y2=cy+(end*slope).toNumber();
        dc.setFill(Hands.finish(o.metal));
        dc.fillPolygon([[227-r,y1-10],[227+end,y2-8],[227+end,y2+8],[227-r,y1+10]]);
        dc.setPenWidth(1.5);
        dc.setStroke(hi|0xff000000);
        dc.drawLine(227-r,y1-9,227+end,y2-8);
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
            var sx=227+k*(r-9);
            var sy=cy+((sx-227)*slope).toNumber();
            Draw.disk(dc,sx,sy,5,0x142433);
            dc.setStroke(0xffbfcad5);
            dc.drawLine(sx-3,sy+2,sx+3,sy-2);
        }
        jewel(dc,227,cy,skeleton ? 14 : 10,hi);
    }
}
