"""Publish an existing SOL update ZIP using the launcher's schema 1."""
import hashlib
import json
import pathlib
import re
import zipfile

ROOT = pathlib.Path(".")
MANIFEST = ROOT / "updates/manifest.json"
VERSION_RE = re.compile(r"\d{1,5}\.\d{1,5}\.\d{1,5}")
PATH_RE = re.compile(r"[A-Za-z0-9_./-]+")
def version(v):
    if not VERSION_RE.fullmatch(v):
        raise ValueError("Invalid version: " + v)
    return tuple(map(int,v.split(".")))
def sha(data):
    return hashlib.sha256(data).hexdigest()
def safe_path(p):
    return bool(PATH_RE.fullmatch(p)) and all(x not in ("", ".", "..") for x in p.split("/"))
def main():
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if manifest["schema"] != 1:
        raise ValueError("Unsupported launcher schema")
    packages = {}
    for p in list(ROOT.glob("SOL_v*_Update.zip")) + list((ROOT/"packages").glob("SOL_v*_Update.zip")):
        match = re.fullmatch(r"SOL_v(\d+\.\d+\.\d+)_Update\.zip", p.name)
        if match:
            v = match.group(1)
            if v in packages:
                raise ValueError("Duplicate package for " + v)
            packages[v] = p
    if not packages:
        print("No SOL update package found")
        return
    target = max(packages, key=version)
    current = manifest["version"]
    if version(target) <= version(current):
        print("Already published:", current)
        return
    with zipfile.ZipFile(packages[target]) as z:
        if len(z.namelist()) != len(set(z.namelist())):
            raise ValueError("Duplicate ZIP entries")
        prefix = "game/" + target + "/"
        declared = json.loads(z.read("SOL_" + target + "_files.json").decode("utf-8-sig"))
        actual = {n[len(prefix):] for n in z.namelist() if n.startswith(prefix) and not n.endswith("/")}
        if actual != set(declared):
            raise ValueError("ZIP files do not match package manifest")
        required = {"project.godot","Main.tscn","scripts/main.gd","SOL_Windows.ps1"}
        if not required <= actual:
            raise ValueError("Missing required game files")
        files = {}
        for path, expected in declared.items():
            if not safe_path(path):
                raise ValueError("Unsafe path: " + path)
            data = z.read(prefix + path)
            if sha(data) != expected.lower():
                raise ValueError("Checksum mismatch: " + path)
            files[path] = data
    if not re.search(r'^config/version="'+re.escape(target)+r'"\s*$', files["project.godot"].decode("utf-8-sig"), re.M):
        raise ValueError("Project version does not match ZIP")
    existing_from = {u["from"] for u in manifest["updates"]}
    # Support users who installed 0.6.0 or 0.6.1 manually before auto-publishing.
    sources = {current, "0.6.0", "0.6.1"} | set(packages)
    sources = sorted((s for s in sources if version(s)<version(target) and s not in existing_from), key=version)
    if current not in sources:
        raise ValueError("Existing update graph is inconsistent")
    operations = []
    for path, data in sorted(files.items()):
        source = "updates/files/" + target + "/" + path
        dest = ROOT/source
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)
        operations.append({"path":path,"operation":"download","source":source,"sha256":sha(data)})
    for source_version in sources:
        manifest["updates"].append({"from":source_version,"to":target,"files":operations})
    manifest["version"] = target
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
    print("Prepared", target, "from", sources, "with", len(operations), "verified files")

if __name__ == "__main__":
    main()
