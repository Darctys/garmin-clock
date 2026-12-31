import Toybox.Lang;
import Toybox.Complications;
import Toybox.Math;
import Toybox.Time.Gregorian;
import Toybox.Graphics;
import Toybox.WatchUi;

class Dial {
    private const accents as Array<Number> = [0xee3915, 0xefb567, 0xff9135, 0xf9f6e6, 0x55d6c4, 0x86bcff];
    // Reconstruct each palette from a shared luminance map.
    private const bases as Array<Number> = [0xdabd8f, 0x000d0b, 0x010711, 0x040507, 0x140109, 0x010617, 0x353b42, 0xd1ae79, 0x001610, 0x8eb4c4, 0x020205, 0xd6d3ca, 0x050708];
    private const spans as Array<Number> = [0x253744, 0x026a49, 0x074772, 0x4a4f54, 0x83102c, 0x0b53b1, 0x727470, 0x2e434e, 0x075a39, 0x50463b, 0x232325, 0x292927, 0x2a2d30];
    private const plates as Array<ResourceId> = [
        Rez.Drawables.Texture0,
        Rez.Drawables.Texture1,
        Rez.Drawables.Texture2,
        Rez.Drawables.Texture3,
        Rez.Drawables.Texture4,
        Rez.Drawables.Texture5,
        Rez.Drawables.Texture6,
        Rez.Drawables.Texture7,
        Rez.Drawables.Texture8,
        Rez.Drawables.Texture9,
        Rez.Drawables.Texture10,
        Rez.Drawables.Texture11,
        Rez.Drawables.Texture12,
        Rez.Drawables.Texture13,
        Rez.Drawables.Texture14, Rez.Drawables.Texture15, Rez.Drawables.Texture16, Rez.Drawables.Texture17,
        Rez.Drawables.Texture18, Rez.Drawables.Texture19, Rez.Drawables.Texture20, Rez.Drawables.Texture21, Rez.Drawables.Texture22, Rez.Drawables.Texture23, Rez.Drawables.Texture24, Rez.Drawables.Texture25, Rez.Drawables.Texture26, Rez.Drawables.Texture27, Rez.Drawables.Texture28, Rez.Drawables.Texture29, Rez.Drawables.Texture30, Rez.Drawables.Texture31, Rez.Drawables.Texture32, Rez.Drawables.Texture33
    ];
    private var plate as Graphics.BitmapType or Null = null;
    private var plateId as ResourceId or Null = null;
    private var fonts as FaceFonts = new FaceFonts();
    private var data as FaceData;
    private var gauges as Gauges;

    function initialize(faceData as FaceData) {
        data = faceData;
        gauges = new Gauges(fonts, data);
    }

    private const themeAccents as Array<Number> = [
        0xff6629, 0xa1220f, 0xffbb56, 0x00568c, 0xff9066, 0xe32b17, 0xff452a
    ];
    private const glowColors as Array<Number> = [
        0x85ffc5, 0x70ffeb, 0x65dfff, 0xffcf80, 0xff855e, 0xff5447, 0xeaf9ff, 0xbd96ff, 0x82ffb0
    ];
    private const themeGlow as Array<Number> = [
        0xffcf80, 0x85ffc5, 0x81deff, 0xbcf5ff, 0xff855e, 0x65dfff,
        0xbcf5ff, 0xffcf80, 0x85ffc5, 0x65dfff, 0xff9462, 0xa8ff94, 0x70ffeb
    ];

    function accentColor(options as FaceOptions) as Number {
        if (options.night != FaceSettings.DAYLIGHT) {
            return options.glow == 0 ? themeGlow[options.theme] : glowColors[options.glow-1];
        }
        if (options.accent < accents.size()) { return accents[options.accent]; }
        return options.theme < FaceSettings.TITANIUM ? accents[0] : themeAccents[options.theme-6];
    }

