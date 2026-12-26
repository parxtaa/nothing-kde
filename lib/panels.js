// Replaces all panels with a top bar and a dock, and clears earlier copies of these widgets.
var old = panels();
var bar = new Panel;
bar.location = "top"; bar.height = 32; bar.floating = false; bar.hiding = "none"; bar.opacity = "opaque"; bar.lengthMode = "fill";
var menu = bar.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"]; menu.writeConfig("icon", "@ICON@");
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("local.nothing.barclock");
bar.addWidget("org.kde.plasma.panelspacer");
bar.addWidget("org.kde.plasma.systemtray");
bar.addWidget("local.nothing.peek");
var dock = new Panel;
dock.location = "bottom"; dock.height = 56; dock.floating = true; dock.lengthMode = "fit"; dock.alignment = "center"; dock.opacity = "opaque"; dock.hiding = "dodgewindows";
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"]; tasks.writeConfig("launchers", @LAUNCHERS@);
old.forEach(function (p) { p.remove(); });
desktops().forEach(function (d) {
    ["clock", "weather", "battery", "stats", "music"].forEach(function (n) { d.widgets("local.nothing." + n).forEach(function (w) { w.remove(); }); });
});
