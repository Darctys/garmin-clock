import Toybox.Lang;
import Toybox.Application.Properties;
import Toybox.WatchUi;

class MeridianSettings extends WatchUi.Menu2InputDelegate {
    private var root as WatchUi.Menu2;
    private var choices as Lang.Dictionary<Lang.String, Lang.Array<Lang.ResourceId>> = {};

    function initialize(menu as WatchUi.Menu2) {
        Menu2InputDelegate.initialize();
        root = menu;
        root.addItem(new WatchUi.MenuItem("Atelier 1.6","Готовые сочетания","Atelier",null));
        root.addItem(new WatchUi.MenuItem("Развести стрелки","На 5 секунд","Read",null));
        add("NightMode", Rez.Strings.TitleNightMode, [
            Rez.Strings.ChoiceNightMode0,
            Rez.Strings.ChoiceNightMode1,
            Rez.Strings.ChoiceNightMode2,
            Rez.Strings.ChoiceNightMode3
        ]);
        add("Glow", Rez.Strings.TitleGlow, [
            Rez.Strings.ChoiceGlow0,
            Rez.Strings.ChoiceGlow1,
            Rez.Strings.ChoiceGlow2,
            Rez.Strings.ChoiceGlow3,
            Rez.Strings.ChoiceGlow4,
            Rez.Strings.ChoiceGlow5,
            Rez.Strings.ChoiceGlow6,
            Rez.Strings.ChoiceGlow7,
            Rez.Strings.ChoiceGlow8,
            Rez.Strings.ChoiceGlow9
        ]);
        add("Profile", Rez.Strings.TitleProfile, [Rez.Strings.Profile0, Rez.Strings.Profile1, Rez.Strings.Profile2, Rez.Strings.Profile3]);
        toggle("AutoEco",Rez.Strings.TitleAutoEco);
        add("NightTrigger", Rez.Strings.TitleNightTrigger, [
            Rez.Strings.ManualNight, Rez.Strings.SolarNight, Rez.Strings.SleepNight, Rez.Strings.CustomNight
        ]);
        add("Layout", Rez.Strings.TitleLayout, [
            Rez.Strings.Layout0, Rez.Strings.Layout1, Rez.Strings.Layout2, Rez.Strings.Layout3,
            Rez.Strings.Layout4, Rez.Strings.Layout5, Rez.Strings.Layout6, Rez.Strings.Layout7
        ]);
        root.addItem(new WatchUi.MenuItem("Коллекция 1.5", "Сменить весь стиль", "Collection", null));
        root.addItem(new WatchUi.MenuItem("Мои стили", "10 готовых и 5 своих", "Styles", null));
        add("DialColor", Rez.Strings.TitleDialColor, [
            Rez.Strings.ChoiceDialColor0,
            Rez.Strings.ChoiceDialColor1,
            Rez.Strings.ChoiceDialColor2,
            Rez.Strings.ChoiceDialColor3,
            Rez.Strings.ChoiceDialColor4,
            Rez.Strings.ChoiceDialColor5,
            Rez.Strings.ChoiceDialColor6,
            Rez.Strings.ChoiceDialColor7,
            Rez.Strings.ChoiceDialColor8,
            Rez.Strings.ChoiceDialColor9,
            Rez.Strings.ChoiceDialColor10,
            Rez.Strings.ChoiceDialColor11,
            Rez.Strings.ChoiceDialColor12
        ]);
        add("Texture", Rez.Strings.TitleTexture, [
            Rez.Strings.ChoiceTexture0,
            Rez.Strings.ChoiceTexture1,
            Rez.Strings.ChoiceTexture2,
            Rez.Strings.ChoiceTexture3,
            Rez.Strings.ChoiceTexture4,
            Rez.Strings.ChoiceTexture5,
            Rez.Strings.ChoiceTexture6,
            Rez.Strings.ChoiceTexture7,
            Rez.Strings.ChoiceTexture8,
            Rez.Strings.ChoiceTexture9,
            Rez.Strings.ChoiceTexture10,
            Rez.Strings.ChoiceTexture11,
            Rez.Strings.ChoiceTexture12,
            Rez.Strings.ChoiceTexture13,
            Rez.Strings.ChoiceTexture14,
            Rez.Strings.ChoiceTexture15,
            Rez.Strings.ChoiceTexture16,
            Rez.Strings.ChoiceTexture17,
            Rez.Strings.ChoiceTexture18,
            Rez.Strings.ChoiceTexture19,
            Rez.Strings.ChoiceTexture20,
            Rez.Strings.ChoiceTexture21,
            Rez.Strings.ChoiceTexture22,
            Rez.Strings.ChoiceTexture23,
            Rez.Strings.ChoiceTexture24,
            Rez.Strings.ChoiceTexture25
        ]);
        add("Engine", Rez.Strings.TitleEngine, [Rez.Strings.Engine0, Rez.Strings.Engine1, Rez.Strings.Engine2, Rez.Strings.Engine3]);
        percent("Depth",Rez.Strings.TitleDepth);
        percent("Beam",Rez.Strings.TitleBeam);
        add("Bearing", Rez.Strings.TitleBearing, [Rez.Strings.Bearing0, Rez.Strings.Bearing1, Rez.Strings.Bearing2, Rez.Strings.Bearing3, Rez.Strings.Bearing4, Rez.Strings.Bearing5, Rez.Strings.Bearing6, Rez.Strings.Bearing7, Rez.Strings.Bearing8]);
        toggle("Dome",Rez.Strings.TitleDome);
        percent("MarkLume",Rez.Strings.TitleMarkLume);
        percent("HandLume",Rez.Strings.TitleHandLume);
        toggle("DimLume",Rez.Strings.TitleDimLume);
        toggle("Touch", Rez.Strings.TitleTouch);
        toggle("LunarInfo", Rez.Strings.TitleLunarInfo);
        toggle("Balance", Rez.Strings.TitleBalance);
        add("HandFade", Rez.Strings.TitleSmart, [Rez.Strings.Fade0, Rez.Strings.Fade1,
            Rez.Strings.Fade2, Rez.Strings.Fade3, Rez.Strings.Fade4,
            Rez.Strings.Fade5,
            Rez.Strings.Fade6]);
        add("Speed", Rez.Strings.TitleSpeed, [Rez.Strings.Speed0, Rez.Strings.Speed1, Rez.Strings.Speed2]);
        add("HandStyle", Rez.Strings.TitleHandStyle, [
            Rez.Strings.ChoiceHandStyle0,
            Rez.Strings.ChoiceHandStyle1,
            Rez.Strings.ChoiceHandStyle2,
            Rez.Strings.ChoiceHandStyle3,
            Rez.Strings.ChoiceHandStyle4,
            Rez.Strings.ChoiceHandStyle5
        ]);
        add("Metal", Rez.Strings.TitleMetal, [
            Rez.Strings.ChoiceMetal0,
            Rez.Strings.ChoiceMetal1,
            Rez.Strings.ChoiceMetal2,
            Rez.Strings.ChoiceMetal3,
            Rez.Strings.ChoiceMetal4
        ]);
        add("Accent", Rez.Strings.TitleAccent, [
            Rez.Strings.ChoiceAccent0,
            Rez.Strings.ChoiceAccent1,
            Rez.Strings.ChoiceAccent2,
            Rez.Strings.ChoiceAccent3,
            Rez.Strings.ChoiceAccent4,
            Rez.Strings.ChoiceAccent5,
            Rez.Strings.ChoiceAccent6
        ]);
        add("Markers", Rez.Strings.TitleMarkers, [
            Rez.Strings.ChoiceMarkers0,
            Rez.Strings.ChoiceMarkers1,
            Rez.Strings.ChoiceMarkers2,
            Rez.Strings.ChoiceMarkers3,
            Rez.Strings.ChoiceMarkers4,
            Rez.Strings.ChoiceMarkers5,
            Rez.Strings.ChoiceMarkers6,
            Rez.Strings.ChoiceMarkers7
        ]);
        add("Lighting", Rez.Strings.TitleLighting, [
            Rez.Strings.ChoiceLighting0,
            Rez.Strings.ChoiceLighting1,
            Rez.Strings.ChoiceLighting2
        ]);
        add("SubColor", Rez.Strings.TitleSubColor, [
            Rez.Strings.ChoiceSubColor0,
            Rez.Strings.ChoiceSubColor1,
            Rez.Strings.ChoiceSubColor2,
            Rez.Strings.ChoiceSubColor3,
            Rez.Strings.ChoiceSubColor4,
            Rez.Strings.ChoiceSubColor5,
            Rez.Strings.ChoiceSubColor6
        ]);
        var backgrounds = [Rez.Strings.SharedBackground, Rez.Strings.ChoiceSubColor1,
            Rez.Strings.ChoiceSubColor2, Rez.Strings.ChoiceSubColor3, Rez.Strings.ChoiceSubColor4,
            Rez.Strings.ChoiceSubColor5, Rez.Strings.ChoiceSubColor6] as Array<ResourceId>;
        add("SubLeft", Rez.Strings.TitleSubLeft, backgrounds);
        add("SubRight", Rez.Strings.TitleSubRight, backgrounds);
        add("SubBottom", Rez.Strings.TitleSubBottom, backgrounds);
        add("SubSurface", Rez.Strings.TitleSubSurface, [
            Rez.Strings.ChoiceSubSurface0,
            Rez.Strings.ChoiceSubSurface1
        ]);
        add("SubRing", Rez.Strings.TitleSubRing, [
            Rez.Strings.ChoiceSubRing0,
            Rez.Strings.ChoiceSubRing1,
            Rez.Strings.ChoiceSubRing2,
            Rez.Strings.ChoiceSubRing3
        ]);
        add("SubTicks", Rez.Strings.TitleSubTicks, [
            Rez.Strings.ChoiceSubTicks0,
            Rez.Strings.ChoiceSubTicks1
        ]);
        add("SubMode", Rez.Strings.TitleSubMode, [
            Rez.Strings.ChoiceSubMode0,
            Rez.Strings.ChoiceSubMode1
        ]);
        root.addItem(new WatchUi.MenuItem(Rez.Strings.TitleNightStart, FaceSettings.timeLabel("NightStart"), "NightStart", null));
        root.addItem(new WatchUi.MenuItem(Rez.Strings.TitleNightEnd, FaceSettings.timeLabel("NightEnd"), "NightEnd", null));
        add("Left", Rez.Strings.TitleLeft, [
            Rez.Strings.ChoiceLeft0,
            Rez.Strings.ChoiceLeft1,
            Rez.Strings.ChoiceLeft2,
            Rez.Strings.ChoiceLeft3,
            Rez.Strings.ChoiceLeft4,
            Rez.Strings.ChoiceLeft5,
            Rez.Strings.ChoiceLeft6,
            Rez.Strings.ChoiceLeft7
        ]);
        add("Right", Rez.Strings.TitleRight, choices["Left"] as Lang.Array<Lang.ResourceId>);
        add("Bottom", Rez.Strings.TitleBottom, choices["Left"] as Lang.Array<Lang.ResourceId>);
        add("CaloriesPosition", Rez.Strings.TitleCaloriesPosition, [
            Rez.Strings.ChoiceCaloriesPosition0,
            Rez.Strings.ChoiceCaloriesPosition1,
            Rez.Strings.ChoiceCaloriesPosition2,
            Rez.Strings.ChoiceCaloriesPosition3
        ]);
        add("CalorieType", Rez.Strings.TitleCalorieType, [
            Rez.Strings.CalorieTotal,
            Rez.Strings.CalorieActive
        ]);
        add("Calendar", Rez.Strings.TitleCalendar, [
            Rez.Strings.ChoiceCalendar0,
            Rez.Strings.ChoiceCalendar1,
            Rez.Strings.ChoiceCalendar2,
            Rez.Strings.ChoiceCalendar3
        ]);
        toggle("TopWeather", Rez.Strings.TitleTopWeather);
        toggle("Rim", Rez.Strings.TitleRim);
        toggle("Seconds", Rez.Strings.TitleSeconds);
    }