    function paint(dc as Graphics.Dc, date as Gregorian.Info, options as FaceOptions) as Void {
        data.clearTargets();
        var night = options.night != FaceSettings.DAYLIGHT;
        var accent = accentColor(options);
        var ink = options.lightDial() ? Draw.INK : Draw.PAPER;
        if (options.theme == FaceSettings.OBSIDIAN && options.texture<18) { ink = 0xffd1b0; }
        if (night) {
            ink = accent;
            nightPlate(dc, Atelier.level(accent,options.markLume*options.dim/100), options.night);
            if (options.night == FaceSettings.MINIMAL) { return; }
        } else {
            background(dc, options, ink);
        }
        if (!night && options.layout>=8) {
            master(dc,date,options,ink,accent);
            return;
        }
        if (!night && options.layout!=FaceSettings.CHRONOGRAPH) {
            collection(dc,date,options,ink,accent);
            return;
        }
        var calendar = options.calendar;
        if (options.night == FaceSettings.DATE_ONLY && calendar == FaceSettings.NO_DATE) {
            calendar = FaceSettings.BOTH;
        }
        if (calendar!=FaceSettings.NO_DATE) {
            data.target(Complications.COMPLICATION_TYPE_CALENDAR_EVENTS,227,137,calendar==FaceSettings.BOTH ? 50 : 31,19);
        }
        CalendarWindow.paint(dc, date, calendar, fonts.calendarFont, options.metal, night ? ink : 0,227,137);
        if (options.night == FaceSettings.DATE_ONLY) { return; }
        gauges.configure(options, accent, night);
        header(dc, options, ink);
        indicators(dc, options, ink);
    }

    private function inset(dc as Graphics.Dc, x as Number, text as String, metal as Number) as Void {
        dc.setFill(Hands.finish(metal));
        dc.fillRoundedRectangle(x-22,21,44,50,4);
        dc.setFill(0xff17171a);
        dc.fillRectangle(x-19,24,38,44);
        dc.setFill(0xfff8e8c8);
        dc.fillRectangle(x-18,26,36,41);
        Draw.label(dc,x,46,text,fonts.valueFont,Draw.INK);
    }

