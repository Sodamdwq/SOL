"""Bundle CC0 audio from original artist download links; publish only after validation."""
# The workflow installs FFmpeg/ffprobe before running this script.
from pathlib import Path
import hashlib
import io
import json
import subprocess
import urllib.request
import zipfile

ROOT = Path("updates")
M = ROOT / "manifest.json"
BASE = "https://opengameart.org/sites/default/files/"
FILES = {
    "menu.mp3": "FantasyOrchestralTheme_1.mp3",
    "battle.ogg": "heartfelt-battle_loop.ogg",
    "swing.zip": "sword_-_starninjas_1.zip",
    "clash.zip": "sword_clash_-_starninjas_0.zip",
    "rpg.zip": "rpg_sound_pack.zip",
}
def fetch(name):
    req = urllib.request.Request(BASE + name, headers={"User-Agent": "SOL-game-assets/1.0"})
    with urllib.request.urlopen(req, timeout=75) as response:
        data = response.read(19_000_001)
    if not 1000 < len(data) <= 19_000_000:
        raise ValueError("Invalid download size: " + name)
    return data
def trim_zip(data, name):
    out = io.BytesIO()
    with zipfile.ZipFile(io.BytesIO(data)) as source, zipfile.ZipFile(out, "w", compression=zipfile.ZIP_DEFLATED) as target:
        count = 0
        for item in sorted(source.infolist(), key=lambda x: x.filename):
            base = Path(item.filename).name.lower()
            if not base.endswith((".wav", ".ogg")) or item.file_size > 4_000_000:
                continue
            if name == "rpg.zip" and not base.startswith(("spell", "magic", "swing", "metal-small", "wood-small")):
                continue
            blob = source.read(item)
            if not (blob.startswith(b"OggS") or blob.startswith(b"RIFF")):
                continue
            target.writestr(f"{count:02d}/{base}", blob)
            count += 1
        if count < 2:
            raise ValueError("No usable recordings: " + name)
    return out.getvalue()
def main():
    m = json.loads(M.read_text(encoding="utf-8"))
    if m["version"] != "0.8.1":
        print("No action: manifest is", m["version"])
        return
    target = ROOT / "files/0.8.2"
    prepared = {}
    for name, source in FILES.items():
        data = fetch(source)
        if name.endswith(".zip"):
            data = trim_zip(data, name)
        elif name.endswith(".ogg") and not data.startswith(b"OggS"):
            raise ValueError("Invalid OGG")
        elif name.endswith(".mp3") and not (data.startswith(b"ID3") or data[0] == 0xff):
            raise ValueError("Invalid MP3")
        prepared["assets/audio81/" + name] = data
    for p in ("project.godot", "scripts/season.gd", "scripts/client_ui.gd"):
        prepared[p] = (ROOT / "files/0.8.1" / p).read_text(encoding="utf-8").replace("0.8.1", "0.8.2").encode("utf-8")
    ops = []
    for name, data in prepared.items():
        dest = target / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)
        if name.endswith((".ogg", ".mp3")):
            subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", str(dest)], check=True)
        ops.append({"path": name, "operation": "download", "source": dest.as_posix(), "sha256": hashlib.sha256(data).hexdigest()})
    m["version"] = "0.8.2"
    m["updates"].append({"from": "0.8.1", "to": "0.8.2", "files": ops})
    M.write_text(json.dumps(m, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
if __name__ == "__main__":
    main()
