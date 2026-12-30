import Toybox.Application;
import Toybox.WatchUi;

class MeridianApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onSettingsChanged() as Void {
        FaceSettings.invalidate();
    }

    function getSettingsView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] or Null {
        var menu = new WatchUi.Menu2({:title => "Meridian 73"});
        return [menu, new MeridianSettings(menu)];
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new MeridianFace()];
    }
}
