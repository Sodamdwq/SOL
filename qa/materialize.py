#!/usr/bin/env python3
"""Materialize SOL from verified latest full-file updates, optionally a candidate."""
import argparse, hashlib, json, shutil
from pathlib import Path, PurePosixPath

def checked(root, name):
    p = PurePosixPath(name)
    if p.is_absolute() or ".." in p.parts or not p.parts or "\\" in name:
        raise ValueError(f"Unsafe path: {name}")
    return root.joinpath(*p.parts)

def copy_verified(repo, dest, f):
    if f["operation"] != "download":
        raise ValueError(f"Expected full-file update: {f['path']}")
    src = checked(repo, f["source"])
    data = src.read_bytes()
    actual = hashlib.sha256(data).hexdigest()
    if actual != f["sha256"].lower():
        raise ValueError(f"Hash mismatch: {f['source']}: {actual}")
    target = checked(dest, f["path"])
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repo", type=Path, default=Path.cwd())
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args()
    repo, dest = args.repo.resolve(), args.out.resolve()
    manifest = json.loads((repo / "updates/manifest.json").read_text(encoding="utf-8-sig"))
    latest = {}
    # The 0.6.1 full snapshot has alternate incoming edges from 0.5.0
    # and 0.6.0. Traverse backward from the target to its full snapshot,
    # accepting only complete identical alternate snapshots.
    updates = manifest["updates"]
    version = manifest["version"]
    chain = []
    seen = set()
    while version not in seen:
        seen.add(version)
        choices = [u for u in updates if u["to"] == version]
        if not choices:
            break
        if len(choices) > 1 and any(u["files"] != choices[0]["files"] for u in choices[1:]):
            raise ValueError(f"Ambiguous update path to {version}")
        u = choices[0]
        chain.append(u)
        version = u["from"]
    last = manifest["version"]
    for update in reversed(chain):
        for f in update["files"]:
            latest[f["path"]] = f
    if last != manifest["version"]:
        raise ValueError("Manifest version does not match final update")
    candidate = repo / "qa/candidate.json"
    version = last
    if candidate.exists():
        c = json.loads(candidate.read_text(encoding="utf-8-sig"))
        if c.get("enabled", False):
            if c["from"] != last:
                raise ValueError("Candidate base version does not match release")
            version = c["to"]
            for f in c["files"]:
                latest[f["path"]] = f
    if dest.exists():
        raise ValueError(f"Output must be a new directory: {dest}")
    dest.mkdir(parents=True)
    for f in latest.values():
        copy_verified(repo, dest, f)
    config = (dest / "project.godot").read_text(encoding="utf-8-sig")
    if f'config/version="{version}"' not in config:
        raise ValueError("Project version differs from selected manifest")
    print(f"Verified {len(latest)} files for SOL {version}")
    (dest / ".qa_version").write_text(version, encoding="utf-8")

if __name__ == "__main__":
    main()