    function refreshStyle() as Void {
        for (var i=0; i<Styles.keys.size(); i++) {
            var key = Styles.keys[i];
            var index = root.findItemById(key);
            if (index < 0) { continue; }
            var item = root.getItem(index);
            if (item instanceof WatchUi.ToggleMenuItem) {
                item.setEnabled(Properties.getValue(key) as Boolean);
            } else if (item != null) {
                if (choices[key]==null) {
                    item.setSubLabel(Properties.getValue(key).toString()+"%");
                    continue;
                }
                var labels = choices[key] as Array<ResourceId>;
                item.setSubLabel(labels[Properties.getValue(key) as Number]);
            }
        }
    }

    private function percent(key as String,title as ResourceId) as Void {
        root.addItem(new WatchUi.MenuItem(title,Properties.getValue(key).toString()+"%",key,null));
    }

    private function toggle(key as String, title as ResourceId) as Void {
        root.addItem(new WatchUi.ToggleMenuItem(title, null, key, Properties.getValue(key) as Lang.Boolean, null));
    }

    private function add(key as String, title as ResourceId, options as Lang.Array<Lang.ResourceId>) as Void {
        choices[key] = options;
        root.addItem(new WatchUi.MenuItem(title, options[Properties.getValue(key) as Lang.Number], key, null));
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var key = item.getId() as Lang.String;
        if (key.equals("Read")) {
            FaceSettings.readRequested=true;
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            WatchUi.requestUpdate();
            return;
        }
        if (key.equals("Atelier")) {
            var gallery16 = new WatchUi.Menu2({:title=>"Atelier 1.6"});
            var names16=["Лазурит","Тигровый глаз","Оникс Skeleton","Нефрит","Ледяной кристалл","Эмаль Grand Feu","Чёрный перламутр","Метеорит Pro"];
            for (var j=0;j<names16.size();j++) {
                gallery16.addItem(new WatchUi.MenuItem(names16[j],null,j+8,null));
            }
            WatchUi.pushView(gallery16,new CollectionChoice(self),WatchUi.SLIDE_LEFT);
            return;
        }
        if (key.equals("Collection")) {
            var gallery = new WatchUi.Menu2({:title=>"Коллекция 1.5"});
            var names = choices["Layout"] as Array<ResourceId>;
            for (var i=0; i<names.size(); i++) {
                gallery.addItem(new WatchUi.MenuItem(names[i],null,i,null));
            }
            WatchUi.pushView(gallery,new CollectionChoice(self),WatchUi.SLIDE_LEFT);
            return;
        }
        if (key.equals("Styles")) {
            new StyleMenu(self).open();
            return;
        }
        if (key.equals("NightStart") || key.equals("NightEnd")) {
            new NightPicker(item).open();
            return;
        }
        if (item instanceof WatchUi.ToggleMenuItem) {
            FaceSettings.save(key, item.isEnabled());
            return;
        }
        if (choices[key]==null) {
            new PercentPicker(item).open();
            return;
        }
        var options = choices[key] as Lang.Array<Lang.ResourceId>;
        var menu = new WatchUi.Menu2({:title => item.getLabel()});
        for (var i = 0; i < options.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(options[i], null, i, null));
        }
        menu.setFocus(Properties.getValue(key) as Lang.Number);
        WatchUi.pushView(menu, new MeridianChoice(item), WatchUi.SLIDE_LEFT);
    }
}

class MeridianChoice extends WatchUi.Menu2InputDelegate {
    private var parentItem as WatchUi.MenuItem;

    function initialize(item as WatchUi.MenuItem) {
        Menu2InputDelegate.initialize();
        parentItem = item;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        FaceSettings.save(parentItem.getId() as Lang.String, item.getId() as Lang.Number);
        parentItem.setSubLabel(item.getLabel());
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class CollectionChoice extends WatchUi.Menu2InputDelegate {
    private var parent as MeridianSettings;
    function initialize(owner as MeridianSettings) {
        Menu2InputDelegate.initialize();
        parent = owner;
    }
    function onSelect(item as WatchUi.MenuItem) as Void {
        var index=item.getId() as Number;
        if (index>=8) { Styles.atelier(index-8); }
        else { Styles.collection(index); }
        parent.refreshStyle();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
