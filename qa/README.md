# SOL animation QA (candidate-first)
 
The official release stays in updates/manifest.json. Do not change that manifest
until a candidate has been checked. The automated workflow runs on an Ubuntu
standard hosted runner with Godot 4.4.1, Xvfb and Mesa software OpenGL.

1. Stage the proposed version's complete changed files in updates/files/<version>/.
2. Create or replace qa/candidate.json as:
   {"enabled":true,"from":"0.8.47","to":"0.8.48","files":[{"path":"project.godot","operation":"download","source":"updates/files/0.8.48/project.godot","sha256":"<actual SHA-256>"}]}
   Include all changed files, including version scripts. The example is illustrative.
3. A push changing qa/candidate.json starts Animation QA. Each run reconstructs
   the latest complete project from the manifest, overlays the candidate, and
   checks all file hashes. Existing users are unaffected.
4. Inspect qa_summary.json, godot.log, report.json, contact sheets and metrics
   in the sol-animation-qa artifact. Technical failure blocks promotion.
   Warnings and visual quality always need a separate review.
5. If approved, promote the exact tested files into updates/manifest.json
   and disable the candidate (enabled:false). Do not auto-release on a green
   check alone. A new candidate push supersedes an older QA run.

No secrets, new paid services, or Windows PC access are needed. The workflow
does not upload the character GLB itself. The repository is public; render
artifacts are associated with the public Actions run and expire after 3 days.
Do not put private material in QA captures.

A manually triggered run with no enabled candidate tests the published release.
The baseline run is for diagnostics only; it does not publish an update.
