import Toybox.Lang;
import Toybox.Time;
import Toybox.UserProfile;
import Toybox.Complications;

module NightSchedule {
    // Local minutes, start inclusive and end exclusive.
    function contains(now as Number, start as Number, end as Number) as Boolean {
        if (start == end) { return false; }
        return start < end ? now >= start && now < end : now >= start || now < end;
    }

    function sleepWindow(now as Number, bed as Time.Moment or Null, wake as Time.Moment or Null,
                         usualBed as Time.Duration or Null, usualWake as Time.Duration or Null) as Boolean or Null {
        if (bed != null && wake != null && bed.value() != wake.value()) {
            // During the sleep interval the next event is the wake-up.
            return wake.value() < bed.value();
        }
        if (usualBed != null && usualWake != null && usualBed.value() != usualWake.value()) {
            return contains(now, usualBed.value()/60, usualWake.value()/60);
        }
        return null;
    }

    function solarWindow(now as Number, sunset as Number or Null, sunrise as Number or Null) as Boolean or Null {
        if (sunset == null || sunrise == null || sunset < 0 || sunrise < 0 ||
            sunset >= 86400 || sunrise >= 86400 || sunset/60 == sunrise/60) { return null; }
        return contains(now, sunset/60, sunrise/60);
    }

    function solarTime(kind as Complications.Type) as Number or Null {
        var value = Complications.getComplication(new Complications.Id(kind)).value;
        return value instanceof Number ? value : null;
    }

    function automatic(trigger as FaceSettings.Trigger, now as Number) as Boolean or Null {
        try {
            if (trigger == FaceSettings.SOLAR) {
                return solarWindow(now, solarTime(Complications.COMPLICATION_TYPE_SUNSET),
                                    solarTime(Complications.COMPLICATION_TYPE_SUNRISE));
            }
            if (trigger == FaceSettings.SLEEP_PLAN) {
                var profile = UserProfile.getProfile();
                return sleepWindow(now, profile.upcomingSleepTime, profile.upcomingWakeTime,
                                   profile.sleepTime, profile.wakeTime);
            }
        } catch (e instanceof Lang.Exception) {
            // Missing device data falls back to the configured local interval.
        }
        return null;
    }

    function resolve(options as FaceOptions, now as Number) as FaceSettings.Night {
        if (options.style == FaceSettings.DAYLIGHT || options.trigger == FaceSettings.MANUAL) {
            return options.style;
        }
        var enabled = automatic(options.trigger, now);
        if (enabled == null) { enabled = contains(now, options.startMinute, options.endMinute); }
        return enabled ? options.style : FaceSettings.DAYLIGHT;
    }
}
