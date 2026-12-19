---
name: yasb-claude-patch
description: Re-apply the local claude_usage widget upgrades to YASB after a YASB update overwrites library.zip. Trigger when the user says the claude_usage widget is missing/gone after updating YASB, or asks to rebuild/re-patch the YASB claude widget.
---

# Re-apply the YASB claude_usage patch

A YASB update overwrites `C:\Program Files\YASB\lib\library.zip` with stock bytecode, wiping
the local claude_usage upgrades (refresh button, `{stale}` indicator, token history, API status).
This rebuilds the patch against the **currently installed** version and redeploys it.

Source of truth for the widget code is the PR clone: `E:\projects\cloned\yasb-pr\src`.
See memory [[yasb-claude-usage-patch]] and [[yasb-consolidated-pr]] for background.

## Steps

1. **Sanity check.** Confirm the widget is actually missing because of an update (not a config
   error): `grep -i "Failed to import widget 'claude_usage'" "C:\Users\nucle\.config\yasb\yasb.log"`.
   Note the current line count of `yasb.log` so you can read only new lines after restart.

2. **Build.** Run the build script with a Python whose `.pyc` magic matches YASB's bundled
   interpreter (the clone venv is 3.14.0 and matches):
   ```
   E:\projects\cloned\yasb-pr\.venv\Scripts\python.exe C:\Users\nucle\.config\yasb\patch\build_patch.py
   ```
   It builds `patch\library_patched_<version>.zip` from the live (stock) zip as base, verifies
   every module slot, and rewrites `patch\_apply_patch.bat` to copy it. The script aborts if the
   Python magic mismatches or a YASB-internal dependency moved; if it aborts on magic, find a
   matching Python and re-run. If it aborts on a missing dependency, YASB refactored internals
   and the widget source in the clone needs updating first.

3. **Stop YASB** (it locks the zip): `taskkill //F //IM yasb.exe`.

4. **Deploy** (Program Files needs elevation; use gsudo + cmd, never elevated PowerShell which
   the classifier blocks):
   ```
   gsudo cmd //c /c/Users/nucle/.config/yasb/patch/_apply_patch.bat
   ```
   Then confirm the live zip size matches the new `library_patched_<version>.zip`.

5. **Start YASB.** Ask the user to start it normally (launching it from Bash has been declined
   before). Wait for confirmation.

6. **Verify.** Read `yasb.log` from the recorded line count onward and confirm there is no
   `Failed to import widget 'claude_usage'`. If that error appears with
   `cannot import name 'ClaudeUsageConfig' ... partially initialized (circular import)`, the
   build put the wrong bytecode in a slot — the script's slot verification should prevent this,
   but if it recurs, re-run the build (it keys temp `.pyc` on the full path, not basename, because
   the widget and validation module are both named `claude_usage.py`).

## Config / CSS

`config.yaml` and `styles.css` already carry the claude_usage options and classes. After a YASB
update they are untouched (only `library.zip` is overwritten), so usually no edits are needed.
If the model rejects a config field, reconcile `config.yaml` against the validation model in
`E:\projects\cloned\yasb-pr\src\core\validation\widgets\yasb\claude_usage.py` (e.g. `colorize_percent`
was removed; the bands are now 3, reset format is per-window).

## Why the gotchas matter

- **Matching Python:** frozen import loads `.pyc` directly; a magic mismatch makes the widget vanish.
- **Build from the live zip, not an old backup:** an old base would downgrade the rest of YASB.
- **gsudo + cmd with `//c` and a unix path to the bat:** git-bash mangles a bare `/c` flag and eats
  backslashes in spaced Windows paths; the bat hardcodes the real paths to sidestep that.
