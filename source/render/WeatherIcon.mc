import Toybox.Lang;
import Toybox.Graphics;

module WeatherIcon {
    function paint(
        dc as Graphics.Dc,
        x as Number,
        y as Number,
        kind as WeatherSymbols.WeatherSymbol,
        light as Boolean,
        glow as Number
    ) as Void {
        var cloud = light ? Draw.INK : 0xf3f1e7;
        var sun = light ? 0xc05d00 : 0xffc341;
        var water = light ? 0x0564a0 : 0x75dfff;
        if (glow != 0) { cloud = glow; sun = glow; water = glow; }
        if (kind == WeatherSymbols.SUN || kind == WeatherSymbols.PARTIAL) {
            var cx = kind == WeatherSymbols.SUN ? x : x-4;
            var cy = kind == WeatherSymbols.SUN ? y : y-3;
            var r = kind == WeatherSymbols.SUN ? 5 : 4;
            Draw.disk(dc,cx,cy,r,sun);
            for (var i=0; i<8; i++) {
                Draw.stroke(dc,cx,cy,i*45,r+2,r+3.7,1.6,sun);
            }
            if (kind == WeatherSymbols.SUN) { return; }
        }
        if (kind == WeatherSymbols.FOG || kind == WeatherSymbols.WIND) {
            dc.setStroke(cloud | 0xff000000);
            dc.setPenWidth(2);
            dc.drawLine(x-8,y-5,x+4,y-5);
            dc.drawLine(x-9,y,x+9,y);
            dc.drawLine(x-5,y+5,x+6,y+5);
            if (kind == WeatherSymbols.WIND) {
                dc.drawArc(x+4,y-7,2,Graphics.ARC_COUNTER_CLOCKWISE,0,270);
                dc.drawArc(x+6,y+7,2,Graphics.ARC_CLOCKWISE,90,-90);
            }
            return;
        }
        var h = kind == WeatherSymbols.PARTIAL ? y+4 : (kind == WeatherSymbols.CLOUD ? y+1 : y-2);
        var a = kind == WeatherSymbols.PARTIAL ? x+2 : x;
        Draw.disk(dc,a-5,h,4,cloud);
        Draw.disk(dc,a+1,h-2,5,cloud);
        Draw.disk(dc,a+6,h,3.8,cloud);
        dc.fillRectangle(a-5,h,11,4);
        if (kind == WeatherSymbols.STORM) {
            dc.setFill(sun | 0xff000000);
            dc.fillPolygon([[x,y+3],[x+4,y+3],[x+1,y+6],[x+3,y+6],[x-3,y+11],[x-1,y+7],[x-3,y+7]]);
        } else if (kind == WeatherSymbols.RAIN || kind == WeatherSymbols.MIX || kind == WeatherSymbols.SNOW) {
            for (var j=-1; j<=1; j++) {
                if (kind == WeatherSymbols.SNOW || (kind == WeatherSymbols.MIX && j == 0)) {
                    Draw.disk(dc,x+6*j,y+(j == 0 ? 8 : 6),1.7,cloud);
                } else {
                    Draw.stroke(dc,x+6*j,y+5,205,0,3.5,2,water);
                }
            }
        }
    }
}