    private function master(dc as Graphics.Dc,date as Gregorian.Info,o as FaceOptions,ink as Number,accent as Number) as Void {
        var l=o.layout;
        var hi=FaceSettings.highlights[o.metal];
        var minutes=date.hour*60+date.min;
        var gap=l==FaceSettings.GMT ? 90 : 112;
        dc.setPenWidth(1);
        dc.setStroke(0xab000000|ink);
        if (l==FaceSettings.GMT) {
            dc.drawCircle(227,227,167);
            for (var h=0;h<24;h+=2) {
                var rad=h*0.26179939;
                Draw.label(dc,227+(152*Math.sin(rad)).toNumber(),227-(152*Math.cos(rad)).toNumber(),h.format("%02d"),fonts.detailFont,ink);
            }
            var zone=o.zone-12;
            var angle=(minutes+zone*60)*0.25;
            Draw.label(dc,227,310,"GMT "+(zone>=0 ? "+" : "")+zone,fonts.titleFont,ink);
            Draw.stroke(dc,227,227,angle,0,137,3,0xfb5934);
            Hands.blade(dc,Math.sin(angle*0.017453293),-Math.cos(angle*0.017453293),125,125,148,8,8,0,0xfb5934);
        } else if (l==FaceSettings.SECTOR) {
            dc.drawCircle(227,227,134);
            dc.drawCircle(227,227,170);
            for (var i=1;i<=12;i++) {
                if (i%3==0) {
                    Draw.label(dc,227+(152*Math.sin(i*0.52359878)).toNumber(),227-(152*Math.cos(i*0.52359878)).toNumber(),i.toString(),fonts.calendarFont,ink);
                } else { Draw.stroke(dc,227,227,i*30,134,170,1,ink); }
            }
            Draw.label(dc,227,305,"S E C T O R",fonts.detailFont,ink);
        } else if (l==FaceSettings.BIG_DATE) {
            Draw.label(dc,227,313,"G R A N D E   D A T E",fonts.detailFont,ink);
        } else if (l==FaceSettings.DAY_NIGHT) {
            var t=(minutes-720)*0.004363323;
            dc.setFill(Hands.finish(o.metal));
            dc.fillCircle(227,322,65);
            Draw.disk(dc,227,322,62,0x081a36);
            dc.setPenWidth(11);
            dc.setStroke(0xff498abe);
            for (var ring=6;ring<=56;ring+=10) {
                dc.drawArc(227,322,ring,Graphics.ARC_COUNTER_CLOCKWISE,-t*57.29578,180-t*57.29578);
            }
            var sx=(35*Math.sin(t)).toNumber();
            var sy=(35*Math.cos(t)).toNumber();
            Draw.disk(dc,227+sx,322-sy,14,0xffdf82);
            Draw.disk(dc,227-sx,322+sy,14,0xe1e9ff);
            Draw.disk(dc,233-sx,318+sy,12,0x081a36);
            for (var j=0;j<13;j++) {
                var star=t+1.9+j*0.205;
                var r=j%2==0 ? 53 : 18;
                Draw.disk(dc,227+(r*Math.sin(star)).toNumber(),322-(r*Math.cos(star)).toNumber(),1,0xffe6a4);
            }
        } else if (l==FaceSettings.RESERVE) {
            data.target(Complications.COMPLICATION_TYPE_BATTERY,227,330,68,49);
            for (var q=-10;q<=10;q++) {
                Draw.stroke(dc,227,371,q*4.6,60,82,9,0x10151a);
                Draw.stroke(dc,227,371,q*4.6,q%5==0 ? 63 : 71,79,2,q< -5 ? 0xf6462d : hi);
            }
            Draw.stroke(dc,227,371,data.charge*0.92-46,0,79,3,accent);
            Draw.disk(dc,227,371,6,hi);
            Draw.label(dc,227,332,data.charge+"%",fonts.titleFont,ink);
        } else if (l==FaceSettings.TRIPLE && o.calendar!=FaceSettings.NO_DATE) {
            data.target(Complications.COMPLICATION_TYPE_CALENDAR_EVENTS,227,320,52,52);
            Draw.disk(dc,227,320,52,hi);
            Draw.disk(dc,227,320,49,0x09121e);
            for (var n=0;n<31;n++) { Draw.stroke(dc,227,320,n*360.0/31,40,46,2,hi); }
            Draw.stroke(dc,227,320,(date.day-1)*360.0/31,32,48,5,0xff5724);
            Draw.label(dc,227,320,date.day.toString(),fonts.valueFont,Draw.PAPER);
        }
        var layer=Graphics.createBufferedBitmap({:width=>184,:height=>92,:alphaBlending=>Graphics.ALPHA_BLENDING_FULL});
        var g=(layer.get() as Graphics.BufferedBitmap).getDc();
        g.setAntiAlias(true);
        for (var k=0;k<6;k++) {
            var x=227+o.offset(3*k);
            var y=o.offset(3*k+1);
            var compact=l==FaceSettings.SECTOR || l==FaceSettings.GMT;
            g.setColor(Graphics.COLOR_WHITE,Graphics.COLOR_TRANSPARENT);
            g.clear();
            if (k==0) {
                if (o.logo==0 || o.position==FaceSettings.TITLE) { continue; }
                y+=l==FaceSettings.GRAND ? 58 : (compact ? 116 : 83);
                Draw.label(g,92,46,"M E R I D I A N",compact || l==FaceSettings.GRAND ? fonts.detailFont : fonts.titleFont,ink);
            } else if (l==FaceSettings.GRAND) { continue; }
            else if (k==1) {
                if (o.calendar==FaceSettings.NO_DATE) { continue; }
                y+=compact ? 162 : 148;
                if (l==FaceSettings.BIG_DATE && o.calendar!=FaceSettings.WEEKDAY) {
                    inset(g,69,(date.day/10).toString(),o.metal);
                    inset(g,115,(date.day%10).toString(),o.metal);
                } else {
                    CalendarWindow.paint(g,date,o.calendar,fonts.calendarFont,o.metal,0,92,46);
                    if (l==FaceSettings.TRIPLE) {
                        var months=["ЯНВ","ФЕВ","МАР","АПР","МАЙ","ИЮН","ИЮЛ","АВГ","СЕН","ОКТ","НОЯ","ДЕК"];
                        Draw.label(g,92,77,months[(date.month as Number)-1],fonts.detailFont,ink);
                    }
                }
            } else if (k==2) {
                if (!o.weather) { continue; }
                y+=compact ? 134 : 106;
                var sym=data.symbol;
                if (sym!=null) { WeatherIcon.paint(g,58,46,sym,o.lightDial(),0); }
                Draw.label(g,sym==null ? 92 : 103,46,data.temperature,fonts.detailFont,ink);
            } else if (k==3) {
                if (o.position==FaceSettings.HIDDEN) { continue; }
                y+=o.position==FaceSettings.TITLE ? (compact ? 116 : 83) : (compact ? 342 : (l==FaceSettings.TOURBILLON ? 406 : 401));
                if (o.position==FaceSettings.INSIDE) { x+=76; y-=35; }
                Draw.label(g,92,46,data.calorieText+" kcal",fonts.detailFont,ink);
            } else {
                if (l==FaceSettings.SECTOR) { continue; }
                var id=k==4 ? o.left : o.right;
                if (id==FaceSettings.OFF) { continue; }
                x+=k==4 ? -gap : gap;
                y+=l==FaceSettings.GMT ? 222 : 235;
                var metric=new MetricValue(id,data);
                g.setFill(Hands.finish(o.metal));
                g.fillCircle(92,46,44);
                Draw.disk(g,92,46,41,0x091320);
                for (var z=0;z<30;z++) { Draw.stroke(g,92,46,z*12,z%5==0 ? 31 : 35,38,1.4,hi); }
                Draw.label(g,92,40,metric.value,metric.value.length()>5 ? fonts.detailFont : fonts.titleFont,Draw.PAPER);
                var unit=id==FaceSettings.HEART ? "BPM" : (id==FaceSettings.BATTERY ? "BAT" : (id==FaceSettings.STEPS ? "ШАГИ" : metric.unit));
                Draw.label(g,92,61,unit,fonts.detailFont,hi);
            }
            var scale=o.scalePart(k);
            if (k==1) {
                var height=l==FaceSettings.TRIPLE ? 42 : (l==FaceSettings.BIG_DATE ? 26 : 19);
                data.target(Complications.COMPLICATION_TYPE_CALENDAR_EVENTS,x,y,(50*scale).toNumber(),(height*scale).toNumber());
            } else if (k==2 || k==3) {
                data.target(MetricTarget.types[k==2 ? FaceSettings.WEATHER : FaceSettings.CALORIES],
                    x,y,(51*scale).toNumber(),(13*scale).toNumber());
            } else if (k>=4) {
                var radius=(45*scale).toNumber();
                data.target(MetricTarget.types[k==4 ? o.left : o.right],x,y,radius,radius);
            }
            var tx=new Graphics.AffineTransform();
            tx.translate(x-92*scale,y-46*scale);
            tx.scale(scale,scale);
            dc.drawBitmap2(0,0,layer,{:transform=>tx,:filterMode=>Graphics.FILTER_MODE_BILINEAR});
        }
    }

