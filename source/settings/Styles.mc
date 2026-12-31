import Toybox.Application.Properties;
import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.WatchUi;

module Styles {
    // Layout was appended in 1.5. Do not persist metrics or sleep schedules.
    const keys as Array<String> = [
        "DialColor","Texture","HandStyle","Metal","Accent","Markers","Lighting",
        "SubColor","SubSurface","SubRing","SubTicks","SubMode","Rim","Seconds","SubLeft","SubRight","SubBottom","Layout","Speed","Smart","Balance","LunarInfo","HandFade",
        "Engine","Depth","Beam","Bearing","Dome","MarkLume","HandLume","DimLume","Glow",
        "Lens","Curve","Reflect","Flash","Grain","Chroma","BladeWidth","BladeLength","SecForm","Tail","SecMetal","SecTip","SecWidth","SecColor","Zone","Logo","Cage","Part0","Part1","Part2","Part3","Part4","Part5","Part6","Part7","Part8","Part9","Part10","Part11","Part12","Part13","Part14","Part15","Part16","Part17","Part18","Part19","Part20"
    ];
    const counts as Array<Number> = [13,34,12,5,7,8,3,7,2,4,2,2,2,2,7,7,7,16,7,2,2,2,7,4,101,101,9,2,101,101,2,10,6,3,3,2,4,3,5,4,4,6,3,3,4,7,27,2,2,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21,21];
    const names as Array<String> = [
        "Malachite","Pearl Moon","Marble Heart",
        "Meteorite","British Classic","Midnight","Arctic","Vintage 73","Racing","Deep Ocean"
    ];
    const presets as Array<Array<Number>> = [
        [1,15,0,1,1,7,1,1,1,1,1,0,0,1,0,0,0,0],
        [9,17,4,0,5,7,1,3,1,1,1,0,0,1,0,0,0,5],
        [3,16,3,2,1,7,1,1,1,1,1,0,0,1,0,0,0,7],
        [8,7,0,1,6,0,1,1,1,2,1,0,0,1,0,0,0],
        [8,3,0,1,6,4,1,0,1,1,1,0,0,1,0,0,0],
        [10,8,4,2,6,5,1,1,0,1,0,0,0,1,0,0,0],
        [9,9,2,0,6,6,2,6,1,1,1,0,0,1,0,0,0],
        [0,12,4,3,0,2,1,2,0,1,0,0,0,1,0,0,0],
        [3,11,1,0,0,3,1,1,1,3,1,1,1,1,0,0,0],
        [2,10,2,0,6,1,2,3,1,2,1,0,0,1,0,0,0]
    ];

    // Dial, texture, hands, metal, markers in gallery order.
    const gallery as Array<Array<Number>> = [
        [8,7,0,1,0], [0,12,4,2,2], [2,0,2,0,1], [3,13,5,3,3],
        [11,9,1,4,4], [2,8,0,1,0], [4,1,4,1,6], [10,14,3,2,5]
    ];

    function collection(index as Number) as Void {
        var row = gallery[index];
        apply([row[0],row[1],row[2],row[3],6,row[4],1,0,1,2,1,0,0,index==FaceSettings.DRESS ? 0 : 1,0,0,0,index]);
    }

    // Layout, metal, hands, engine, dial colour. Energy policy is global.
    function atelier(index as Number) as Void {
        var recipes=[[7,1,2,1,2],[7,1,4,2,7],[7,2,2,3,10],[0,1,0,1,1],
            [5,0,4,1,9],[1,3,4,1,0],[7,0,0,2,3],[4,0,1,1,6]] as Array<Array<Number>>;
        var row=recipes[index];
        apply([row[4],18+index,row[2],row[1],6,7,2,1,1,1,1,0,0,1,0,0,0,row[0],
            2,1,1,1,2,row[3],84,67,0,1,90,95,1,0]);
    }

    function master(i as Number) as Void {
        var metals=[1,0,2,0,1,1,2,0];
        var hands=[6,7,8,9,10,6,11,9];
        apply([2,26+i,hands[i],metals[i],1,7,2,1,1,1,1,0,0,1,0,0,0,8+i,
            5,1,1,1,(i==0 || i==6) ? 0 : 2,1,95,67,0,1,90,95,1,0]);
        var values=[1,1,1,1,0,1,2,2,1,1,1,1,1,2,15,1,1];
        for (var j=32;j<keys.size();j++) {
            Properties.setValue(keys[j],j<49 ? values[j-32] : 10);
        }
    }

    const carbonNames as Array<String> = [
        "Stealth Titanium", "British Racing", "Midnight Blue",
        "Graphite Executive", "Black & Rose Gold"
    ];
    const carbonStart as Number = 24;

