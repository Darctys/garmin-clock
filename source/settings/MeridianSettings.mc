import Toybox.Lang;
import Toybox.Application.Properties;
import Toybox.WatchUi;

class MeridianSettings extends WatchUi.Menu2InputDelegate {
    private var root as WatchUi.Menu2;
    private var choices as Lang.Dictionary<Lang.String, Lang.Array<Lang.ResourceId>> = {};

    function initialize(menu as WatchUi.Menu2,group as Number) {
        Menu2InputDelegate.initialize();
        root = menu;
        if (group>=0) { section(group); return; }
        links([9,10,5,11,12,7,8]);
    }

    private const sections as Array<String> = [
        "Материалы и метки","Часовая и минутная","Секундная","Механика и GMT",
        "Стекло и свет","Показатели","Малые шкалы","Ночной режим","Управление",
        "Стили","Компоновка","Оформление","Стрелки"
    ];
    private function links(ids as Array<Number>) as Void {
        for (var i=0;i<ids.size();i++) {
            var id=ids[i];
            root.addItem(new WatchUi.MenuItem(sections[id],null,id,null));
        }
    }

    private function choicesForLayout() as Array<ResourceId> {
        return [
            Rez.Strings.Layout0, Rez.Strings.Layout1, Rez.Strings.Layout2, Rez.Strings.Layout3,
            Rez.Strings.Layout4, Rez.Strings.Layout5, Rez.Strings.Layout6, Rez.Strings.Layout7, Rez.Strings.Layout8, Rez.Strings.Layout9, Rez.Strings.Layout10, Rez.Strings.Layout11, Rez.Strings.Layout12, Rez.Strings.Layout13, Rez.Strings.Layout14, Rez.Strings.Layout15
        ] as Array<ResourceId>;
    }