    private function nightPlate(dc as Graphics.Dc, color as Number, mode as FaceSettings.Night) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        for (var i = 0; i < 60; i++) {
            if (i % 5 != 0) {
                if (mode != FaceSettings.MINIMAL) {
                    Draw.stroke(dc,227,227,i*6,215,220,1.5,color | 0x66000000);
                }
                continue;
            }
            for (var k = 0; k < (i == 0 ? 2 : 1); k++) {
                var x = i == 0 ? (k == 0 ? 220 : 234) : 227;
                Draw.stroke(dc,x,227,i*6,200,219,24,color | 0x08000000);
                Draw.stroke(dc,x,227,i*6,201,218,19,color | 0x0b000000);
                Draw.stroke(dc,x,227,i*6,202,217,16,color | 0x0c000000);
                Draw.stroke(dc,x,227,i*6,202,217,12,color | 0x26000000);
                Draw.stroke(dc,x,227,i*6,203,216,8,color);
                for (var dot=0;dot<6;dot++) {
                    var pos=204+dot*2;
                    Draw.stroke(dc,x,227,i*6+((dot*7+i)%3-1)*0.6,pos,pos+0.9,1,0x42000000);
                }
            }
        }
    }

    private function background(dc as Graphics.Dc, options as FaceOptions, ink as Number) as Void {
        Hands.shadowX=-options.lightX*options.strength()*0.021;
        Hands.shadowY=-options.lightY*options.strength()*0.021;
        var id = plates[options.texture];
        if (plate == null || plateId != id) {
            plate = WatchUi.loadResource(id) as Graphics.BitmapType;
            plateId = id;
        }
        var base = bases[options.theme];
        dc.setColor(Graphics.COLOR_WHITE,Graphics.COLOR_BLACK);
        dc.clear();
        Draw.disk(dc,227,227,227,options.texture==17 ? base+spans[options.theme] : base);
        if (options.texture>=18) {
            var zoom=1.0+options.grain*0.25;
            var tx=new Graphics.AffineTransform();
            tx.translate(227.0*(1-zoom),227.0*(1-zoom));
            tx.scale(zoom,zoom);
            dc.drawBitmap2(0,0,plate as Graphics.BitmapType,{:transform=>tx,:filterMode=>Graphics.FILTER_MODE_BILINEAR});
            var stones=[0x172f67,0x80441d,0x1c1c21,0x146046,0xa4cedd,0xe6dfce,0x21393d,0x454951,0x064338,0x121833,0x780822,0xd8e1df,0x49321d,0x206b68,0x181a20,0x0a3052];
            base=stones[options.texture-18];
            if (options.chroma!=1) {
                dc.setFill(options.chroma==0 ? 0x517d8083 : (0x66000000|base));
                dc.fillCircle(227,227,227);
            }
        } else if (options.texture==17) {
            dc.drawBitmap(0,0,plate as Graphics.BitmapType);
            dc.setFill((options.lightDial() ? 0x42000000 : 0xaa000000)|base);
            dc.fillCircle(227,227,227);
        } else {
            dc.drawBitmap2(0,0,plate as Graphics.BitmapType,{:tintColor => base + spans[options.theme]});
        }
        if (options.texture == 8) {
            dc.drawBitmap(0,0,WatchUi.loadResource(Rez.Drawables.Flecks) as Graphics.BitmapType);
        }
        if (options.depth<100) {
            dc.setFill((((100-options.depth)*255/100)<<24)|base);
            dc.fillCircle(227,227,227);
        }
        Atelier.shade(dc,options);
        var diver = options.layout==FaceSettings.DIVER;
        if (diver) {
            LayoutArt.diverRing(dc,fonts,options.metal,accentColor(options));
        } else if (options.rim) {
            dc.drawBitmap(0,0,WatchUi.loadResource(Rez.Drawables.Bezel) as Graphics.BitmapType);
        }
        var edge = diver ? 189 : (options.rim ? 206 : 227);
        for (var i=0; i<60; i++) {
            if (i%5 != 0) {
                Draw.stroke(dc,227,227,i*6,edge-12,edge-5,2,ink);
                continue;
            }
            var dx = Math.sin(i*0.104719755);
            var dy = -Math.cos(i*0.104719755);
            if (options.markers != 0 && marker(dc,options,i,edge,dx,dy,ink)) { continue; }
            for (var x=(i==0 ? -7 : 0); x<=7; x+=14) {
                var a = edge-30;
                var b = edge-6;
                Hands.facet(dc,dx,dy,[x-7,a,x-7,b,x+7,b,x+7,a],1,1,0x99000000);
                Hands.facet(dc,dx,dy,[x-6,a,x-6,b,x+6,b,x+6,a],1,0,FaceSettings.shadows[options.metal]);
                var side = Atelier.side(options,dx,dy);
                var outer = x+side*6;
                var inner = x+side*3;
                var top = dx+dy < 0 ? b : a;
                var end = a+b-top;
                var glint = Atelier.glint(options,dx,dy);
                var level = options.metal==4 ? 48 : 110;
                var shine = Graphics.createColor(level+(options.strength()*1.4*glint).toNumber(),255,255,255);
                Hands.facet(dc,dx,dy,[outer,a,outer,b,inner,b,inner,a],1,0,FaceSettings.highlights[options.metal]);
                Hands.facet(dc,dx,dy,[x-6,top,x+6,top,x+4,(top*7+end)/8,x-4,(top*7+end)/8],1,0,FaceSettings.highlights[options.metal]);
                Hands.facet(dc,dx,dy,[outer,top,outer,(top+end)/2,inner,(top*3+end)/4,inner,top],1,0,shine);
                Hands.facet(dc,dx,dy,[x-6,end,x+6,end,x+4,(end*11+top)/12,x-4,(end*11+top)/12],1,0,0x80000000);
                Hands.facet(dc,dx,dy,[x-3,a+3,x-3,b-3,x+3,b-3,x+3,a+3],1,0,ink);
            }
        }
    }

    private const roman as Array<String> = ["XII","I","II","III","IV","V","VI","VII","VIII","IX","X","XI"];

    private function marker(dc as Graphics.Dc, options as FaceOptions, i as Number, edge as Number,
                            dx as Decimal, dy as Decimal, ink as Number) as Boolean {
        var kind = options.markers;
        if (kind==4 && i%15!=0) { return false; }
        var mid = edge-19;
        var x = 227+Math.round(mid*dx).toNumber();
        var y = 227+Math.round(mid*dy).toNumber();
        var hi = FaceSettings.highlights[options.metal];
        var lo = FaceSettings.shadows[options.metal];
        if (kind==7) {
            var a = edge-(i%15==0 ? 36 : 31);
            var b = edge-6;
            var w = i%15==0 ? 10 : 8;
            var block = [-w,b,w,b,w-3,a,-w+3,a] as Array<Number>;
            Hands.facet(dc,dx,dy,block,1,3,0x40000000);
            Hands.facet(dc,dx,dy,block,1,2,0x79000000);
            Hands.facet(dc,dx,dy,block,1,1,lo);
            Hands.facet(dc,dx,dy,block,1,0,Draw.INK);
            var lit = Atelier.side(options,dx,dy);
            for (var s=-1;s<=1;s+=2) {
                Hands.facet(dc,dx,dy,[w,b,w-3,a,0,a+5,0,b-5],s,0,s==lit ? hi : lo);
            }
            Hands.facet(dc,dx,dy,[-w,b,w,b,0,b-5],1,0,dx+dy<0 ? hi : lo);
            Hands.facet(dc,dx,dy,[-w+3,a,w-3,a,0,a+5],1,0,dx+dy<0 ? lo : hi);
            Hands.facet(dc,dx,dy,[0,b-5,w,b,0,b-10],lit,0,Graphics.createColor(12+(options.strength()*2.3*Atelier.glint(options,dx,dy)).toNumber(),255,255,255));
            Hands.facet(dc,dx,dy,[-2,b-5,2,b-5,1,a+4,-1,a+4],1,0,ink);
        } else if (kind==1) {
            if (i==0) {
                Hands.facet(dc,dx,dy,[-13,edge-6,13,edge-6,0,edge-32],1,1,0x88000000);
                Hands.facet(dc,dx,dy,[-12,edge-6,12,edge-6,0,edge-31],1,0,hi);
                Hands.facet(dc,dx,dy,[-8,edge-9,8,edge-9,0,edge-25],1,0,ink);
            } else {
                var radius = i%15==0 ? 11 : 9;
                Draw.disk(dc,x+1,y+2,radius,Draw.INK);
                Draw.disk(dc,x,y,radius,lo);
                dc.setPenWidth(2);
                dc.setStroke(hi|0xff000000);
                dc.drawArc(x,y,radius-1,Graphics.ARC_COUNTER_CLOCKWISE,45,215);
                Draw.disk(dc,x,y,radius-3,ink);
            }
        } else if (kind<=4) {
            var text = kind==2 ? roman[i/5] : (i==0 ? "12" : (i/5).toString());
            var font = kind==2 ? fonts.titleFont : fonts.valueFont;
            Draw.label(dc,x+1,y+2,text,font,options.lightDial() ? hi : 0x05070a);
            Draw.label(dc,x,y,text,font,options.lightDial() || options.metal==4 ? ink : hi);
        } else if (kind==5) {
            var len = i%15==0 ? 14 : 11;
            var side = dy < dx ? -1 : 1;
            Hands.facet(dc,dx,dy,[0,mid-len,8,mid,0,mid+len,-8,mid],1,1,0xaa000000);
            Hands.facet(dc,dx,dy,[0,mid-len,8,mid,0,mid+len],side,0,hi);
            Hands.facet(dc,dx,dy,[0,mid-len,8,mid,0,mid+len],-side,0,lo);
            Hands.facet(dc,dx,dy,[-4,mid,0,mid+len,4,mid,0,mid-4],1,0,0x90ffffff);
        } else {
            Draw.stroke(dc,228,229,i*6,edge-27,edge-6,4,0x88000000);
            Draw.stroke(dc,227,227,i*6,edge-27,edge-6,3,options.lightDial() || options.metal==4 ? ink : hi);
        }
        return true;
    }

    function glass(dc as Graphics.Dc, options as FaceOptions) as Void {
        if (options.strength()==0 || options.night!=FaceSettings.DAYLIGHT || !options.dome) { return; }
        Atelier.glass(dc,options);
    }

    private function header(dc as Graphics.Dc, options as FaceOptions, ink as Number) as Void {
        if (options.position == FaceSettings.TITLE) {
            data.target(Complications.COMPLICATION_TYPE_CALORIES,227,83,53,11);
            Draw.calories(dc, 84, ink, data.calorieText, fonts.titleFont, options.night == FaceSettings.FULL);
        } else {
            var title = "M E R I D I A N";
            if (options.night==FaceSettings.DAYLIGHT) {
                var light = options.lightDial();
                var hi = FaceSettings.highlights[options.metal];
                var lo = FaceSettings.shadows[options.metal];
                Draw.label(dc,228,86,title,fonts.titleFont,light ? lo : 0x060a0e);
                Draw.label(dc,227,83,title,fonts.titleFont,light ? 0xf9faff : hi);
                if (!light && options.metal!=4) { ink = options.metal==2 ? 0xf0a580 : Draw.PAPER; }
            }
            Draw.label(dc,227,84,title,fonts.titleFont,ink);
        }
        if (options.weather) { data.target(Complications.COMPLICATION_TYPE_CURRENT_WEATHER,227,104,55,12); }
        var symbol = data.symbol;
        if (options.weather && symbol != null) {
            var width = dc.getTextWidthInPixels(data.temperature, fonts.calendarFont);
            WeatherIcon.paint(dc, 224 - width/2, 104, symbol, options.lightDial(), options.night == FaceSettings.FULL ? ink : 0);
            Draw.label(dc, 240, 103, data.temperature, fonts.calendarFont, ink);
        } else {
            Draw.label(dc, 227, 103, options.weather ? data.temperature : "SERIES 73", fonts.calendarFont, ink);
        }
    }

    private function indicators(dc as Graphics.Dc, options as FaceOptions, ink as Number) as Void {
        gauges.slot(dc, 130, 227, options.left, false, options.subLeft);
        gauges.slot(dc, 324, 227, options.right, false, options.subRight);
        var rim = options.rim && options.night == FaceSettings.DAYLIGHT;
        var below = options.position == FaceSettings.BELOW && options.bottom != FaceSettings.CALORIES;
        var inside = options.position == FaceSettings.INSIDE && options.bottom != FaceSettings.CALORIES;
        if (inside && options.bottom == FaceSettings.OFF) {
            gauges.slot(dc, 227, 324, FaceSettings.CALORIES, false, options.subBottom);
        } else {
            gauges.slot(dc, 227, below && rim ? 314 : 324, options.bottom, inside, options.subBottom);
        }
        if (below) { data.target(Complications.COMPLICATION_TYPE_CALORIES,227,rim ? 391 : 403,52,14); }
        if (below) { Draw.calories(dc, rim ? 391 : 403, ink, data.calorieText, fonts.titleFont, options.night == FaceSettings.FULL); }
    }

    private function collection(dc as Graphics.Dc, date as Gregorian.Info, options as FaceOptions,
                                ink as Number, accent as Number) as Void {
        var layout = options.layout;
        var titleY = 105;
        var cx = 227;
        var cy = 137;
        var calendar = options.calendar;
        var compact = layout==FaceSettings.DIVER || layout==FaceSettings.REGULATOR || layout==FaceSettings.DRESS;
        if (compact && calendar==FaceSettings.BOTH) { calendar=FaceSettings.DAY; }
        switch (layout) {
            case FaceSettings.DRESS:
                titleY = 117;
                cy = 347;
                Draw.label(dc,227,150,"73",fonts.valueFont,ink);
                break;
            case FaceSettings.DIVER:
                titleY = 133;
                cx = 340;
                cy = 227;
                data.target(Complications.COMPLICATION_TYPE_BATTERY,227,320,62,29);
                LayoutArt.reserve(dc,fonts,data.charge,ink,accent);
                break;
            case FaceSettings.PILOT:
                titleY = 145;
                cy = 316;
                LayoutArt.pilot(dc,fonts,options.rim,ink);
                break;
            case FaceSettings.BICOMPAX:
            case FaceSettings.MOONPHASE:
                gauges.configure(options,accent,false);
                var lunar = layout==FaceSettings.MOONPHASE;
                var gap = lunar ? 105 : 100;
                gauges.slot(dc,227-gap,227,options.left,false,options.subLeft);
                if (lunar) {
                    gauges.slot(dc,227+gap,227,options.right,false,options.subRight);
                    var now = Toybox.Time.now().value();
                    LayoutArt.moon(dc,options.metal,now);
                    if (options.lunarInfo) {
                        Draw.label(dc,227,377,LayoutArt.lunarText(LayoutArt.phase(now)),fonts.detailFont,ink);
                    }
                } else {
                    gauges.slot(dc,227+gap,227,options.bottom,false,options.subBottom);
                    cy = 351;
                }
                break;
            case FaceSettings.REGULATOR:
                titleY = 0;
                cx = 338;
                cy = 227;
                Draw.label(dc,115,227,"MERIDIAN",fonts.detailFont,ink);
                LayoutArt.register(dc,fonts,126,true,options.metal);
                if (options.seconds) {
                    LayoutArt.register(dc,fonts,328,false,options.metal);
                } else {
                    Draw.label(dc,227,328,"73",fonts.valueFont,ink);
                }
                break;
            case FaceSettings.OPEN_HEART:
                calendar = FaceSettings.NO_DATE;
                if (options.engine==3) { titleY=0; }
                else { Draw.label(dc,227,141,"73",fonts.valueFont,ink); }
                if (options.engine==0) { LayoutArt.movement(dc,options.metal); }
                else {
                    var y=options.engine==3 ? 227 : (options.engine==2 ? 300 : 321);
                    var r=options.engine==3 ? (options.rim ? 147 : 161) : 81;
                    Draw.disk(dc,229,y+3,r+5,0x090b10);
                    dc.setFill(Hands.finish(options.metal));
                    dc.fillCircle(227,y,r+4);
                    Draw.disk(dc,227,y,r,0x090e15);
                    dc.setStroke(0x24a0b7ce);
                    dc.setPenWidth(1);
                    for (var j=3;j<r;j+=3) { dc.drawCircle(227,y,j); }
                }
                break;
        }
        if (titleY!=0) {
            var color = options.lightDial() || options.metal==4 ? ink : FaceSettings.highlights[options.metal];
            Draw.label(dc,228,titleY+1,"M E R I D I A N",fonts.titleFont,options.lightDial() ? 0xd2ccbf : 0x101013);
            Draw.label(dc,227,titleY,"M E R I D I A N",fonts.titleFont,color);
        }
        if (calendar!=FaceSettings.NO_DATE) {
            data.target(Complications.COMPLICATION_TYPE_CALENDAR_EVENTS,cx,cy,calendar==FaceSettings.BOTH ? 50 : 31,19);
        }
        CalendarWindow.paint(dc,date,calendar,fonts.calendarFont,options.metal,0,cx,cy);
    }
}
