"""Nothing theme for Firefox. Usage: firefox.py apply|undo SOURCE_DIR"""
import configparser, os, re, shutil, sys
mode, src = sys.argv[1:3]; home = os.path.expanduser("~"); MARK = "Nothing theme"
KEYS = r'activity-stream\.(feeds\.section\.topstories|feeds\.topsites|showSponsored|showSponsoredTopSites|showWeather|widgets\.enabled)"'
def profile():
    for base in (home + "/.config/mozilla/firefox", home + "/.mozilla/firefox"):
        for ini, want in (("installs.ini", None), ("profiles.ini", "1")):
            c = configparser.ConfigParser(interpolation=None, strict=False); c.read(f"{base}/{ini}")
            for s in c.sections():
                p = c[s].get("Default") if want is None else (c[s].get("Path") if c[s].get("Default") == want else None)
                if p and os.path.exists(os.path.join(base, p, "prefs.js")): return os.path.join(base, p)
if any(open(f"/proc/{p}/comm").read().strip() == "firefox" for p in os.listdir("/proc") if p.isdigit() and os.path.exists(f"/proc/{p}/comm")):
    sys.exit("  Firefox is open, so it was skipped. Close it and run this again.")
P = profile()
if not P: sys.exit("  Firefox has no profile yet, so it was skipped. Open Firefox once, close it, and run this again.")
files = {"user.js": P + "/user.js", "userChrome.css": P + "/chrome/userChrome.css", "userContent.css": P + "/chrome/userContent.css"}
ours = lambda f: MARK in open(f, encoding="utf-8").read()
prefs = open(P + "/prefs.js", encoding="utf-8").read().splitlines(True)
if mode == "apply":
    for f in files.values():
        if os.path.exists(f) and not ours(f): sys.exit(f"  Firefox already has your own {os.path.basename(f)}, so it was skipped.")
    os.makedirs(P + "/chrome", exist_ok=True)
    for n, f in files.items(): shutil.copyfile(f"{src}/{n}", f)
    out = [l for l in prefs if not re.search(KEYS, l)] + open(src + "/firefox-newtab-prefs.txt").read().splitlines(True)
else:
    for f in files.values():
        if os.path.exists(f) and ours(f): os.remove(f)
    if os.path.isdir(P + "/chrome") and not os.listdir(P + "/chrome"): os.rmdir(P + "/chrome")
    drop = KEYS + r'|"toolkit\.legacyUserProfileCustomizations\.stylesheets"|"layout\.css\.prefers-color-scheme\.content-override"'
    out = [re.sub(r'("extensions\.activeThemeID", )"firefox-compact-dark@mozilla\.org"', r'\1"default-theme@mozilla.org"', l) for l in prefs if not re.search(drop, l)]
tmp = P + "/prefs.js.nothing-tmp"; open(tmp, "w", encoding="utf-8").write("".join(out)); os.chmod(tmp, 0o600); os.replace(tmp, P + "/prefs.js")
print("  Firefox: done")
