import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class MintTimeApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Lang.Dictionary or Null) as Void {}
    function onStop(state as Lang.Dictionary or Null) as Void {}

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new MintTimeView()];
    }
}