    private function section(index as Number) as Void {
        if (index==9) {
            choices["Layout"] = choicesForLayout();
            root.addItem(new WatchUi.MenuItem("Carbon Gray DLC","5 готовых стилей","Carbon",null));
            root.addItem(new WatchUi.MenuItem("Atelier 1.7","8 стилей","Master",null));
            root.addItem(new WatchUi.MenuItem("Atelier 1.6","Готовые сочетания","Atelier",null));
            root.addItem(new WatchUi.MenuItem("Коллекция 1.5", "Сменить весь стиль", "Collection", null));
            root.addItem(new WatchUi.MenuItem("Мои стили", "10 готовых и 5 своих", "Styles", null));
        }
        if (index==10) {
            add("Layout", Rez.Strings.TitleLayout, choicesForLayout());
            root.addItem(new WatchUi.MenuItem("Конструктор","Позиции и размеры","Builder",null));
            links([3]);
        }
        if (index==11) { links([0,6,4]); }
        if (index==12) { links([1,2]); }
        if (index==0) {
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
                Rez.Strings.ChoiceTexture25, Rez.Strings.ChoiceTexture26, Rez.Strings.ChoiceTexture27, Rez.Strings.ChoiceTexture28, Rez.Strings.ChoiceTexture29, Rez.Strings.ChoiceTexture30, Rez.Strings.ChoiceTexture31, Rez.Strings.ChoiceTexture32, Rez.Strings.ChoiceTexture33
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
            toggle("Rim", Rez.Strings.TitleRim);
            percent("Depth",Rez.Strings.TitleDepth);
            add("Grain", Rez.Strings.TitleGrain, [Rez.Strings.Grain0, Rez.Strings.Grain1, Rez.Strings.Grain2, Rez.Strings.Grain3]);
            add("Chroma", Rez.Strings.TitleChroma, [Rez.Strings.Chroma0, Rez.Strings.Chroma1, Rez.Strings.Chroma2]);
            add("Logo", Rez.Strings.TitleLogo, [Rez.Strings.Logo0, Rez.Strings.Logo1]);
        }
        if (index==1) {
            add("HandFade", Rez.Strings.TitleSmart, [Rez.Strings.Fade0, Rez.Strings.Fade1,
                Rez.Strings.Fade2, Rez.Strings.Fade3, Rez.Strings.Fade4,
                Rez.Strings.Fade5,
                Rez.Strings.Fade6]);
            add("HandStyle", Rez.Strings.TitleHandStyle, [
                Rez.Strings.ChoiceHandStyle0,
                Rez.Strings.ChoiceHandStyle1,
                Rez.Strings.ChoiceHandStyle2,
                Rez.Strings.ChoiceHandStyle3,
                Rez.Strings.ChoiceHandStyle4,
                Rez.Strings.ChoiceHandStyle5, Rez.Strings.ChoiceHandStyle6, Rez.Strings.ChoiceHandStyle7, Rez.Strings.ChoiceHandStyle8, Rez.Strings.ChoiceHandStyle9, Rez.Strings.ChoiceHandStyle10, Rez.Strings.ChoiceHandStyle11
            ]);
            add("BladeWidth", Rez.Strings.TitleBladeWidth, [Rez.Strings.BladeWidth0, Rez.Strings.BladeWidth1, Rez.Strings.BladeWidth2, Rez.Strings.BladeWidth3, Rez.Strings.BladeWidth4]);
            add("BladeLength", Rez.Strings.TitleBladeLength, [Rez.Strings.BladeLength0, Rez.Strings.BladeLength1, Rez.Strings.BladeLength2, Rez.Strings.BladeLength3]);
        }
        if (index==2) {
            toggle("Seconds", Rez.Strings.TitleSeconds);
            add("Speed", Rez.Strings.TitleSpeed, [Rez.Strings.Speed0, Rez.Strings.Speed1, Rez.Strings.Speed2, Rez.Strings.Speed3, Rez.Strings.Speed4, Rez.Strings.Speed5, Rez.Strings.Speed6]);
            add("SecForm", Rez.Strings.TitleSecForm, [Rez.Strings.SecForm0, Rez.Strings.SecForm1, Rez.Strings.SecForm2, Rez.Strings.SecForm3]);
            add("Tail", Rez.Strings.TitleTail, [Rez.Strings.Tail0, Rez.Strings.Tail1, Rez.Strings.Tail2, Rez.Strings.Tail3, Rez.Strings.Tail4, Rez.Strings.Tail5]);
            add("SecMetal", Rez.Strings.TitleSecMetal, [Rez.Strings.SecMetal0, Rez.Strings.SecMetal1, Rez.Strings.SecMetal2]);
            add("SecTip", Rez.Strings.TitleSecTip, [Rez.Strings.SecTip0, Rez.Strings.SecTip1, Rez.Strings.SecTip2]);
            add("SecWidth", Rez.Strings.TitleSecWidth, [Rez.Strings.SecWidth0, Rez.Strings.SecWidth1, Rez.Strings.SecWidth2, Rez.Strings.SecWidth3]);
            add("SecColor", Rez.Strings.TitleSecColor, [Rez.Strings.SecColor0, Rez.Strings.SecColor1, Rez.Strings.SecColor2, Rez.Strings.SecColor3, Rez.Strings.SecColor4, Rez.Strings.SecColor5, Rez.Strings.SecColor6]);
        }
        if (index==3) {
            add("Engine", Rez.Strings.TitleEngine, [Rez.Strings.Engine0, Rez.Strings.Engine1, Rez.Strings.Engine2, Rez.Strings.Engine3]);
            toggle("LunarInfo", Rez.Strings.TitleLunarInfo);
            toggle("Balance", Rez.Strings.TitleBalance);
            add("Zone", Rez.Strings.TitleZone, [Rez.Strings.Zone0, Rez.Strings.Zone1, Rez.Strings.Zone2, Rez.Strings.Zone3, Rez.Strings.Zone4, Rez.Strings.Zone5, Rez.Strings.Zone6, Rez.Strings.Zone7, Rez.Strings.Zone8, Rez.Strings.Zone9, Rez.Strings.Zone10, Rez.Strings.Zone11, Rez.Strings.Zone12, Rez.Strings.Zone13, Rez.Strings.Zone14, Rez.Strings.Zone15, Rez.Strings.Zone16, Rez.Strings.Zone17, Rez.Strings.Zone18, Rez.Strings.Zone19, Rez.Strings.Zone20, Rez.Strings.Zone21, Rez.Strings.Zone22, Rez.Strings.Zone23, Rez.Strings.Zone24, Rez.Strings.Zone25, Rez.Strings.Zone26]);
            add("Cage", Rez.Strings.TitleCage, [Rez.Strings.Cage0, Rez.Strings.Cage1]);
        }
        if (index==4) {
            percent("Beam",Rez.Strings.TitleBeam);
            add("Bearing", Rez.Strings.TitleBearing, [Rez.Strings.Bearing0, Rez.Strings.Bearing1, Rez.Strings.Bearing2, Rez.Strings.Bearing3, Rez.Strings.Bearing4, Rez.Strings.Bearing5, Rez.Strings.Bearing6, Rez.Strings.Bearing7, Rez.Strings.Bearing8]);
            toggle("Dome",Rez.Strings.TitleDome);
            add("Lighting", Rez.Strings.TitleLighting, [
                Rez.Strings.ChoiceLighting0,
                Rez.Strings.ChoiceLighting1,
                Rez.Strings.ChoiceLighting2
            ]);
            add("Lens", Rez.Strings.TitleLens, [Rez.Strings.Lens0, Rez.Strings.Lens1, Rez.Strings.Lens2, Rez.Strings.Lens3, Rez.Strings.Lens4, Rez.Strings.Lens5]);
            add("Curve", Rez.Strings.TitleCurve, [Rez.Strings.Curve0, Rez.Strings.Curve1, Rez.Strings.Curve2]);
            add("Reflect", Rez.Strings.TitleReflect, [Rez.Strings.Reflect0, Rez.Strings.Reflect1, Rez.Strings.Reflect2]);
            add("Flash", Rez.Strings.TitleFlash, [Rez.Strings.Flash0, Rez.Strings.Flash1]);
        }
        if (index==5) {
            add("Left", Rez.Strings.TitleLeft, [
                Rez.Strings.ChoiceLeft0,
                Rez.Strings.ChoiceLeft1,
                Rez.Strings.ChoiceLeft2,
                Rez.Strings.ChoiceLeft3,
                Rez.Strings.ChoiceLeft4,
                Rez.Strings.ChoiceLeft5,
                Rez.Strings.ChoiceLeft6,
                Rez.Strings.ChoiceLeft7, Rez.Strings.ChoiceLeft8, Rez.Strings.ChoiceLeft9, Rez.Strings.ChoiceLeft10, Rez.Strings.ChoiceLeft11, Rez.Strings.ChoiceLeft12, Rez.Strings.ChoiceLeft13, Rez.Strings.ChoiceLeft14, Rez.Strings.ChoiceLeft15, Rez.Strings.ChoiceLeft16, Rez.Strings.ChoiceLeft17, Rez.Strings.ChoiceLeft18, Rez.Strings.ChoiceLeft19, Rez.Strings.ChoiceLeft20, Rez.Strings.ChoiceLeft21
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
        }
        if (index==6) {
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
        }
        if (index==7) {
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
            add("NightTrigger", Rez.Strings.TitleNightTrigger, [
                Rez.Strings.ManualNight, Rez.Strings.SolarNight, Rez.Strings.SleepNight, Rez.Strings.CustomNight
            ]);
            percent("MarkLume",Rez.Strings.TitleMarkLume);
            percent("HandLume",Rez.Strings.TitleHandLume);
            toggle("DimLume",Rez.Strings.TitleDimLume);
            root.addItem(new WatchUi.MenuItem(Rez.Strings.TitleNightStart, FaceSettings.timeLabel("NightStart"), "NightStart", null));
            root.addItem(new WatchUi.MenuItem(Rez.Strings.TitleNightEnd, FaceSettings.timeLabel("NightEnd"), "NightEnd", null));
        }
        if (index==8) {
            root.addItem(new WatchUi.MenuItem("Развести стрелки","На 5 секунд","Read",null));
            add("Profile", Rez.Strings.TitleProfile, [Rez.Strings.Profile0, Rez.Strings.Profile1, Rez.Strings.Profile2, Rez.Strings.Profile3]);
            toggle("AutoEco",Rez.Strings.TitleAutoEco);
            toggle("Touch", Rez.Strings.TitleTouch);
        }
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
        var id=item.getId();
        if (id instanceof Number) {
            var submenu=new WatchUi.Menu2({:title=>sections[id]});
            WatchUi.pushView(submenu,new MeridianSettings(submenu,id),WatchUi.SLIDE_LEFT);
            return;
        }
        var key = id as Lang.String;
        if (key.equals("Read")) {
            FaceSettings.readRequested=true;
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            WatchUi.requestUpdate();
            return;
        }
        if (key.equals("Builder")) {
            new BuilderMenu().open();
            return;
        }
        if (key.equals("Carbon")) {
            var carbonMenu=new WatchUi.Menu2({:title=>"Carbon Gray DLC"});
            for (var c=0;c<Styles.carbonNames.size();c++) {
                carbonMenu.addItem(new WatchUi.MenuItem(Styles.carbonNames[c],null,Styles.carbonStart+c,null));
            }
            WatchUi.pushView(carbonMenu,new CollectionChoice(self),WatchUi.SLIDE_LEFT);
            return;
        }
        if (key.equals("Master")) {
            var gallery17=new WatchUi.Menu2({:title=>"Atelier 1.7"});
            var labels17=choices["Layout"] as Array<ResourceId>;
            for (var n=8;n<16;n++) {
                gallery17.addItem(new WatchUi.MenuItem(labels17[n],null,n+8,null));
            }
            WatchUi.pushView(gallery17,new CollectionChoice(self),WatchUi.SLIDE_LEFT);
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
            for (var i=0; i<8; i++) {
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
        if (index>=Styles.carbonStart) { Styles.carbon(index-Styles.carbonStart); }
        else if (index>=16) { Styles.master(index-16); }
        else if (index>=8) { Styles.atelier(index-8); }
        else { Styles.collection(index); }
        parent.refreshStyle();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class BuilderMenu extends WatchUi.Menu2InputDelegate {
    var part as Number=-1;
    var axis as Number=-1;
    var menu as WatchUi.Menu2;
    private const labels as Array<String> =["Логотип","Дата","Погода","Калории","Левый","Правый","Турбийон"];
    function initialize() {
        Menu2InputDelegate.initialize();
        menu=new WatchUi.Menu2({:title=>"Конструктор"});
    }
    function open() as Void {
        for (var i=0;i<7;i++) { menu.addItem(new WatchUi.MenuItem(labels[i],null,i,null)); }
        WatchUi.pushView(menu,self,WatchUi.SLIDE_LEFT);
    }
    function onSelect(item as WatchUi.MenuItem) as Void {
        var id=item.getId() as Number;
        if (part<0) {
            var next=new BuilderMenu();
            next.part=id;
            next.menu=new WatchUi.Menu2({:title=>labels[id]});
            var dirs=["Горизонталь","Вертикаль","Размер"];
            for (var i=0;i<3;i++) { next.menu.addItem(new WatchUi.MenuItem(dirs[i],null,i,null)); }
            WatchUi.pushView(next.menu,next,WatchUi.SLIDE_LEFT);
        } else if (axis<0) {
            var k="Part"+(part*3+id);
            var list=new WatchUi.Menu2({:title=>item.getLabel()});
            for (var j=0;j<21;j++) {
                var text=id==2 ? (60+j*4).toString()+"%" : ((j-10)*6).toString()+" px";
                list.addItem(new WatchUi.MenuItem(text,null,j,null));
            }
            list.setFocus(Properties.getValue(k) as Number);
            var delegate=new BuilderMenu();
            delegate.part=part;
            delegate.axis=id;
            WatchUi.pushView(list,delegate,WatchUi.SLIDE_LEFT);
        } else {
            FaceSettings.save("Part"+(part*3+axis),id);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}
