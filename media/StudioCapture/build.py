"""Generate a Studio-only camera copy from the immutable, full TEST 12 release.

Run from repository root with PYTHONPATH=. .venv/bin/python media/StudioCapture/build.py
"""
from hashlib import sha256
from pathlib import Path
import struct
import zstandard
from scripts.parse_rbxl import Reader,iter_chunks

HERE = Path(__file__).resolve().parent
BASE = Path('releases/TEST-12/Spear-an-Egg-Stilledev-TEST-12.rbxl')
DEST = HERE/'Spear-an-Egg-FILM-02.rbxl'
original = BASE.read_bytes()
assert sha256(original).hexdigest() == 'd4818e762f7c665cbddee0324bfbbf4cb8af9b47998a0cc4a50c57d99b33df8e'
badge = Path('src/client/DevBuildBadge.client.luau').read_bytes()
director = (HERE/'director.client.luau').read_bytes()
server = Path('src/server/ServerMain.server.luau').read_bytes()
hook = b'\tAdminService.OnLoaded(player)'
assert server.count(hook) == 1
demo = server.replace(hook,hook+b'''
    -- Private Studio session only. DataService never persists this temporary profile.
    if RunService:IsStudio() and DataService.IsStudio and not DataService.Store then
        data.TutorialStep = 0
        data.UpdateLogSeen = require(Shared.UpdateLogConfig).Version
        DataService.SyncAttributes(player)
        player:SetAttribute("FilmSession", true)
    end''')
assert director.startswith(b'if not game:GetService("RunService"):IsStudio() then')
changes = {'LocalScript': (badge,director), 'Script': (server,demo)}

def u32(v):
    return struct.pack('<I',v)

def edit(data, write):
    offset = 32
    result = bytearray(data[:offset])
    classes, changed = {}, set()
    scripts = 0
    for kind, buffer in iter_chunks(data):
        zsize, size, reserved = struct.unpack_from('<III',data,offset+4)
        end = offset+16+(zsize or size)
        assert len(buffer)==size
        r = Reader(buffer)
        new = buffer
        if kind == 'INST':
            idx, cls = r.u32le(), r.string()
            r.u8()
            classes[idx] = (cls,r.u32le())
        elif kind == 'PROP':
            cls,n = classes[r.u32le()]
            prop = r.string()
            if prop == 'Source' and cls in ('Script','LocalScript','ModuleScript'):
                scripts += n
                assert r.u8()==1
                header = buffer[:r.pos]
                values = [r.binstr() for _ in range(n)]
                assert r.remaining()==0
                if cls in changes:
                    old, target = changes[cls]
                    assert values.count(old if write else target)==1 and cls not in changed
                    changed.add(cls)
                    if write:
                        values[values.index(old)] = target
                        new = header + b''.join(u32(len(s))+s for s in values)
        if new == buffer:
            result.extend(data[offset:end])
        else:
            packed = zstandard.ZstdCompressor(level=7).compress(new)
            result.extend(b'PROP'+u32(len(packed))+u32(len(new))+u32(reserved)+packed)
        offset=end
    result.extend(data[offset:])
    assert changed==set(changes) and scripts==494
    return bytes(result)

data=edit(original,True)
assert edit(data,False)==data
DEST.write_bytes(data)
print(sha256(data).hexdigest(), DEST.name)
