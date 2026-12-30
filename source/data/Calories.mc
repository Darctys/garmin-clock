import Toybox.Lang;
import Toybox.Math;
import Toybox.Time.Gregorian;
import Toybox.UserProfile;

module Calories {
    function format(total as Number or Null, date as Gregorian.Info, mode as Number) as String {
        if (total == null) { return "--"; }
        if (mode != FaceSettings.ACTIVE) { return total.toString(); }

        var profile = UserProfile.getProfile();
        var year = profile.birthYear;
        if (year == null || year <= 0 || year >= date.year) { return "--"; }
        var seconds = date.hour * 3600 + date.min * 60 + date.sec;
        return estimate(total, seconds, date.year - year, profile.weight, profile.height, profile.gender);
    }

    // Mifflin-St Jeor resting expenditure, prorated since local midnight.
    function estimate(
        total as Number,
        seconds as Number,
        age as Number,
        grams as Number or Null,
        height as Number or Null,
        gender as UserProfile.Gender or Null
    ) as String {
        if (grams == null || grams <= 0 || height == null || height <= 0 ||
            (gender != UserProfile.GENDER_MALE && gender != UserProfile.GENDER_FEMALE)) {
            return "--";
        }
        var rest = grams / 100.0 + 6.25 * height - 5 * age
            + (gender == UserProfile.GENDER_MALE ? 5 : -161);
        if (rest <= 0) { return "--"; }
        var active = total - Math.round(rest * seconds / 86400.0).toNumber();
        return "~" + (active > 0 ? active : 0).toString();
    }
}
