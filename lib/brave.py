"""Nothing theme for Brave: changes only appearance settings, and can undo them.
Usage: brave.py apply|undo CONFIG_DIR PREVIOUS_SETTINGS_FILE [WALLPAPER]
Brave rewrites its settings on exit, so this waits up to 2 minutes for it to close."""
import json, os, shutil, sys, time
mode, base, save = sys.argv[1:4]
prof = os.path.join(base, "Default"); path = os.path.join(prof, "Preferences"); IMG = "nothing.png"
NTP = "brave.new_tab_page."
WANT = {"extensions.theme.system_theme": 1, "browser.custom_chrome_frame": True, NTP + "show_background_image": True,
        NTP + "custom_background_image_list": None, NTP + "background": {"type": "custom_image", "random": False, "selected_value": IMG}}
def running():
    for p in filter(str.isdigit, os.listdir("/proc")):
        try:
            if os.readlink(f"/proc/{p}/exe").startswith("/opt/brave.com/"): return True
        except OSError: pass
    return False
if running():
    print("  Close Brave completely to continue (waiting up to 2 minutes)...", flush=True)
    end = time.time() + 120
    while running():
        if time.time() > end: sys.exit("  Brave is still open, so it was skipped. Close it and run this again.")
        time.sleep(0.5)
    time.sleep(1)
with open(path, encoding="utf-8") as f: prefs = json.load(f)
def get(k):
    d = prefs
    for x in k.split("."):
        if not isinstance(d, dict) or x not in d: return None
        d = d[x]
    return d
def put(k, v):
    *a, b = k.split("."); d = prefs
    for x in a: d = d.setdefault(x, {})
    if v is None: d.pop(b, None)
    else: d[b] = v
if mode == "apply":
    os.makedirs(os.path.dirname(save), exist_ok=True)
    if not os.path.exists(save):
        with open(save, "w") as f: json.dump({k: get(k) for k in WANT}, f)
    WANT[NTP + "custom_background_image_list"] = [i for i in (get(NTP + "custom_background_image_list") or []) if i != IMG] + [IMG]
    os.makedirs(prof + "/sanitized_background_images", exist_ok=True)
    shutil.copyfile(sys.argv[4], f"{prof}/sanitized_background_images/{IMG}")
    for k, v in WANT.items(): put(k, v)
else:
    with open(save) as f:
        for k, v in json.load(f).items(): put(k, v)
tmp = path + ".nothing-tmp"
with open(tmp, "w", encoding="utf-8") as f: json.dump(prefs, f, ensure_ascii=False, separators=(",", ":"))
os.chmod(tmp, os.stat(path).st_mode & 0o777)
if running(): os.remove(tmp); sys.exit("  Brave was reopened, so nothing changed. Close it and run this again.")
os.replace(tmp, path)
if mode == "undo": os.remove(save)
print("  Brave: done")
