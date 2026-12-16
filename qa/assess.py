#!/usr/bin/env python3
"""Produce compact QA summary; hard failures block release, aesthetics need review."""
import csv, json, math, sys
from pathlib import Path

root = Path(sys.argv[1])
failures = []
warnings = []
summary = {"hard_failures": failures, "warnings": warnings}
try:
    report = json.loads((root / "report.json").read_text(encoding="utf-8-sig"))
    summary["version"] = report.get("version")
    summary["model_loaded"] = report.get("imported_glb")
    summary["motion_source"] = report.get("motion_source")
    summary["flex_vertex_counts"] = report.get("flex_vertex_counts")
    summary["captured_frames"] = report.get("captured_frames")
    if not report.get("completed"): failures.append("QA did not complete")
    if not report.get("imported_glb"): failures.append("Character GLB missing; fallback model not valid for approval")
    if report.get("motion_banks") != 0: failures.append("Unexpected external animation bank")
    if len(report.get("cases", [])) != 12: failures.append("Expected all 12 cases")
    frames = list((root / "frames").glob("*/*.png"))
    sheets = list((root / "sheets").glob("*.png"))
    if len(frames) != report.get("captured_frames") or len(sheets) != 48:
        failures.append("Capture count incomplete")
    summary["png_frames"] = len(frames)
    summary["contact_sheets"] = len(sheets)
    cases = []
    for c in report.get("cases", []):
        n = c.get("edge_samples", 0)
        wrong = c.get("edge_wrong_frames", 0)
        cases.append({"name": c["name"], "max_joint_deg_s": c.get("max_joint_deg_s"),
                      "max_grip_gap": c.get("max_grip_gap"), "edge_wrong_frames": wrong,
                      "edge_samples": n, "edge_wrong_fraction": wrong/n if n else None,
                      "clearance_warning_frames": c.get("clearance_warning_frames"),
                      "backends": c.get("backends"), "clips": c.get("clips")})
        if any(k != "akane_authored" for k in c.get("backends", {})):
            failures.append(c["name"] + ": unexpected fallback backend")
        if n and wrong/n > .25:
            warnings.append(c["name"] + ": edge misalignment exceeds 25% (visual review needed)")
        if c.get("max_joint_deg_s",0) > 1800:
            warnings.append(c["name"] + ": abrupt joint rotation")
        if c.get("max_grip_gap",-1) > .04:
            warnings.append(c["name"] + ": grip gap exceeds 0.04 world units")
    summary["cases"] = cases
    for name in ["metrics.csv", "bones.csv"]:
        with (root / name).open(encoding="utf-8-sig", newline="") as f:
            rows = sum(1 for _ in csv.DictReader(f))
        summary[name + "_rows"] = rows
        if not rows: failures.append(name + ": empty")
except Exception as e:
    failures.append(str(e))
for name in ["godot.log","import.log"]:
    p = root / name
    if p.exists():
        errors = [l for l in p.read_text(encoding="utf-8", errors="replace").splitlines()
                  if "SCRIPT ERROR:" in l or "Parse Error:" in l]
        if errors:
            failures.append(f"{name}: {len(errors)} script errors")
            summary[name+"_sample"] = errors[:12]
summary["status"] = "failed" if failures else ("review_required" if warnings else "technical_pass_visual_review_required")
(root / "qa_summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
print(json.dumps(summary, indent=2))
sys.exit(1 if failures else 0)
