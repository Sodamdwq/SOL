SOL Animation QA / 0.8.48

Choose the Animation QA button in the SOL main menu, or run Start_SOL_QA.bat
in the updated project directory, beside project.godot.
Keep the capture window open and do not minimize it. The launcher uses the
same Godot 4.4.1 runtime as SOL and automatically downloads it if necessary.

A timestamped SOL_Animation_QA_*.zip is written to the game's Animation_QA folder.
Upload that ZIP to ChatGPT to review the rendered motion and telemetry.
Nothing is automatically sent outside your PC.

Inside the archive:
- report.json: model/animation bank status, actual clip names, flex vertex counts, per-case summaries
- frames/: synchronized four-view images, 15 fps (front/side/rear/game)
- sheets/: eight sampled frames per camera per scenario, arranged left to right
- metrics.csv: 60 Hz grip gap, cutting-edge alignment, tip speed, approximate
  blade/body clearance, ankle motion, saya mouth/tip in body space and maximum
  bone angular speed, toe height and toe horizontal velocity. Missing grip/foot/speed values use -1; unavailable edge
  alignment uses -2.
- bones.csv: every rendered skeleton bone, world position, local quaternion,
  angular speed, sampled at 60 Hz
- godot.log: runtime logs, including download/retarget failures
- launcher_error.txt: present only on launcher failure

The scene tests idle, running/stop, basic attacks, accelerated combo,
Q and reverse Q, W, E/recast, R/awakening, attack-to-movement and death.
It uses production character/animation functions, with scripted visual inputs;
it does not simulate combat hit detection, online networking or skill VFX.
The clearance estimate uses bone-based capsules, not exact mesh collision.
External motion banks are removed. If the character GLB fails to load, the fallback is recorded.
The capture does not modify normal gameplay or settings.
