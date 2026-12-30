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

    function start() as Boolean {
        if (ticker == null && !tickFailed) {
            try {
                ticker = new Timer.Timer();
                ticker.start(method(:tick), 100, true);
            } catch (ex) {
                ticker = null;
                tickFailed = true;
            }
        }
        return ticker != null;
    }

    function angle(second as Number) as Float {
        start();
        var t = System.getTimer();
        if (lastSecond != second) {
            lastSecond = second;
            epoch = t;
        }
        var ms = t - epoch;
        return second * 6 + (ms < 0 ? 0.0 : (ms >= 1000 ? 5.99 : ms * 0.006));
    }
}
