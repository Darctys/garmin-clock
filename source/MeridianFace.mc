import Toybox.Lang;
import Toybox.Graphics;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

class MeridianFace extends WatchUi.WatchFace {
    private var data as FaceData;
    private var dial as Dial;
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
        frame = null;
    }

    function onEnterSleep() as Void {
        sleeping = true;
        sweep.stop();
        frame = null;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        sleeping = false;
        scheduleKey = -1;
        minuteKey = -1;
        WatchUi.requestUpdate();
    }

    // The timer only moves the seconds hand. Rebuild the rest on demand.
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
        Hands.paint(canvas, clock, false, options, options.night == FaceSettings.DAYLIGHT ? 0 : accent);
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
            if (options.seconds && options.night == FaceSettings.DAYLIGHT) {
                Hands.seconds(dc, sweep.angle(clock.sec), accent);
            } else {
                sweep.stop();
            }
        }
        Hands.pivot(dc, accent, options.metal, options.night != FaceSettings.DAYLIGHT);
    }
}
