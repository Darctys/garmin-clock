import Toybox.Application;
import Toybox.WatchUi;

class MeridianApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
        // Consume the old opt-out once, before either settings or face is opened.
        if (!(Application.Properties.getValue("Smart") as Toybox.Lang.Boolean)) {
            Application.Properties.setValue("HandFade",0);
            Application.Properties.setValue("Smart",true);
        }
    }

    function onSettingsChanged() as Void {
        FaceSettings.invalidate();
    }

    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        var menu = new WatchUi.Menu2({:title => "Meridian 73"});
        return [menu, new MeridianSettings(menu,-1)];
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var face = new MeridianFace();
        return [face,new MeridianTouch(face)];
    }
}

class MeridianTouch extends WatchUi.WatchFaceDelegate {
    private var face as MeridianFace;
    function initialize(view as MeridianFace) {
        WatchFaceDelegate.initialize();
        face=view;
    }
    function onPress(event as WatchUi.ClickEvent) as Toybox.Lang.Boolean {
        var xy=event.getCoordinates();
        return face.hold(xy[0],xy[1]);
    }
}
