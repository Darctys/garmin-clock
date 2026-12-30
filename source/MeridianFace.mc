import Toybox.Lang;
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
    private var accent as Number = 0xee3915;

    function initialize() {
        WatchFace.initialize();
        options = new FaceOptions();
        data = new FaceData();
        dial = new Dial(data);
        accent = dial.accentColor(options);
        rendered = FaceSettings.revision;
    }

    function onHide() as Void {
        sweep.stop();
        wakeStart = null;
        reflection = null;
        frame = null;
    }

    function onEnterSleep() as Void {
        sleeping = true;
        sweep.stop();
        wakeStart = null;
        reflection = null;
        frame = null;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        sleeping = false;
        wakeStart = System.getTimer();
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
            options.lighting==0 || !sweep.start()) {
            wakeStart = null;
            reflection = null;
            return false;
        }
        if (reflection==null) {
            var id = options.lighting==1 ? Rez.Drawables.SweepSoft : Rez.Drawables.SweepStudio;
            reflection = WatchUi.loadResource(id) as Graphics.BitmapType;
        }
        dc.drawBitmap(-260+age*714/1400,0,reflection as Graphics.BitmapType);
        return true;
    }

    private function animated() as Boolean {
        return options.night==FaceSettings.DAYLIGHT && options.layout==FaceSettings.OPEN_HEART && options.balance;
    }

    function hold(x as Number,y as Number) as Boolean {
        if (sleeping || !options.touch || options.night!=FaceSettings.DAYLIGHT) { return false; }
        if ((x-227)*(x-227)+(y-227)*(y-227)<=52*52) {
            FaceSettings.save("Layout",(options.layout+1)%8);
        } else if (x>=164 && x<=290 && y>=280 && y<=390) {
            if (options.layout==FaceSettings.OPEN_HEART) { FaceSettings.save("Balance",!options.balance); }
            else if (options.layout==FaceSettings.MOONPHASE) { FaceSettings.save("LunarInfo",!options.lunarInfo); }
            else { FaceSettings.save("Seconds",!options.seconds); }
        } else { return false; }
        return true;
    }

    // Geometry and shadows stay cached during the seconds sweep and wake reflection.
    private function refreshFrame(clock as System.ClockTime) as Graphics.BufferedBitmapReference {
        var now = Time.now();
        var key = now.value() / 60;
        var changed = rendered != FaceSettings.revision;
        var cached = frame;
        if (cached != null && minuteKey == key && !changed) { return cached; }

        var date = Gregorian.info(now, Time.FORMAT_SHORT);
        if (options.night == FaceSettings.DAYLIGHT || options.night == FaceSettings.FULL) {
            data.refresh(date, key, options, minuteKey != key || changed);
        }
        if (cached == null) {
            cached = Graphics.createBufferedBitmap({:width => 454, :height => 454});
        }
        var canvas = (cached.get() as Graphics.BufferedBitmap).getDc();
        canvas.setAntiAlias(true);
        dial.paint(canvas, date, options);
        if (!animated()) {
            Hands.paint(canvas, clock, false, options, options.night == FaceSettings.DAYLIGHT ? 0 : accent);
        }
        dial.glass(canvas, options);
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
            if (changed) { options = new FaceOptions(); }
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
            dc.drawBitmap(0, 0, refreshFrame(clock));
            var ms = System.getTimer();
            var balance = animated();
            if (balance) {
                LayoutArt.balance(dc,options.metal,ms);
                Hands.paint(dc,clock,false,options,0);
            }
            var moving = wakeLight(dc,ms);
            var seconds = options.seconds && options.night==FaceSettings.DAYLIGHT;
            if (balance || moving) { sweep.start(); }
            else if (seconds && options.speed>0) { sweep.run(options.speed==1 ? 250 : 100); }
            else { sweep.stop(); }
            if (seconds) { Hands.seconds(dc,sweep.angle(clock.sec,options.speed),accent,options.layout); }
        }
        Hands.pivot(dc, accent, options.metal, options.night != FaceSettings.DAYLIGHT);
    }
}
