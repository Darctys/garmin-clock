import Toybox.Lang;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class MeridianFace extends WatchUi.WatchFace {
    private var data as FaceData;
    private var dial as Dial;
    private var wakeStart as Number or Null = null;
    private var reflection as Graphics.BitmapType or Null = null;
    private var sweep as SecondSweep = new SecondSweep();
    private var options as FaceOptions;
    private var sleeping as Boolean = false;
    private var scheduleKey as Number = -1;
    private var minuteKey as Number = -1;
    private var rendered as Number = -1;
    private var frame as Graphics.BufferedBitmapReference or Null = null;
    private var engine as Calibre or Null=null;
    private var over as Graphics.BufferedBitmapReference or Null=null;
    private var readStart as Number or Null=null;
    private var activeStart as Number=0;
    private var wasLive as Boolean=false;
    private var wasReading as Boolean=false;
    private var accent as Number = 0xee3915;

    function initialize() {
        WatchFace.initialize();
        activeStart=System.getTimer();
        options = new FaceOptions();
        data = new FaceData();
        dial = new Dial(data);
        accent = dial.accentColor(options);
        rendered = FaceSettings.revision;
    }

    function onHide() as Void {
        readStart=null;
        engine=null;
        over=null;
        sweep.stop();
        wakeStart = null;
        reflection = null;
        frame = null;
    }

    function onEnterSleep() as Void {
        sleeping = true;
        readStart=null;
        over=null;
        engine=null;
        sweep.stop();
        wakeStart = null;
        reflection = null;
        frame = null;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        sleeping = false;
        activeStart=System.getTimer();
        wakeStart=activeStart;
        scheduleKey = -1;
        minuteKey = -1;
        WatchUi.requestUpdate();
    }

    // Connect IQ signals wake, but provides no wrist angle to a watch face.
    function wakeLight(dc as Graphics.Dc, now as Number) as Boolean {
        var start = wakeStart;
        if (start == null) { return false; }
        var age = now-start;
        if (age<0 || age>=1400 || options.night!=FaceSettings.DAYLIGHT ||
            options.effective==1 || !options.dome || options.flash==0 || options.lens==5 || options.strength()==0 || !sweep.start()) {
            wakeStart = null;
            reflection = null;
            return false;
        }
        if (reflection==null) {
            var id = options.strength()<50 ? Rez.Drawables.SweepSoft : Rez.Drawables.SweepStudio;
            reflection = WatchUi.loadResource(id) as Graphics.BitmapType;
        }
        dc.drawBitmap(-260+age*714/1400,0,reflection as Graphics.BitmapType);
        return true;
    }

    private function openHeart() as Boolean {
        return options.night==FaceSettings.DAYLIGHT && (options.layout==FaceSettings.OPEN_HEART ||
            options.layout==FaceSettings.GRAND || (options.layout==FaceSettings.TOURBILLON && options.cage==1));
    }

    function dynamicAt(age as Number) as Boolean {
        return openHeart() && options.balance && options.effective!=1 &&
               (options.effective!=2 || (age>=0 && age<3000));
    }

    private function mechanism(dc as Graphics.Dc,ms as Number) as Void {
        if (options.engine==0 && options.layout==FaceSettings.OPEN_HEART) {
            if (options.balance) { LayoutArt.balance(dc,options.metal,ms); }
        } else {
            if (engine==null) { engine=new Calibre(); }
            (engine as Calibre).paint(dc,options,ms);
        }
    }

    function reveal(age as Number) as Float {
        if (age<0 || age>=5000) { return 0.0; }
        var t=age<500 ? age/500.0 : (age>4500 ? (5000-age)/500.0 : 1.0);
        return t*t*(3-2*t);
    }

    function openMetric(kind as Complications.Type) as Boolean {
        try {
            Complications.exitTo(new Complications.Id(kind));
            return true;
        } catch (ex instanceof Lang.Exception) {
            return false;
        }
    }

    function hold(x as Number,y as Number) as Boolean {
        if (sleeping || !options.touch || frame==null) { return false; }
        var kind=data.at(x,y);
        if (kind!=null) { return openMetric(kind); }
        if (options.night!=FaceSettings.DAYLIGHT) { return false; }
        if ((x-227)*(x-227)+(y-227)*(y-227)<=52*52) {
            if (options.fade==6) {
                readStart=System.getTimer();
                WatchUi.requestUpdate();
            } else { FaceSettings.save("Layout",(options.layout+1)%16); }
        } else if (x>=164 && x<=290 && y>=280 && y<=390) {
            if (openHeart()) { FaceSettings.save("Balance",!options.balance); }
            else if (options.layout==FaceSettings.MOONPHASE) { FaceSettings.save("LunarInfo",!options.lunarInfo); }
            else { return false; }
        } else { return false; }
        return true;
    }

    // Geometry and shadows stay cached during the seconds sweep and wake reflection.
    private function refreshFrame(clock as System.ClockTime,live as Boolean,reading as Boolean) as Graphics.BufferedBitmapReference {
        var now = Time.now();
        var key = now.value() / 60;
        var changed = rendered != FaceSettings.revision;
        var cached = frame;
        if (cached != null && minuteKey == key && !changed && wasLive==live && wasReading==reading) { return cached; }
        wasLive=live;
        wasReading=reading;

        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        var needsData=options.layout>=8 || options.layout==FaceSettings.CHRONOGRAPH || options.layout==FaceSettings.MOONPHASE ||
            options.layout==FaceSettings.BICOMPAX || options.layout==FaceSettings.DIVER;
        if ((options.night==FaceSettings.DAYLIGHT && needsData) || options.night==FaceSettings.FULL) {
            data.refresh(date, key, options, minuteKey != key || changed);
        }
        if (cached == null) {
            cached = Graphics.createBufferedBitmap({:width => 454, :height => 454});
        }
        var canvas = (cached.get() as Graphics.BufferedBitmap).getDc();
        canvas.setAntiAlias(true);
        dial.paint(canvas, date, options);
        if (!openHeart()) { engine=null; }
        if (openHeart() && !live) { mechanism(canvas,options.effective==2 && options.balance ? 3000 : 0); }
        if (!live) { over=null; }
        if (!reading && !live) {
            Hands.paint(canvas,clock,false,options,options.night==FaceSettings.DAYLIGHT ? 0 : accent);
        } else if (live && !reading) {
            // Keep the expensive masks off the animation path.
            if (over==null) {
                over=Graphics.createBufferedBitmap({:width=>454,:height=>454,:alphaBlending=>Graphics.ALPHA_BLENDING_FULL});
            }
            var top=((over as Graphics.BufferedBitmapReference).get() as Graphics.BufferedBitmap).getDc();
            top.setColor(Graphics.COLOR_WHITE,Graphics.COLOR_TRANSPARENT);
            top.clear();
            top.setAntiAlias(true);
            Hands.paint(top,clock,false,options,0);
        }
        dial.glass(canvas,options);
        minuteKey = key;
        rendered = FaceSettings.revision;
        frame = cached;
        return cached;
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var clock = System.getClockTime();
        var localMinute = clock.hour * 60 + clock.min;
        var changed = rendered != FaceSettings.revision;
        if (changed || localMinute != scheduleKey) {
            if (changed) {
                options = new FaceOptions();
                activeStart=System.getTimer();
                reflection=null;
            }
            options.resolve(localMinute,System.getSystemStats().battery.toNumber());
            options.night = NightSchedule.resolve(options, localMinute);
            accent = dial.accentColor(options);
            scheduleKey = localMinute;
            if (sleeping) { rendered = FaceSettings.revision; }
            minuteKey = -1;
        }
        dc.setAntiAlias(true);
        if (sleeping) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.clear();
            Hands.paint(dc, clock, true, options, options.night == FaceSettings.DAYLIGHT ? 0 : accent);
        } else {
            var ms=System.getTimer();
            if (FaceSettings.readRequested) {
                FaceSettings.readRequested=false;
                if (options.night==FaceSettings.DAYLIGHT) { readStart=ms; }
            }
            var begin=readStart;
            var age=begin==null ? -1 : ms-begin;
            var reading=age>=0 && age<5000 && options.night==FaceSettings.DAYLIGHT;
            if (!reading) { readStart=null; }
            options.spread=reading ? reveal(age) : 0.0;
            var live=dynamicAt(ms-activeStart);
            dc.drawBitmap(0,0,refreshFrame(clock,live,reading));
            if (live) { mechanism(dc,ms-activeStart); }
            if (reading) { Hands.paint(dc,clock,false,options,0); }
            else if (live && over!=null) { dc.drawBitmap(0,0,over as Graphics.BufferedBitmapReference); }
            var moving=wakeLight(dc,ms);
            var seconds=options.seconds && options.night==FaceSettings.DAYLIGHT && !reading;
            var speed=options.cadence();
            if (live || moving || reading) { sweep.start(); }
            else if (seconds && speed>0) { sweep.run(speed==1 ? 250 : (speed==3 ? 200 : (speed==4 ? 167 : (speed==5 ? 125 : 100)))); }
            else { sweep.stop(); }
            if (seconds) { Hands.customSeconds(dc,sweep.angle(clock.sec,speed),accent,options); }
        }
        Hands.pivot(dc, accent, options.metal, options.night != FaceSettings.DAYLIGHT);
    }
}
