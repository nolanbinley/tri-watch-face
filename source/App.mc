import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class RampApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new FaceView()];
    }

    // Opened on the watch: hold UP > Watch Face > Ramp > settings
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        var menu = Prefs.buildMenu();
        return [menu, new PrefsDelegate(menu)];
    }
}
