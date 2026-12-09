"""Builds app/renderer/icons.js, the app's own icons, from the Headless line set.
Run from the repo:  python3 tools/app-icons/build.py
To add an icon, add its name (the part after ic-line-) to the list and run again."""
import re, os, json
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
A = R + '/app'
# ---- icons
names = ['plus','git-diff','note','play','rotate-left','share','minus','maximize','panel-left-close','panel-left-open','x-mark','trash','stop','chevron-left','refresh','dots-horizontal','edit','bug','download','arrow-left','eye','frame','workflow','moon','sun']
icons = {}
for n in names:
    s = open(f'{R}/design-system/systems/headless/icons/svg/ic-line-{n}.svg').read()
    inner = re.search(r'<svg[^>]*>(.*)</svg>', s, re.S).group(1).strip()
    inner = re.sub(r'(fill|stroke)="#[0-9A-Fa-f]{3,8}"', r'\1="currentColor"', inner)
    icons[n] = re.sub(r'\s*\n\s*', '', inner)
open(A + '/renderer/icons.js', 'w').write(
"// The app's own icons: the Headless line set (design-system/systems/headless/icons/svg/ic-line-*.svg),\n"
"// copied here as drawing code in the text colour. Made by a script; add a name there to add an icon.\n"
"window.ICONS = " + json.dumps(icons, indent=2) + ";\n")

