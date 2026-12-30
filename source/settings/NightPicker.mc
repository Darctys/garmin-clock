import Toybox.Lang;
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Application.Properties;

class ClockColumn extends WatchUi.PickerFactory {
    private var count as Number;
    function initialize(size as Number) {
        PickerFactory.initialize();
        count = size;
    }

    function getSize() as Number { return count; }
    function getValue(index as Number) as Object or Null { return index; }

    function getDrawable(index as Number, selected as Boolean) as WatchUi.Drawable or Null {
        return new WatchUi.Text({:text => index.format("%02d"), :font => Graphics.FONT_NUMBER_HOT,
            :color => selected ? 0x85ffc5 : Graphics.COLOR_WHITE,
            :locX => WatchUi.LAYOUT_HALIGN_CENTER, :locY => WatchUi.LAYOUT_VALIGN_CENTER});
    }
}

class NightPicker extends WatchUi.PickerDelegate {
    private var parent as WatchUi.MenuItem;
    private var key as String;

    function initialize(item as WatchUi.MenuItem) {
        PickerDelegate.initialize();
        parent = item;
        key = item.getId() as String;
    }

    function open() as Void {
        var title = new WatchUi.Text({:text => parent.getLabel(), :color => Graphics.COLOR_WHITE,
            :locX => WatchUi.LAYOUT_HALIGN_CENTER, :locY => WatchUi.LAYOUT_VALIGN_BOTTOM});
        var colon = new WatchUi.Text({:text => ":", :font => Graphics.FONT_MEDIUM,
            :color => Graphics.COLOR_WHITE, :locX => WatchUi.LAYOUT_HALIGN_CENTER,
            :locY => WatchUi.LAYOUT_VALIGN_CENTER});
        var picker = new WatchUi.Picker({:title => title,
            :pattern => [new ClockColumn(24), colon, new ClockColumn(60)],
            :defaults => [Properties.getValue(key+"Hour") as Number, 0, Properties.getValue(key+"Minute") as Number]});
        WatchUi.pushView(picker, self, WatchUi.SLIDE_LEFT);
    }

    function onCancel() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    function onAccept(values as Array) as Boolean {
        var hour = values[0] as Number;
        var minute = values[2] as Number;
        Properties.setValue(key+"Hour", hour);
        FaceSettings.save(key+"Minute", minute);
        parent.setSubLabel(FaceSettings.timeLabel(key));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}

class PercentPicker extends WatchUi.PickerDelegate {
    private var parent as WatchUi.MenuItem;
    private var key as String;
    function initialize(item as WatchUi.MenuItem) {
        PickerDelegate.initialize();
        parent=item;
        key=item.getId() as String;
    }
    function open() as Void {
        var title=new WatchUi.Text({:text=>parent.getLabel(),:color=>Graphics.COLOR_WHITE,
            :locX=>WatchUi.LAYOUT_HALIGN_CENTER,:locY=>WatchUi.LAYOUT_VALIGN_BOTTOM});
        WatchUi.pushView(new WatchUi.Picker({:title=>title,:pattern=>[new ClockColumn(101)],
            :defaults=>[Properties.getValue(key) as Number]}),self,WatchUi.SLIDE_LEFT);
    }
    function onCancel() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
    function onAccept(values as Array) as Boolean {
        var v=values[0] as Number;
        FaceSettings.save(key,v);
        parent.setSubLabel(v.toString()+"%");
        return onCancel();
    }
}
