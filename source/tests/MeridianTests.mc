import Toybox.Lang;
import Toybox.Test;
import Toybox.UserProfile;
import Toybox.Weather;
import Toybox.Graphics;
import Toybox.Time;
import Toybox.Time.Gregorian;

(:test)
function calorieModes(logger as Test.Logger) as Boolean {
    var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
    Test.assertEqual("1200", Calories.format(1200, date, 0));
    Test.assertEqual("--", Calories.format(null, date, FaceSettings.ACTIVE));
    Test.assertEqual("~360", Calories.estimate(1200, 43200, 30, 70000, 180, UserProfile.GENDER_MALE));
    Test.assertEqual("~0", Calories.estimate(10, 43200, 30, 70000, 180, UserProfile.GENDER_MALE));
    Test.assertEqual("--", Calories.estimate(1200, 43200, 30, 70000, null, UserProfile.GENDER_MALE));
    return true;
}

(:test)
function weatherGroups(logger as Test.Logger) as Boolean {
    Test.assertEqual(WeatherSymbols.SUN, WeatherSymbols.fromCondition(Weather.CONDITION_CLEAR));
    Test.assertEqual(WeatherSymbols.RAIN, WeatherSymbols.fromCondition(Weather.CONDITION_DRIZZLE));
    Test.assertEqual(WeatherSymbols.MIX, WeatherSymbols.fromCondition(Weather.CONDITION_WINTRY_MIX));
    Test.assert(WeatherSymbols.fromCondition(null) == null);
    return true;
}

(:test)
function gaugeValues(logger as Test.Logger) as Boolean {
    var data = new FaceData();
    data.charge = 50;
    var battery = new MetricValue(FaceSettings.BATTERY, data);
    Test.assertEqual("50%", battery.value);
    Test.assertEqual(0.5, battery.ratio);
    var pulse = new MetricValue(FaceSettings.HEART, data);
    Test.assertEqual("--", pulse.value);
    Test.assert(pulse.ratio == null);
    return true;
}

(:test)
function dialLayouts(logger as Test.Logger) as Boolean {
    var frame = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    var options = new FaceOptions();
    var data = new FaceData();
    var dial = new Dial(data);
    var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
    for (var i = 0; i < 26; i++) {
        options.night = FaceSettings.DAYLIGHT;
        options.accent = 6;
        options.texture = i % 15;
        options.markers = i % 7;
        options.lighting = i % 3;
        options.subMode = i % 2;
        options.subColor = (i/2) % 7;
        options.subLeft = i%7;
        options.subRight = (i+3)%7;
        options.subBottom = (i+5)%7;
        options.subSurface = (i/3) % 2;
        options.subRing = i % 4;
        options.subTicks = (i/4) % 2;
        options.handStyle = i % 6;
        options.metal = i % 5;
        options.theme = i / 2;
        options.rim = i % 2 == 1;
        options.position = (i % 4) as FaceSettings.Position;
        options.calendar = (i % 4) as FaceSettings.Calendar;
        options.left = (i % 8) as FaceSettings.Metric;
        options.bottom = i == 2 ? FaceSettings.OFF : FaceSettings.STEPS;
        data.refresh(date, 0, options, i == 0);
        dial.paint(dc, date, options);
        Hands.paint(dc, Toybox.System.getClockTime(), false, options, 0);
        dial.glass(dc,options);
    }
    return true;
}

(:test)
function faceLifecycle(logger as Test.Logger) as Boolean {
    var frame = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    var face = new MeridianFace();
    face.onUpdate(dc);
    face.onUpdate(dc);
    FaceSettings.invalidate();
    face.onUpdate(dc);
    face.onEnterSleep();
    face.onUpdate(dc);
    face.onExitSleep();
    face.onUpdate(dc);
    face.onHide();
    return true;
}

