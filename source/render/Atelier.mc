import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

module Atelier {
    function level(rgb as Number,percent as Number) as Number {
        return ((((rgb>>16)&255)*percent/100)<<16) |
               ((((rgb>>8)&255)*percent/100)<<8) | ((rgb&255)*percent/100);
    }

    function side(o as FaceOptions,dx as Decimal,dy as Decimal) as Number {
        return dx*o.lightY-dy*o.lightX<0 ? -1 : 1;
    }

    function glint(o as FaceOptions,dx as Decimal,dy as Decimal) as Float {
        var v=dx*o.lightY-dy*o.lightX;
        return (v*v).toFloat();
    }

    function shade(dc as Graphics.Dc,o as FaceOptions) as Void {
        var k=o.strength();
        if (k==0) { return; }
        for (var i=0;i<16;i++) {
            var pos=18+i*8;
            dc.setFill(Graphics.createColor(1+k/26,255,244,224));
            dc.fillCircle(227+pos*o.lightX,227+pos*o.lightY,226-pos);
            dc.setFill(Graphics.createColor(1+k/18,0,0,0));
            dc.fillCircle(227-pos*o.lightX,227-pos*o.lightY,226-pos);
        }
        for (var j=0;j<16;j++) {
            dc.setPenWidth(4);
            dc.setStroke(Graphics.createColor(k*(16-j)/14,0,0,0));
            dc.drawCircle(227,227,225-j*4);
        }
    }

    function glass(dc as Graphics.Dc,o as FaceOptions) as Void {
        var a=Math.atan2(-o.lightY,o.lightX)*57.29578;
        if (o.lens==5) { return; }
        var tint=[0xffffff,0xe1f2ff,0xffdda0,0x407aff,0xb077ff];
        var count=o.lens==0 ? 3 : (8+o.curve*4+(o.lens==2 ? 4 : 0));
        for (var i=0;i<count;i++) {
            dc.setPenWidth(1.8);
            dc.setStroke(((o.strength()*(count-i)*(1+o.reflect)/count/2)<<24)|tint[o.lens]);
            dc.drawArc(227,227,225-i*1.7,Graphics.ARC_COUNTER_CLOCKWISE,a-69+i*2,a+69-i*2);
        }
    }
}
