// Places the desktop widgets as one block on the left (sizes fit a 1080p screen or larger).
var d = desktops()[0];
d.addWidget("local.nothing.clock", 96, 144, 256, 256);
var w = d.addWidget("local.nothing.weather", 368, 144, 256, 256);
if (setPlace) { w.currentConfigGroup = ["General"]; w.writeConfig("city", place[0]); w.writeConfig("latitude", place[1]); w.writeConfig("longitude", place[2]); w.reloadConfig(); }
d.addWidget("local.nothing.battery", 96, 416, 256, 256);
d.addWidget("local.nothing.stats", 368, 416, 256, 256);
d.addWidget("local.nothing.music", 96, 688, 528, 144);