(:test)
function nightLayouts(logger as Test.Logger) as Boolean {
    var frame = Graphics.createBufferedBitmap({:width => 454, :height => 454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    var options = new FaceOptions();
    var dial = new Dial(new FaceData());
    var date = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
    options.theme = FaceSettings.RACING;
    options.night = FaceSettings.FULL;
    options.glow = 0;
    Test.assertEqual(0x85ffc5, dial.accentColor(options));
    options.glow = 6;
    Test.assertEqual(0xff5447, dial.accentColor(options));
    for (var i=0; i<21; i++) {
        options.night = (1 + i/7) as FaceSettings.Night;
        options.glow = i%7;
        options.calendar = (i%4) as FaceSettings.Calendar;
        options.position = (i%4) as FaceSettings.Position;
        dial.paint(dc, date, options);
    }
    options.night = FaceSettings.DAYLIGHT;
    options.accent = 6;
    Test.assertEqual(0xffbb56, dial.accentColor(options));
    return true;
}

(:test)
function scheduleBoundaries(logger as Test.Logger) as Boolean {
    var options = new FaceOptions();
    options.style = FaceSettings.MINIMAL;
    options.trigger = FaceSettings.MANUAL;
    Test.assertEqual(FaceSettings.MINIMAL, NightSchedule.resolve(options, 720));
    options.trigger = FaceSettings.CUSTOM;
    options.startMinute = 1320;
    options.endMinute = 420;
    Test.assertEqual(FaceSettings.DAYLIGHT, NightSchedule.resolve(options, 1319));
    Test.assertEqual(FaceSettings.MINIMAL, NightSchedule.resolve(options, 1320));
    Test.assertEqual(FaceSettings.MINIMAL, NightSchedule.resolve(options, 0));
    Test.assertEqual(FaceSettings.MINIMAL, NightSchedule.resolve(options, 419));
    Test.assertEqual(FaceSettings.DAYLIGHT, NightSchedule.resolve(options, 420));
    options.style = FaceSettings.DAYLIGHT;
    Test.assertEqual(FaceSettings.DAYLIGHT, NightSchedule.resolve(options, 0));
    Test.assert(!NightSchedule.contains(720, 720, 720));
    Test.assert(NightSchedule.contains(720, 700, 780));
    Test.assert(!NightSchedule.contains(780, 700, 780));
    return true;
}

(:test)
function garminSchedules(logger as Test.Logger) as Boolean {
    Test.assertEqual(true, NightSchedule.solarWindow(1080, 64800, 21600));
    Test.assertEqual(false, NightSchedule.solarWindow(360, 64800, 21600));
    Test.assert(NightSchedule.solarWindow(0, null, 21600) == null);
    Test.assert(NightSchedule.solarWindow(0, 0, 0) == null);
    var early = new Time.Moment(21600);
    var late = new Time.Moment(79200);
    Test.assertEqual(true, NightSchedule.sleepWindow(60,late,early,null,null));
    Test.assertEqual(false, NightSchedule.sleepWindow(720,early,late,null,null));
    Test.assertEqual(true, NightSchedule.sleepWindow(60,null,null,new Time.Duration(79200),new Time.Duration(21600)));
    Test.assert(NightSchedule.sleepWindow(60,null,null,null,null) == null);
    Test.assertEqual(true, NightSchedule.solarWindow(720, 14694, 67006));
    Test.assertEqual(false, NightSchedule.solarWindow(1200, 14694, 67006));
    var options = new FaceOptions();
    options.style = FaceSettings.DATE_ONLY;
    options.trigger = FaceSettings.SOLAR;
    var mode = NightSchedule.resolve(options, 720);
    Test.assert(mode == FaceSettings.DATE_ONLY || mode == FaceSettings.DAYLIGHT);
    options.trigger = FaceSettings.SLEEP_PLAN;
    mode = NightSchedule.resolve(options, 720);
    Test.assert(mode == FaceSettings.DATE_ONLY || mode == FaceSettings.DAYLIGHT);
    return true;
}

(:test)
function styleRoundTrip(logger as Test.Logger) as Boolean {
    var original = Styles.current();
    var metric = new FaceOptions().left;
    try {
        // Use an isolated key so the five watch slots are never touched by tests.
        Styles.save(99);
        for (var i=0; i<Styles.presets.size(); i++) {
            var expected = Styles.presets[i];
            Test.assert(Styles.valid(expected));
            var previous = new FaceOptions().layout;
            Styles.apply(expected);
            var actual = Styles.current();
            Test.assertEqual(Styles.keys.size(),actual.size());
            Test.assertEqual(expected.size()==17 ? previous : expected[17],actual[17]);
            for (var j=0; j<expected.size(); j++) { Test.assertEqual(expected[j],actual[j]); }
            Test.assertEqual(metric,new FaceOptions().left);
        }
        var saved = Styles.read(99) as Array<Number>;
        Styles.apply(saved);
        var restored = Styles.current();
        for (var i=0; i<original.size(); i++) { Test.assertEqual(original[i],restored[i]); }
    } finally {
        Styles.apply(original);
        Toybox.Application.Storage.deleteValue("style1_99");
    }
    return true;
}

(:test)
function wakeReflection(logger as Test.Logger) as Boolean {
    var frame = Graphics.createBufferedBitmap({:width=>454,:height=>454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    var saved = Styles.current();
    var night = Toybox.Application.Properties.getValue("NightMode") as Number;
    try {
        FaceSettings.save("Flash",1);
        FaceSettings.save("Lens",1);
        FaceSettings.save("Dome",true);
        FaceSettings.save("Beam",67);
        FaceSettings.save("Seconds",false);
        for (var i=0; i<4; i++) {
            FaceSettings.save("Lighting",i==3 ? 2 : i);
            FaceSettings.save("NightMode",i==3 ? 1 : 0);
            var face = new MeridianFace();
            face.onEnterSleep();
            face.onExitSleep();
            var now = Toybox.System.getTimer();
            Test.assertEqual(i==1 || i==2,face.wakeLight(dc,now+700));
            Test.assert(!face.wakeLight(dc,now+1400));
            face.onEnterSleep();
            Test.assert(!face.wakeLight(dc,now+1500));
            face.onHide();
        }
    } finally {
        Styles.apply(saved);
        FaceSettings.save("NightMode",night);
    }
    return true;
}

(:test)
function collectionLayouts(logger as Test.Logger) as Boolean {
    var original = Styles.current();
    var frame = Graphics.createBufferedBitmap({:width=>454,:height=>454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    var info = Gregorian.info(Time.now(),Time.FORMAT_SHORT);
    var data = new FaceData();
    var dial = new Dial(data);
    try {
        for (var i=0; i<8; i++) {
            Styles.collection(i);
            var options = new FaceOptions();
            Test.assertEqual(i,options.layout);
            Test.assertEqual(i!=FaceSettings.DRESS,options.seconds);
            options.night = FaceSettings.DAYLIGHT;
            data.refresh(info,0,options,i==0);
            for (var j=0; j<2; j++) {
                if (j==1) {
                    options.rim=true;
                    options.markers=(i+2)%7;
                    options.metal=(i+1)%5;
                    options.handStyle=(i+3)%6;
                }
                dial.paint(dc,info,options);
                Hands.paint(dc,Toybox.System.getClockTime(),false,options,0);
                Hands.seconds(dc,120,0xff1111,options.layout);
            }
            var before = Styles.current();
            Styles.save(98);
            FaceSettings.save("Layout",(i+1)%8);
            var after = Styles.current();
            Test.assertEqual((i+1)%8,after[17]);
            for (var k=0;k<before.size();k++) { if (k!=17) { Test.assertEqual(before[k],after[k]); } }
            Styles.apply(Styles.read(98) as Array<Number>);
            Test.assertEqual(i,new FaceOptions().layout);
        }
    } finally {
        Styles.apply(original);
        Toybox.Application.Storage.deleteValue("style1_98");
    }
    return true;
}

(:test)
function lunarCycle(logger as Test.Logger) as Boolean {
    Test.assertEqual(0.0,LayoutArt.phase(947182440));
    Test.assertEqual(0.0,LayoutArt.phase(947182440+2551443));
    Test.assert(LayoutArt.phase(947182440-1)>0.99);
    var full = LayoutArt.phase(947182440+1275721);
    Test.assert(full>0.499 && full<0.501);
    return true;
}

(:test)
class TouchProbe extends MeridianFace {
    var launched as Toybox.Complications.Type or Null=null;
    function initialize() { MeridianFace.initialize(); }
    function openMetric(kind as Toybox.Complications.Type) as Boolean {
        launched=kind;
        return true;
    }
}

(:test)
function interactiveStyles(logger as Test.Logger) as Boolean {
    var original = Styles.current();
    var previous = new FaceOptions();
    var frame = Graphics.createBufferedBitmap({:width=>454,:height=>454});
    var dc = (frame.get() as Graphics.BufferedBitmap).getDc();
    try {
        FaceSettings.save("NightMode",0);
        FaceSettings.save("NightTrigger",0);
        FaceSettings.save("Touch",true);
        for (var i=0;i<3;i++) {
            Styles.apply(Styles.presets[i]);
            FaceSettings.save("HandFade",2);
            FaceSettings.save("Speed",i);
            FaceSettings.save("Balance",true);
            if (i==0) { FaceSettings.save("Bottom",FaceSettings.STEPS); }
            var face = new TouchProbe();
            face.onUpdate(dc);
            var before = new FaceOptions();
            Test.assert(!face.hold(0,0));
            Test.assert(face.hold(227,330));
            face.onUpdate(dc);
            var after = new FaceOptions();
            if (i==0) {
                Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_STEPS,face.launched);
                Test.assert(!face.hold(168,381));
                Test.assertEqual(before.seconds,after.seconds);
            }
            if (i==1) { Test.assert(before.lunarInfo!=after.lunarInfo); }
            if (i==2) { Test.assert(!after.balance); }
            Test.assert(face.hold(227,227));
            Test.assertEqual((before.layout+1)%16,new FaceOptions().layout);
            face.onEnterSleep();
            Test.assert(!face.hold(227,227));
            face.onHide();
        }
        FaceSettings.save("Touch",false);
        Test.assert(!new MeridianFace().hold(227,227));
    } finally {
        Styles.apply(original);
        FaceSettings.save("NightMode",previous.style);
        FaceSettings.save("NightTrigger",previous.trigger);
        FaceSettings.save("Touch",previous.touch);
        FaceSettings.save("Bottom",previous.bottom);
    }
    return true;
}

(:test)
function visibilityAndMoon(logger as Test.Logger) as Boolean {
    var opts=new FaceOptions();
    opts.layout=FaceSettings.CHRONOGRAPH;
    opts.bottom=FaceSettings.STEPS;
    opts.position=FaceSettings.HIDDEN;
    var zones=Hands.fields(opts);
    var levels=Hands.mask(0.0,1.0,185,zones);
    Test.assertEqual(0,levels[0]);
    Test.assertEqual(100,levels[48]);
    Test.assert(levels[14]>0 && levels[14]<100);
    Test.assertEqual(0,levels[92]);
    var edge=Hands.mask(-0.587785,0.809017,185,zones);
    Test.assertEqual(100,edge[38]);
    opts.layout=FaceSettings.OPEN_HEART;
    opts.engine=0;
    levels=Hands.mask(0.0,1.0,185,Hands.fields(opts));
    Test.assertEqual(100,levels[50]);
    Test.assertEqual(0,Hands.mask(0.0,-1.0,185,Hands.fields(opts))[50]);
    opts.engine=3;
    Test.assertEqual(100,Hands.mask(0.0,-1.0,185,Hands.fields(opts))[18]);
    Test.assertEqual(0,Hands.mask(0.0,1.0,185,Hands.fields(opts))[50]);
    opts.layout=FaceSettings.MOONPHASE;
    Test.assertEqual(100,Hands.mask(0.0,1.0,185,Hands.fields(opts))[48]);
    Test.assertEqual("НОВОЛУНИЕ  0%",LayoutArt.lunarText(0.0));
    Test.assertEqual("ПОЛНОЛУНИЕ  100%",LayoutArt.lunarText(0.5));
    Test.assertEqual("III ЧЕТВ.  50%",LayoutArt.lunarText(0.75));
    return true;
}

(:test)
function handFadeLevels(logger as Test.Logger) as Boolean {
    var original=Styles.current();
    var frame=Graphics.createBufferedBitmap({:width=>454,:height=>454});
    var dc=(frame.get() as Graphics.BufferedBitmap).getDc();
    var old=original.slice(0,22) as Array<Number>;
    try {
        old[19]=0;
        Styles.apply(old);
        Test.assertEqual(0,new FaceOptions().fade);
        old[19]=1;
        Styles.apply(old);
        Test.assertEqual(2,new FaceOptions().fade);
        var opts=new FaceOptions();
        opts.layout=FaceSettings.CHRONOGRAPH;
        opts.bottom=FaceSettings.STEPS;
        for (var i=0;i<5;i++) {
            FaceSettings.save("HandFade",i);
            Styles.save(97);
            FaceSettings.save("HandFade",(i+1)%5);
            Styles.apply(Styles.read(97) as Array<Number>);
            opts.fade=new FaceOptions().fade;
            Test.assertEqual(i,opts.fade);
            for (var j=0;j<6;j++) {
                opts.handStyle=j;
                Hands.hand(dc,180,185,false,opts,0,Hands.finish(1),227,1.0,1.0);
            }
        }
    } finally {
        Styles.apply(original);
        Toybox.Application.Storage.deleteValue("style1_97");
    }
    return true;
}

(:test)
function atelierGallery(logger as Test.Logger) as Boolean {
    var saved=Styles.current();
    var prev=new FaceOptions();
    var frame=Graphics.createBufferedBitmap({:width=>454,:height=>454});
    var dc=(frame.get() as Graphics.BufferedBitmap).getDc();
    try {
        FaceSettings.save("NightMode",0);
        FaceSettings.save("NightTrigger",0);
        FaceSettings.save("AutoEco",false);
        FaceSettings.save("Profile",3);
        for (var i=0;i<8;i++) {
            Styles.atelier(i);
            var opts=new FaceOptions();
            Test.assertEqual(i+18,opts.texture);
            Test.assertEqual(67,opts.beam);
            Test.assertEqual(3,opts.profile);
            Test.assertEqual(2,opts.fade);
            var face=new MeridianFace();
            face.onUpdate(dc);
            face.onUpdate(dc);
            Test.assertEqual(i==0 || i==1 || i==2 || i==6,face.dynamicAt(4000));
            face.onEnterSleep();
            face.onUpdate(dc);
            face.onHide();
        }
        Styles.atelier(0);
        FaceSettings.save("Profile",2);
        FaceSettings.save("HandFade",6);
        FaceSettings.save("Touch",true);
        var preview=new MeridianFace();
        preview.onUpdate(dc);
        Test.assert(preview.dynamicAt(2999));
        Test.assert(!preview.dynamicAt(3000));
        Test.assert(preview.hold(227,227));
        Test.assertEqual(7,new FaceOptions().layout);
        Test.assertEqual(1.0,preview.reveal(2400));
        Test.assertEqual(0.0,preview.reveal(5000));
        preview.onUpdate(dc);
        FaceSettings.save("Profile",1);
        preview.onUpdate(dc);
        Test.assert(!preview.dynamicAt(10));
        preview.onHide();
        var legacy=saved.slice(0,23) as Array<Number>;
        Test.assert(Styles.valid(legacy));
    } finally {
        Styles.apply(saved);
        FaceSettings.save("Profile",prev.profile);
        FaceSettings.save("AutoEco",prev.autoEco);
        FaceSettings.save("Touch",prev.touch);
        FaceSettings.save("NightTrigger",prev.trigger);
        FaceSettings.save("NightMode",prev.style);
    }
    return true;
}

(:test)
function atelierControls(logger as Test.Logger) as Boolean {
    var o=new FaceOptions();
    o.profile=3;
    o.autoEco=true;
    o.dimLume=true;
    o.bearing=8;
    o.resolve(1260,15);
    Test.assertEqual(2,o.cadence());
    Test.assertEqual(100,o.dim);
    var x=o.lightX;
    o.resolve(300,14);
    Test.assertEqual(0,o.cadence());
    Test.assert(o.dim<60);
    Test.assert(x!=o.lightX);
    o.autoEco=false;
    o.resolve(0,10);
    Test.assertEqual(2,o.cadence());
    Test.assertEqual(0x7f7f7f,Atelier.level(0xffffff,50));
    var dc=(Graphics.createBufferedBitmap({:width=>454,:height=>454}).get() as Graphics.BufferedBitmap).getDc();
    o.fade=5;
    o.layout=FaceSettings.CHRONOGRAPH;
    o.bottom=FaceSettings.STEPS;
    Hands.hand(dc,180,185,false,o,0,Hands.finish(0),227,1.0,1.0);
    return true;
}

(:test)
function masterGallery(logger as Test.Logger) as Boolean {
    var saved=Styles.current();
    var old=new FaceOptions();
    var frame=Graphics.createBufferedBitmap({:width=>454,:height=>454});
    var dc=(frame.get() as Graphics.BufferedBitmap).getDc();
    try {
        FaceSettings.save("NightMode",0);
        FaceSettings.save("AutoEco",false);
        FaceSettings.save("Profile",0);
        Test.assert(Styles.valid(saved.slice(0,32) as Array<Number>));
        for (var group=0;group<13;group++) {
            var child=new MeridianSettings(new Toybox.WatchUi.Menu2({:title=>"Test"}),group);
            child.refreshStyle();
        }
        var menu=new MeridianSettings(new Toybox.WatchUi.Menu2({:title=>"Test"}),-1);
        for (var i=0;i<8;i++) {
            logger.debug("Atelier 1.7 " + i);
            Styles.master(i);
            menu.refreshStyle();
            var o=new FaceOptions();
            Test.assertEqual(26+i,o.texture);
            Test.assertEqual(8+i,o.layout);
            Test.assertEqual(5,o.cadence());
            FaceSettings.save("Lens",i%6);
            FaceSettings.save("SecForm",i%4);
            FaceSettings.save("Tail",i%6);
            FaceSettings.save("Speed",i%7);
            FaceSettings.save("Part14",i+7);
            FaceSettings.save("Grain",i%4);
            FaceSettings.save("BladeWidth",i%5);
            FaceSettings.save("BladeLength",i%4);
            FaceSettings.save("Part18",8);
            var snapshot=Styles.current();
            Test.assert(Styles.valid(snapshot));
            Styles.apply(snapshot);
            Test.assertEqual(-12,new FaceOptions().offset(18));
            var face=new MeridianFace();
            face.onUpdate(dc);
            Test.assertEqual(i==0 || i==6,face.dynamicAt(4000));
            face.onEnterSleep();
            face.onUpdate(dc);
            face.onHide();
        }
        var data=new FaceData();
        data.steps=450;
        data.goal=1000;
        for (var j=8;j<=21;j++) {
            var v=new MetricValue(j as FaceSettings.Metric,data);
            Test.assert(v.unit.length()>0);
            if (j==FaceSettings.REMAIN) { Test.assertEqual("550",v.value); }
        }
    } finally {
        Styles.apply(saved);
        FaceSettings.save("NightMode",old.style);
        FaceSettings.save("Profile",old.profile);
        FaceSettings.save("AutoEco",old.autoEco);
    }
    return true;
}

(:test)
function carbonGallery(logger as Test.Logger) as Boolean {
    var saved=Styles.current();
    var old=new FaceOptions();
    var buffer=Graphics.createBufferedBitmap({:width=>454,:height=>454});
    var dc=(buffer.get() as Graphics.BufferedBitmap).getDc();
    var layouts=[14,8,9,0,7];
    var textures=[32,26,27,25,20];
    var hands=[11,6,7,9,4];
    var face=new MeridianFace();
    try {
        FaceSettings.save("NightMode",0);
        FaceSettings.save("Zone",9);
        Test.assertEqual(5,Styles.carbonNames.size());
        for (var i=0;i<5;i++) {
            FaceSettings.save("Part14",3);
            Styles.carbon(i);
            var o=new FaceOptions();
            Test.assertEqual(layouts[i],o.layout);
            Test.assertEqual(textures[i],o.texture);
            Test.assertEqual(hands[i],o.handStyle);
            Test.assertEqual(i!=4,o.seconds);
            Test.assertEqual(0,o.offset(14));
            Test.assertEqual(9,o.zone);
            Test.assertEqual(old.profile,o.profile);
            Test.assertEqual(old.left,o.left);
            Test.assertEqual(old.right,o.right);
            Test.assertEqual(old.bottom,o.bottom);
            Test.assert(Styles.valid(Styles.current()));
            face.onUpdate(dc);
        }
    } finally {
        face.onHide();
        Styles.apply(saved);
        FaceSettings.save("NightMode",old.style);
    }
    return true;
}

(:test)
function renderedTouchTargets(logger as Test.Logger) as Boolean {
    var frame=Graphics.createBufferedBitmap({:width=>454,:height=>454});
    var dc=(frame.get() as Graphics.BufferedBitmap).getDc();
    var data=new FaceData();
    var dial=new Dial(data);
    var date=Gregorian.info(Time.now(),Time.FORMAT_SHORT);
    var o=new FaceOptions();
    o.night=FaceSettings.DAYLIGHT;
    o.layout=FaceSettings.CHRONOGRAPH;
    o.calendar=FaceSettings.BOTH;
    o.weather=true;
    o.left=FaceSettings.HEART;
    o.right=FaceSettings.BATTERY;
    o.bottom=FaceSettings.STEPS;
    o.position=FaceSettings.INSIDE;
    dial.paint(dc,date,o);
    Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_HEART_RATE,data.at(130,227));
    Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_BATTERY,data.at(324,227));
    Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_STEPS,data.at(227,324));
    Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_CALORIES,data.at(227,357));
    Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_CURRENT_WEATHER,data.at(227,104));
    Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_CALENDAR_EVENTS,data.at(227,137));
    o.layout=FaceSettings.BICOMPAX;
    dial.paint(dc,date,o);
    Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_STEPS,data.at(327,227));
    o.layout=FaceSettings.TOURBILLON;
    o.left=FaceSettings.BODY;
    o.parts[12]=10;
    o.parts[14]=-10;
    o.right=FaceSettings.OFF;
    dial.paint(dc,date,o);
    Test.assertEqual(Toybox.Complications.COMPLICATION_TYPE_BODY_BATTERY,data.at(175,235));
    Test.assert(data.at(115,235)==null);
    Test.assert(data.at(339,235)==null);
    o.layout=FaceSettings.GRAND;
    dial.paint(dc,date,o);
    Test.assert(data.at(175,235)==null);
    Test.assert(data.at(227,148)==null);
    return true;
}
