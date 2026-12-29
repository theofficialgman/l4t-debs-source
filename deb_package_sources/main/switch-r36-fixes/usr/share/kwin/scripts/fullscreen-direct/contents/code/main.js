// Switch desktop effects off while a window is full screen and not minimised, so that it goes straight to the display.
// Why: docs/video.md, "Full-screen windows without KWin"
var ours = [];   // windows whose blocksCompositing we set
function update() {
    var fs = false;
    workspace.clientList().forEach(function (c) {
        var want = c.normalWindow && c.fullScreen && !c.minimized;
        var i = ours.indexOf(c.windowId);
        if (want) {
            fs = true;
            if (i < 0) ours.push(c.windowId);
            if (!c.blocksCompositing) c.blocksCompositing = true;
        } else if (i >= 0) {
            ours.splice(i, 1);
            c.blocksCompositing = false;
        }
    });
    // Firefox asks for effects to stay on, which takes the setting back: recheck.
    if (fs != timer.active) { if (fs) timer.start(); else timer.stop(); }
}
var timer = new QTimer();
timer.interval = 1000;
timer.timeout.connect(update);
function add(c) {
    if (!c) return;
    c.fullScreenChanged.connect(update);
    c.minimizedChanged.connect(update);
    update();
}
workspace.clientList().forEach(add);
workspace.clientAdded.connect(add);
workspace.clientRemoved.connect(function (c) {
    var i = c ? ours.indexOf(c.windowId) : -1;
    if (i >= 0) ours.splice(i, 1);
    update();
});
