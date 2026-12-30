import Toybox.Lang;
import Toybox.Timer;
import Toybox.System;
import Toybox.WatchUi;

class SecondSweep {
    private var ticker as Timer.Timer or Null = null;
    private var tickFailed as Boolean = false;
    private var lastSecond as Number = -1;
    private var epoch as Number = 0;

    function tick() as Void {
        WatchUi.requestUpdate();
    }

    function stop() as Void {
        if (ticker != null) { ticker.stop(); ticker = null; }
        lastSecond = -1;
    }

    private var interval as Number = 0;

    function start() as Boolean {
        return run(100);
    }

    function run(period as Number) as Boolean {
        if (interval!=period) {
            stop();
            interval=period;
        }
        if (ticker == null && !tickFailed) {
            try {
                ticker = new Timer.Timer();
                ticker.start(method(:tick), period, true);
            } catch (ex) {
                ticker = null;
                tickFailed = true;
            }
        }
        return ticker != null;
    }

    function angle(second as Number,speed as Number) as Float {
        if (speed==0) { return second*6.0; }
        var t = System.getTimer();
        if (lastSecond != second) {
            lastSecond = second;
            epoch = t;
        }
        var ms = t - epoch;
        var rates=[1,4,10,5,6,8,1];
        ms = ms<0 ? 0 : (ms>=1000 ? 999 : ms);
        if (speed==6) {
            return second*6.0+(ms<100 ? 0.88 : (ms<200 ? -0.26 : 0.0));
        }
        var hz=rates[speed];
        var step=(ms*hz+450)/1000;
        return second*6.0+(step>=hz ? hz-1 : step)*6.0/hz;
    }
}
