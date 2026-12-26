"""Small generators. Usage: theme.py plasma DARKLY_DIR OUT | vsix SOURCE OUT | login KDEGLOBALS OUT_DIR | vscode-settings FILE | place CITY"""
import json, os, re, shutil, sys, urllib.parse, urllib.request, xml.dom.minidom, zipfile
cmd, *a = sys.argv[1:]
if cmd == "plasma":            # Darkly's Plasma theme, with a grey highlight in panels instead of the accent color
    src, out = a
    if os.path.isdir(out): shutil.rmtree(out)
    shutil.copytree(src, out)
    m = json.load(open(out + "/metadata.json")); m["KPlugin"].update(Id="nothing", Name="Nothing"); json.dump(m, open(out + "/metadata.json", "w"), indent=2)
    p = out + "/widgets/tabbar.svg"; s = open(p).read()
    fix = lambda t: t[0].replace('class="ColorScheme-Highlight"', "").replace("fill:currentColor", "fill:#2e2e2e") if 'class="ColorScheme-Highlight"' in t[0] else t[0]
    s = re.sub(r"<(?:rect|path)\b[^>]*>", fix, s); xml.dom.minidom.parseString(s); open(p, "w").write(s)
elif cmd == "vsix":
    src, out = a
    types = '<?xml version="1.0" encoding="utf-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension=".json" ContentType="application/json"/><Default Extension=".vsixmanifest" ContentType="text/xml"/></Types>'
    man = '<?xml version="1.0" encoding="utf-8"?><PackageManifest Version="2.0.0" xmlns="http://schemas.microsoft.com/developer/vsx-schema/2011"><Metadata><Identity Language="en-US" Id="nothing-dark" Version="1.0.0" Publisher="local"/><DisplayName>Nothing Dark</DisplayName><Description xml:space="preserve">Black, white and red theme</Description><Categories>Themes</Categories></Metadata><Installation><InstallationTarget Id="Microsoft.VisualStudio.Code"/></Installation><Dependencies/><Assets><Asset Type="Microsoft.VisualStudio.Code.Manifest" Path="extension/package.json" Addressable="true"/></Assets></PackageManifest>'
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", types); z.writestr("extension.vsixmanifest", man)
        z.write(src + "/package.json", "extension/package.json"); z.write(src + "/themes/nothing.json", "extension/themes/nothing.json")
elif cmd == "login":           # only theme settings are copied for the login screen, nothing personal
    src, out = a; keep = False; grp = ""; res = []; os.makedirs(out, exist_ok=True)
    allow = {"[General]": {"ColorScheme", "font", "menuFont", "toolBarFont", "smallestReadableFont", "fixed"}, "[KDE]": {"widgetStyle", "contrast"}}
    for l in open(src, encoding="utf-8"):
        if l.startswith("["):
            grp = l.strip(); keep = grp.startswith(("[Colors:", "[ColorEffects:")) or grp in ("[General]", "[Icons]", "[KDE]", "[WM]")
            if keep: res.append("\n" + l)
        elif keep and "=" in l and (grp not in allow or l.split("=")[0] in allow[grp]): res.append(l)
    open(out + "/kdeglobals", "w").write("".join(res).lstrip()); open(out + "/plasmarc", "w").write("[Theme]\nname=darkly\n")
elif cmd == "vscode-settings":
    f = a[0]; want = {"workbench.colorTheme": "Nothing Dark", "editor.fontFamily": "'JetBrains Mono', monospace", "terminal.integrated.fontFamily": "'JetBrains Mono', monospace", "window.titleBarStyle": "custom"}
    os.makedirs(os.path.dirname(f), exist_ok=True); cur = {}
    if os.path.exists(f) and open(f).read().strip():
        try: cur = json.load(open(f))
        except ValueError: sys.exit("  VS Code settings contain comments, so they were left alone. Pick the 'Nothing Dark' theme with Ctrl+K Ctrl+T.")
    cur.update(want); json.dump(cur, open(f, "w"), indent=2, ensure_ascii=False)
elif cmd == "place":           # city name -> JSON [name, latitude, longitude]
    u = "https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + urllib.parse.quote(a[0])
    r = json.load(urllib.request.urlopen(u, timeout=15)).get("results")
    if not r: sys.exit(1)
    print(json.dumps([r[0]["name"], str(round(r[0]["latitude"], 2)), str(round(r[0]["longitude"], 2))]))