    function carbon(i as Number) as Void {
        if (i<0 || i>=carbonNames.size()) { return; }
        // Theme, material, hands, metal, accent, layout, glow, lens, second colour.
        var recipes = [
            [3,32,11,3,0,FaceSettings.GRAND,3,3,1],
            [1,26,6,1,1,FaceSettings.TOURBILLON,4,1,2],
            [2,27,7,0,2,FaceSettings.GMT,3,3,6],
            [3,25,9,3,0,FaceSettings.CHRONOGRAPH,7,5,1],
            [10,20,4,2,1,FaceSettings.OPEN_HEART,4,1,2]
        ] as Array<Array<Number>>;
        var row=recipes[i];
        var open=i==0 || i==1 || i==4;
        var values=[
            row[0],row[1],row[2],row[3],row[4],7,2,
            1,1,1,1,0,0,i==4 ? 0 : 1,0,0,0,row[5],
            5,1,1,1,open ? 0 : 2,i==4 ? 2 : 1,
            i==4 ? 63 : 95,67,0,1,90,95,1,row[6],
            row[7],1,1,1,0,1,2,2,
            i==1 ? 1 : 0,i==1 ? 1 : 0,i==1 ? 1 : 0,0,1,row[8],
            Properties.getValue("Zone") as Number,1,1
        ] as Array<Number>;
        // Neutral positions and scales. Keep the owner's GMT offset and data fields.
        for (var j=0;j<21;j++) { values.add(10); }
        apply(values);
    }

    function current() as Array<Number> {
        var values = [] as Array<Number>;
        for (var i=0; i<keys.size(); i++) {
            var v = Properties.getValue(keys[i]);
            if (v instanceof Boolean) { values.add(v ? 1 : 0); }
            else { values.add(v as Number); }
        }
        return values;
    }

    function valid(values as Array<Number>) as Boolean {
        if (values.size()!=keys.size() && values.size()!=32 && values.size()!=17 && values.size()!=18 && values.size()!=22 && values.size()!=23) { return false; }
        for (var i=0; i<values.size(); i++) {
            if (values[i]<0 || values[i]>=counts[i]) { return false; }
        }
        return true;
    }

    function apply(values as Array<Number>) as Void {
        if (!valid(values)) { return; }
        for (var i=0; i<values.size(); i++) {
            if (i==19) {
                // Legacy slots stored only the transparency switch.
                if (values.size()==22) { Properties.setValue("HandFade",values[i]==0 ? 0 : 2); }
                continue;
            }
            if (Properties.getValue(keys[i]) instanceof Boolean) {
                Properties.setValue(keys[i],values[i]==1);
            } else {
                Properties.setValue(keys[i],values[i]);
            }
        }
        FaceSettings.invalidate();
    }

    function save(slot as Number) as Void {
        var data = [] as Array<Storage.ValueType>;
        var values = current();
        for (var i=0; i<values.size(); i++) { data.add(values[i]); }
        Storage.setValue("style1_"+slot,data);
    }

    function read(slot as Number) as Array<Number> or Null {
        var stored = Storage.getValue("style1_"+slot);
        if (!(stored instanceof Array)) { return null; }
        var values = stored as Array<Number>;
        return valid(values) ? values : null;
    }
}

class StyleMenu extends WatchUi.Menu2InputDelegate {
    private var parent as MeridianSettings;
    private var slot as Number = 0;
    private var selected as WatchUi.MenuItem or Null = null;

    function initialize(owner as MeridianSettings) {
        Menu2InputDelegate.initialize();
        parent = owner;
    }

    function open() as Void {
        var menu = new WatchUi.Menu2({:title=>"Мои стили"});
        for (var i=0; i<Styles.names.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(Styles.names[i],null,i,null));
        }
        for (var i=1; i<=5; i++) {
            menu.addItem(new WatchUi.MenuItem("Стиль "+i,Styles.read(i)==null ? "Пусто" : "Сохранён",-i,null));
        }
        WatchUi.pushView(menu,self,WatchUi.SLIDE_LEFT);
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId() as Number;
        if (id>=0) {
            Styles.apply(Styles.presets[id]);
            parent.refreshStyle();
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return;
        }
        slot = -id;
        selected = item;
        var actions = new WatchUi.Menu2({:title=>item.getLabel()});
        var empty = Styles.read(slot)==null;
        if (!empty) { actions.addItem(new WatchUi.MenuItem("Применить",null,0,null)); }
        actions.addItem(new WatchUi.MenuItem(empty ? "Сохранить" : "Перезаписать","Текущий вид",1,null));
        WatchUi.pushView(actions,new SlotAction(self),WatchUi.SLIDE_LEFT);
    }

    function finish(saveStyle as Boolean) as Void {
        if (saveStyle) {
            Styles.save(slot);
            (selected as WatchUi.MenuItem).setSubLabel("Сохранён");
        } else {
            var values = Styles.read(slot);
            if (values != null) {
                Styles.apply(values);
                parent.refreshStyle();
            }
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class SlotAction extends WatchUi.Menu2InputDelegate {
    private var owner as StyleMenu;
    function initialize(menu as StyleMenu) {
        Menu2InputDelegate.initialize();
        owner = menu;
    }
    function onSelect(item as WatchUi.MenuItem) as Void {
        owner.finish((item.getId() as Number)==1);
    }
}
