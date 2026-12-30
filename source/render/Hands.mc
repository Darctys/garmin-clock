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

    // Data windows in coordinates relative to the central pivot.
    function fields(o as FaceOptions) as Array<Array<Number>> {
        var zones = [] as Array<Array<Number>>;
        var date = o.calendar!=FaceSettings.NO_DATE;
        var w = o.calendar==FaceSettings.BOTH ? 48 : 28;
        if (o.layout>=8) {
            var compact=o.layout==FaceSettings.GMT || o.layout==FaceSettings.SECTOR;
            var gap17=o.layout==FaceSettings.GMT ? 90 : 112;
            if (o.layout==FaceSettings.GRAND) { zones.add([0,0,70,70]); return zones; }
            if (date) { zones.add([o.offset(3),(compact ? -65 : -79)+o.offset(4),(51*o.scalePart(1)).toNumber(),(25*o.scalePart(1)).toNumber()]); }
            if (o.weather) { zones.add([o.offset(6),(compact ? -93 : -121)+o.offset(7),40,10]); }
            if (o.layout!=FaceSettings.SECTOR) {
                for (var i=4;i<6;i++) {
                    if ((i==4 ? o.left : o.right)==FaceSettings.OFF) { continue; }
                    var size=(43*o.scalePart(i)).toNumber();
                    zones.add([(i==4 ? -gap17 : gap17)+o.offset(3*i),(compact ? -5 : 8)+o.offset(3*i+1),size,size]);
                }
            }
            if (o.layout==FaceSettings.TOURBILLON && o.cage==1) {
                var radius=(71*o.scalePart(6)).toNumber();
                zones.add([o.offset(18),92+o.offset(19),radius,radius]);
            }
            if (o.layout==FaceSettings.TRIPLE || o.layout==FaceSettings.DAY_NIGHT || o.layout==FaceSettings.RESERVE) { zones.add([0,96,61,61]); }
            return zones;
        }
        switch (o.layout) {
            case FaceSettings.CHRONOGRAPH:
                if (date) { zones.add([0,-90,w,19]); }
                if (o.weather) { zones.add([0,-124,42,12]); }
                if (o.position==FaceSettings.TITLE) { zones.add([0,-143,39,12]); }
                if (o.left!=FaceSettings.OFF) { zones.add([-97,0,63,63]); }
                if (o.right!=FaceSettings.OFF) { zones.add([97,0,63,63]); }
                var below = o.position==FaceSettings.BELOW && o.bottom!=FaceSettings.CALORIES;
                if (o.bottom!=FaceSettings.OFF || o.position==FaceSettings.INSIDE) {
                    zones.add([0,below && o.rim ? 87 : 97,63,63]);
                }
                if (below) { zones.add([0,o.rim ? 164 : 176,39,12]); }
                break;
            case FaceSettings.MOONPHASE:
            case FaceSettings.BICOMPAX:
                var moon = o.layout==FaceSettings.MOONPHASE;
                var gap = moon ? 105 : 100;
                if (date) { zones.add([0,moon ? -90 : 124,w,19]); }
                if (o.left!=FaceSettings.OFF) { zones.add([-gap,0,63,63]); }
                if ((moon ? o.right : o.bottom)!=FaceSettings.OFF) { zones.add([gap,0,63,63]); }
                if (moon) {
                    zones.add([0,96,87,45,1]);
                    zones.add([0,113,86,14]);
                    if (o.lunarInfo) { zones.add([0,150,64,10]); }
                }
                break;
            case FaceSettings.OPEN_HEART:
                if (o.engine==3) { zones.add([0,0,67,67]); }
                else { zones.add([0,o.engine==2 ? 73 : (o.engine==1 ? 94 : 98),81,81]); }
                break;
            case FaceSettings.REGULATOR:
                zones.add([0,-101,70,70]);
                if (o.seconds) { zones.add([0,101,70,70]); }
                if (date) { zones.add([111,0,28,19]); }
                break;
            case FaceSettings.DIVER:
                if (date) { zones.add([113,0,28,19]); }
                zones.add([0,85,33,15]);
                break;
            case FaceSettings.DRESS:
            case FaceSettings.PILOT:
                if (date) { zones.add([0,o.layout==FaceSettings.DRESS ? 120 : 89,o.layout==FaceSettings.DRESS ? 28 : w,19]); }
                break;
        }
        return zones;
    }

    // Sample the hand axis. Use the strongest mask at overlapping windows.
    function mask(dx as Decimal,dy as Decimal,tip as Number,zones as Array<Array<Number>>) as Array<Number> {
        var levels = new [tip/2+1] as Array<Number>;
        for (var n=0;n<levels.size();n++) { levels[n]=0; }
        for (var i=0;i<zones.size();i++) {
            var z=zones[i];
            var rx=z[2];
            var ry=z[3];
            var reach=rx>ry ? rx : ry;
            var center=z[0]*dx+z[1]*dy;
            if (center+reach+15<0 || center-reach-15>tip) { continue; }
            for (var j=0;j<levels.size();j++) {
                if (levels[j]==100) { continue; }
                var t=j*2+1;
                var x=Math.abs(t*dx-z[0]);
                var y=Math.abs(t*dy-z[1]);
                if (x>rx+14 || y>ry+14) { continue; }
                var distance=0.0;
                if (rx==ry) {
                    distance=Math.sqrt(x*x+y*y)-rx;
                } else if (z.size()==5) {
                    distance=(Math.sqrt(x*x/(rx*rx)+y*y/(ry*ry))-1)*ry;
                } else {
                    distance=(x-rx>y-ry ? x-rx : y-ry);
                }
                var u=(14-distance)/18.0;
                var amount=u>=1 ? 100 : (u<=0 ? 0 : Math.round(100*u*u*(3-2*u)).toNumber());
                if (amount>levels[j]) { levels[j]=amount; }
            }
        }
        return levels;
    }

    // Clip a facet at a transverse line before rotating into screen coordinates.
    function cut(p as Array<Number>,at as Number,above as Boolean) as Array<Number> {
        var q=[] as Array<Number>;
        var k=p.size()-2;
        for (var j=0;j<p.size();j+=2) {
            var y=p[j+1];
            var last=p[k+1];
            var inside=above ? y>=at : y<=at;
            if (inside!=(above ? last>=at : last<=at)) {
                q.add(p[k]+Math.round((p[j]-p[k])*(at-last)*1.0/(y-last)).toNumber());
                q.add(at);
            }
            if (inside) { q.add(p[j]); q.add(y); }
            k=j;
        }
        return q;
    }

    function slice(p as Array<Number>,low as Number,high as Number) as Array<Number> {
        return cut(cut(p,low,true),high,false);
    }

    const fades as Array<Number> = [0,35,60,80,100];

    function segments(dc as Graphics.Dc,dx as Decimal,dy as Decimal,tip as Number,o as FaceOptions,
                      body as Array<Number>,insert as Array<Number>,window as Array<Number>,
                      polish as Graphics.BitmapTexture,lume as Number,lit as Number) as Boolean {
        var levels=mask(dx,dy,tip,fields(o));
        var first=0;
        while (first<levels.size() && levels[first]==0) { first++; }
        if (first==levels.size()) { return false; }
        var low=-20;
        var fade=o.fade==5 ? 100 : fades[o.fade];
        for (var j=0;j<levels.size();j++) {
            if (j+1<levels.size() && levels[j]==levels[j+1]) { continue; }
            var high=(j+1)*2;
            var part=slice(body,low,high);
            var opacity=255-(255*fade*levels[j]+5000)/10000;
            if (opacity>0 && part.size()>=6) {
                if (opacity==255) {
                    var core=slice(insert,low,high);
                    var arch=(o.handStyle==5 || o.handStyle==7) ? slice(window,low,high) : null;
                    for (var s=-1;s<=1;s+=2) {
                        facet(dc,dx,dy,part,s,4,0x16000000);
                        facet(dc,dx,dy,part,s,3,0x2a000000);
                        facet(dc,dx,dy,part,s,2,0x40000000);
                        facet(dc,dx,dy,part,s,1,0x48000000);
                    }
                    for (var side=-1;side<=1;side+=2) {
                        facet(dc,dx,dy,part,side,0,polish);
                        facet(dc,dx,dy,part,side,0,side==lit ? 0x22ffffff : 0x59000000);
                        if (core.size()>=6) { facet(dc,dx,dy,core,side,0,lume); }
                        if (arch!=null && arch.size()>=6) { facet(dc,dx,dy,arch,side,0,lume); }
                    }
                } else {
                    facet(dc,dx,dy,part,lit,0,(opacity<<24)|FaceSettings.highlights[o.metal]);
                    facet(dc,dx,dy,part,-lit,0,(opacity<<24)|FaceSettings.shadows[o.metal]);
                }
            }
            low=high;
        }
        return true;
    }

    function hand(dc as Graphics.Dc, angle as Numeric, radius as Number, sleeping as Boolean, options as FaceOptions, glow as Number, polish as Graphics.BitmapTexture or Null, cy as Number, width as Float, length as Float) as Void {
        var dx = Math.sin(angle * 0.017453293);
        var dy = -Math.cos(angle * 0.017453293);
        var s = radius - 22;
        if (sleeping) {
            blade(dc,dx,dy,-16,s,radius,4,4,0,glow == 0 ? 0x999999 : glow);
            return;
        }
        if (glow != 0) {
            glow=Atelier.level(glow,options.handLume*options.dim/100);
            blade(dc,dx,dy,-8,s,radius,14,14,0,glow | 0x0b000000);
            blade(dc,dx,dy,-10,s,radius,10,10,0,glow | 0x10000000);
            blade(dc,dx,dy,-10,s,radius,7,7,0,glow | 0x26000000);
            blade(dc,dx,dy,-10,s,radius,5,5,0,0x081417);
            blade(dc,dx,dy,9,s,radius-3,3.7,3.7,0,glow);
            for (var n=12;n<s;n+=3) {
                dc.setFill(0x32000000);
                var u=(n%5)-2;
                dc.fillCircle(227+n*dx+dy*u,227+n*dy-dx*u,0.55);
            }
            return;
        }
        width*=0.6+options.bladeWidth*0.2;
        length*=0.8+options.bladeLength*0.1;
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
        } else if (style==6) {
            body=[0,-15,4,-15,3,r-46,9,r-42,12,r-34,10,r-26,4,r-22,0,r,0,r-25,6,r-28,8,r-34,6,r-40,0,r-43];
            insert=[0,18,1,18,1,r-48,0,r-48];
        } else if (style==7) {
            body=[0,-14,5,-14,5,r-47,12,r-43,15,r-34,12,r-25,5,r-21,0,r];
            insert=[0,15,2,15,2,r-49,0,r-49];
        } else if (style==8) {
            body=[0,-14,5,-14,5,r-45,16,r-34,4,r-22,0,r];
            insert=[0,18,2,18,2,r-44,12,r-34,0,r-22];
        } else if (style==9) {
            body=[0,-14,3,-14,9,26,4,r-26,0,r];
            insert=[0,26,4,26,0,r-15];
        } else if (style==10) {
            body=[0,-14,6,-14,6,r-10,0,r];
            insert=[0,16,3,16,3,r-12,0,r-6];
        } else if (style==11) {
            body=[0,-14,5,-14,10,23,6,r-31,0,r,0,r-27,3,r-32,6,26,0,17];
            insert=[0,r-25,3,r-25,0,r-9];
        } else { // Cathedral
            body = [0,-16,4,-16,5,18,9,r-44,13,r-34,10,r-24,4,r-17,0,r];
            insert = [0,18,3,18,6,r-46,0,r-46];
        }
        var window = [1,r-42,6,r-42,10,r-34,7,r-25,1,r-20] as Array<Number>;
        if (style==7) { window=[1,r-45,8,r-42,11,r-34,8,r-26,1,r-23]; }
        var tip = (r*length).toNumber();
        if (width!=1.0 || length!=1.0) {
            resize(body,width,length);
            resize(insert,width,length);
            if (style==5 || style==7) { resize(window,width,length); }
        }
        var lume = options.lightDial() && options.metal != 4 ? Draw.INK : 0xfff1ca;
        var lit = Atelier.side(options,dx,dy);
        shadowX=-options.lightX*options.strength()*0.021;
        shadowY=-options.lightY*options.strength()*0.021;
        var segmented = options.fade>0 && options.fade<=5 && cy==227 && polish!=null &&
            segments(dc,dx,dy,tip,options,body,insert,window,polish,lume,lit);
        var onGear=(options.layout==FaceSettings.TOURBILLON && options.cage==1) || options.layout==FaceSettings.GRAND;
        if (!segmented && onGear) {
            dc.setPenWidth(3.5);
            dc.setStroke(0xf0060b12);
            for (var edge=-1;edge<=1;edge+=2) {
                for (var n=0;n<body.size()-2;n+=2) {
                    var u=edge*body[n];
                    var v=body[n+1];
                    var next=edge*body[n+2];
                    var end=body[n+3];
                    dc.drawLine(227+dx*v-dy*u,cy+dy*v+dx*u,227+dx*end-dy*next,cy+dy*end+dx*next);
                }
            }
        }
        if (!segmented) {
            for (var side=-1; side<=1; side+=2) {
                facetAt(dc,cy,dx,dy,body,side,4,0x16000000);
                facetAt(dc,cy,dx,dy,body,side,3,0x2a000000);
                facetAt(dc,cy,dx,dy,body,side,2,0x40000000);
                facetAt(dc,cy,dx,dy,body,side,1,0x48000000);
            }
        }
        // The highlight follows the bevel as the hand rotates under fixed light.
        var glint = Atelier.glint(options,dx,dy);
        var strength = options.strength()*1.48;
        var alpha = options.metal==4 ? 55 : 105;
        var shine = Graphics.createColor(alpha+(strength*glint).toNumber(),255,255,255);
        for (var side=-1; side<=1; side+=2) {
            if (!segmented && polish != null) {
                facetAt(dc,cy,dx,dy,body,side,0,polish);
                facetAt(dc,cy,dx,dy,body,side,0,side==lit ? 0x22ffffff : 0x59000000);
            }
            if (segmented && options.fade==5) { continue; }
            // Trace the outer bevel up to the tip, including open hands.
            dc.setPenWidth(1.2);
            if (segmented) {
                var rimColor=side==lit ? FaceSettings.highlights[options.metal] : FaceSettings.shadows[options.metal];
                if (options.metal==4 && side==lit) { rimColor=0xb2bbc0; }
                dc.setStroke(0xef000000|rimColor);
            } else {
                dc.setStroke(side==lit ? shine : 0x80000000);
            }
            for (var j=2; j<body.size()-2; j+=2) {
                var x = side*body[j];
                var y = body[j+1];
                var nx = side*body[j+2];
                var ny = body[j+3];
                dc.drawLine(227+dx*y-dy*x,cy+dy*y+dx*x,227+dx*ny-dy*nx,cy+dy*ny+dx*nx);
                if (ny == tip) { break; }
            }
            if (segmented) { continue; }
            facetAt(dc,cy,dx,dy,insert,side,0,lume);
            if (style == 5 || style==7) {
                facetAt(dc,cy,dx,dy,window,side,0,lume);
            }
        }
        if (style==7 && !segmented) {
            var mx=227+((r-34)*length*dx).toNumber();
            var my=cy+((r-34)*length*dy).toNumber();
            for (var k=0;k<3;k++) { Draw.stroke(dc,mx,my,angle+k*120,0,11*width,2,FaceSettings.shadows[options.metal]); }
        }
    }

    function resize(profile as Array<Number>, width as Float, length as Float) as Void {
        for (var i=0; i<profile.size(); i+=2) {
            profile[i] = Math.round(profile[i]*width).toNumber();
            profile[i+1] = (profile[i+1]*length).toNumber();
        }
    }

    // Local coordinates alternate transverse distance and distance along the hand.
    function facet(dc as Graphics.Dc, dx as Decimal, dy as Decimal, profile as Array<Number>,
                   side as Number, offset as Number, color as Number or Graphics.BitmapTexture) as Void {
        facetAt(dc,227,dx,dy,profile,side,offset,color);
    }

    var shadowX as Float=1.0;
    var shadowY as Float=1.5;

    function facetAt(dc as Graphics.Dc, cy as Number, dx as Decimal, dy as Decimal, profile as Array<Number>,
                   side as Number, offset as Number, color as Number or Graphics.BitmapTexture) as Void {
        var points = [] as Array<[Numeric, Numeric]>;
        for (var i=0; i<profile.size(); i+=2) {
            var x = side*profile[i];
            var y = profile[i+1];
            points.add([227+offset*shadowX+dx*y-dy*x,cy+offset*shadowY+dy*y+dx*x]);
        }
        if (color instanceof Graphics.BitmapTexture) { dc.setFill(color); }
        else { dc.setFill((color & 0xff000000) != 0 ? color : (color | 0xff000000)); }
        dc.fillPolygon(points);
    }

    function toward(angle as Numeric,target as Number,progress as Float) as Float {
        var diff=target-angle;
        while (diff>180) { diff-=360; }
        while (diff< -180) { diff+=360; }
        return (angle+diff*progress).toFloat();
    }

    function paint(dc as Graphics.Dc, clock as System.ClockTime, sleeping as Boolean, options as FaceOptions, glow as Number) as Void {
        var polish = sleeping || glow!=0 ? null : finish(options.metal);
        var layout = sleeping || glow!=0 ? FaceSettings.CHRONOGRAPH : options.layout;
        var width = layout==FaceSettings.DRESS ? 0.72 : (layout==FaceSettings.DIVER ? 1.24 : 1.0);
        var regulator = layout==FaceSettings.REGULATOR;
        var amount=sleeping || glow!=0 ? 0.0 : options.spread;
        var hour=toward((clock.hour%12)*30+clock.min*0.5,300,amount);
        hand(dc,hour,layout==FaceSettings.DIVER ? 97 : 112,sleeping,options,glow,polish,
             regulator ? 126 : 227,regulator ? 0.55 : width,regulator ? 0.49 : 1.0);
        if (regulator) {
            Draw.disk(dc,227,126,6,FaceSettings.highlights[options.metal]);
            Draw.disk(dc,227,126,3,Draw.INK);
        }
        hand(dc,toward(clock.min*6,60,amount),layout==FaceSettings.DIVER ? 155 : 185,sleeping,options,glow,polish,227,width,1.0);
        if (amount>0.3) {
            dc.setFill(0xf00a111c);
            dc.fillRoundedRectangle(174,171,106,39,7);
            var digits=Graphics.getVectorFont({:face=>"RobotoMedium",:size=>27});
            Draw.label(dc,227,190,clock.hour.format("%02d")+":"+clock.min.format("%02d"),
                digits==null ? Graphics.FONT_XTINY : digits,Draw.PAPER);
        }
    }

    function customSeconds(dc as Graphics.Dc,angle as Numeric,accent as Number,o as FaceOptions) as Void {
        var colors=[accent,0xff3928,0xf5ba62,0xf4faff,0x76edc8,0x85bbff,0xff8731];
        var col=o.secMetal==2 ? 0x2864b4 : colors[o.secColor];
        var mini=o.layout==FaceSettings.REGULATOR;
        var cy=mini ? 328 : 227;
        var end=mini ? 54 : (o.layout==FaceSettings.DIVER ? 157 : 193);
        var tail=mini ? 13 : 41;
        var w=o.secWidth+1;
        var dx=Math.sin(angle*0.017453293);
        var dy=-Math.cos(angle*0.017453293);
        var start=o.tail==5 ? -9 : -tail;
        if (o.secForm==2) {
            var mid=end/2;
            Draw.stroke(dc,227,cy,angle,start,mid,w,col);
            dc.drawLine(227+dx*mid,cy+dy*mid,227+dx*(mid+15)+dy*10,cy+dy*(mid+15)-dx*10);
            dc.drawLine(227+dx*(mid+15)+dy*10,cy+dy*(mid+15)-dx*10,227+dx*(mid+10),cy+dy*(mid+10));
            Draw.stroke(dc,227,cy,angle,mid+10,end,w,col);
        } else {
            Draw.stroke(dc,227,cy,angle,start,end,w,col);
        }
        if (o.secMetal!=0) { Draw.stroke(dc,227,cy,angle,10,end/2,1,0xb0ffffff); }
        if (o.secForm==1) {
            var b=end-(mini ? 12 : 25);
            dc.setFill(0xff000000|col);
            dc.fillPolygon([[227+dx*b+dy*5,cy+dy*b-dx*5],[227+dx*b-dy*5,cy+dy*b+dx*5],[227+dx*end,cy+dy*end]]);
        }
        if (o.secForm==3) { dc.setStroke(0xff000000|col); dc.setPenWidth(3); dc.drawCircle(227+dx*(end-17),cy+dy*(end-17),5); }
        if (o.secTip!=0) { Draw.stroke(dc,227,cy,angle,end-11,end,w+1,o.secTip==1 ? 0xff3928 : 0xa6ffbd); }
        var x=227-dx*tail;
        var y=cy-dy*tail;
        dc.setFill(0xff000000|col);
        if (o.tail==0) { Draw.stroke(dc,227,cy,angle,-tail,-tail/2,w+2,col); }
        if (o.tail==1) { dc.setPenWidth(3); dc.setStroke(0xff000000|col); dc.drawCircle(x,y,6); }
        if (o.tail==2) { dc.fillPolygon([[x+8*dx,y+8*dy],[x+6*dy,y-6*dx],[x-8*dx,y-8*dy],[x-6*dy,y+6*dx]]); }
        if (o.tail==3) { dc.fillPolygon([[x-9*dx,y-9*dy],[x+7*dy,y-7*dx],[x-7*dy,y+7*dx]]); }
        if (o.tail==4) { dc.fillRectangle(x-5,y-5,10,10); }
        if (mini) { Draw.disk(dc,227,cy,4,col); }
    }

    function seconds(dc as Graphics.Dc, angle as Numeric, accent as Number, layout as FaceSettings.Layout) as Void {
        if (layout==FaceSettings.REGULATOR) {
            Draw.stroke(dc,227,328,angle,-10,54,3,Draw.PAPER);
            Draw.stroke(dc,227,328,angle,-10,54,2,accent);
            Draw.disk(dc,227,328,5,accent);
            Draw.disk(dc,227,328,2,Draw.INK);
            return;
        }
        var end = layout==FaceSettings.DIVER ? 157 : 188;
        Draw.stroke(dc,228,229,angle,-44,end,4,Graphics.createColor(64,0,0,0));
        Draw.stroke(dc,227,227,angle,-45,end,2,accent);
        Draw.stroke(dc,227,227,angle,-44,-27,4,accent);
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
        if (!night) { Draw.stroke(dc,227,227,57,-4,4,1.4,Draw.INK); }
    }
}
