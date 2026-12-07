# Patches Obsidian's main.js so app:// requests without a frame (e.g. worker
# script loads) don't crash the webRequest handler and hang forever.
import json, os, struct, sys
path = sys.argv[1]
d = open(path, 'rb').read()
hsize = struct.unpack('<I', d[12:16])[0]
h = json.loads(d[16:16 + hsize])
base = 8 + struct.unpack('<I', d[4:8])[0]
body = d[base:]
f = h['files']['main.js']; off = int(f['offset']); size = f['size']
js = body[off:off + size].decode()
old = 'let{frame:d,url:g}=i,C=d.origin,'
new = 'let{frame:d,url:g}=i,C=d?d.origin:he.slice(0,-1),'
if js.count(old) != 1:
    sys.exit('obsidian main.js changed; patch no longer applies - remove the override')
js = js.replace(old, new).encode(); delta = len(js) - size
f['size'] = len(js); f.pop('integrity', None)
def walk(node):
    for v in node.get('files', {}).values():
        if 'files' in v: walk(v)
        elif 'offset' in v and int(v['offset']) > off: v['offset'] = str(int(v['offset']) + delta)
walk(h)
body = body[:off] + js + body[off + size:]
hj = json.dumps(h, separators=(',', ':')).encode()
hjp = hj + b'\0' * ((4 - len(hj) % 4) % 4)
inner = struct.pack('<II', len(hjp) + 4, len(hj)) + hjp
os.chmod(path, 0o644)
open(path, 'wb').write(struct.pack('<II', 4, len(inner)) + inner + body)
print('patched obsidian.asar')
