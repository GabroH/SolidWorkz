# Team workflow

This is the long version of the daily loop in the README. It is written for
SolidWorks Student Edition 2026 on Windows, with Git for Windows and Git LFS.

## 1. One-time setup

Install:

1. [Git for Windows](https://git-scm.com/download/win) — includes Git LFS.
2. [GitHub Desktop](https://desktop.github.com/) if you prefer a GUI; it
   understands LFS and is friendlier than the command line for reviewing
   changed files.
3. SolidWorks Student Edition 2026 (same major version as the rest of the
   team).

Clone and verify:

```powershell
git clone https://github.com/GabroH/SolidWorkz.git
cd SolidWorkz
git lfs install
git lfs pull
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Setup-Repo.ps1
```

`Setup-Repo.ps1` checks Git, Git LFS, the `.gitattributes` coverage and the
downloaded CAD content, then prints the next step. If it reports a file that
is not in LFS, stop and ask the CAD lead before committing anything.

Set your identity once:

```powershell
git config --global user.name "Your Real Name"
git config --global user.email "you@example.com"
```

## 2. Who owns what

Every CAD file has exactly one owner at a time. Ownership is not a permanent
assignment; it is a claim for the duration of one change.

Use the **File lock request** issue form (label `lock`) and put the exact
paths in the title:

```text
[LOCK] cad/Asamblare.SLDASM + cad/Componenta 1.SLDPRT — arm mount, 2 days
```

Rules:

- Claim **before** you open the file, not after you save it.
- Claim the whole dependency chain if you are changing a part that an
  assembly references: part + assembly + drawing.
- Close the lock issue when the PR is merged (or when you abandon the work).
- If someone else holds the lock, do not edit that file. Work on a different
  part, or ask them to finish first.

This is a human protocol, not a server lock. GitHub's LFS server does not
implement `git lfs lock`, so `git lfs lock` will fail — the issue is the lock.

## 3. The daily loop

### Step 1 — start clean

```powershell
git switch main
git pull
git status
```

`git status` must show a clean tree (or only files you understand). If a CAD
file appears modified but you did not touch it, do not commit it; ask for
help.

### Step 2 — branch

```powershell
git switch -c design/gabro-arm-mount-v2
```

Use the naming convention in [`CONTRIBUTING.md`](../CONTRIBUTING.md).

### Step 3 — edit in SolidWorks

Open the assembly, make the change, save, and **close SolidWorks** before
touching Git. SolidWorks keeps lock files and file handles while open, and a
commit taken mid-save can capture a half-written file.

If you create a new part from within the assembly, save it inside `cad/` so
the relative reference stays simple.

### Step 4 — inspect before staging

```powershell
git status
git diff --stat
```

Check that only the files you intended are listed. `exports/` and `cad/`
should show the CAD files; no `~$` files, no `.bak`.

### Step 5 — commit

```powershell
git add cad/Asamblare.SLDASM cad/Componenta\ 1.SLDPRT
git commit -m "feat(cad): widen arm mount for MG996R horn clearance"
```

`git add .` is allowed only when `git status` is already clean and you have
read every path it would stage.

### Step 6 — push and open the PR

```powershell
git push -u origin design/gabro-arm-mount-v2
```

Open the link GitHub prints, fill in the PR template, attach a screenshot or
STEP export, and request a review. The CI check **CAD files are in Git LFS**
must pass.

### Step 7 — after merge

```powershell
git switch main
git pull
git branch -d design/gabro-arm-mount-v2
```

Close the `[LOCK]` issue. Start the next change from the new `main`.

## 4. Assembly rules

An assembly is a contract between parts. Treat it like one:

- **Change one level at a time.** If a subassembly moves, update its parent in
  a separate commit from the geometry change. A reviewer can then tell which
  diff broke the mate.
- **Mate to reference geometry, not to faces that will move.** This reduces
  the chance that an unrelated part change flips an assembly.
- **Use `Pack and Go` when you need a variant.** It copies the assembly and
  every referenced file with corrected relative paths. Do not duplicate an
  assembly with Ctrl+C / Ctrl+V in Explorer.
- **Keep vendor parts as imported STEP + a saved native part.** The STEP is
  the traceable source; the `.SLDPRT` is what the assembly uses.
- **Do not suppress a component to "fix" a missing reference.** It hides the
  problem from the next person. Fix the path.

## 5. Renaming and moving files

SolidWorks stores the path to every referenced document. Renaming or moving
one file in Explorer breaks every parent that points at it.

Safe options, in order of preference:

1. **Don't rename.** Add a revision suffix in the part number or drawing
   instead.
2. **`File > Pack and Go`** to a new folder, then commit the new folder. Old
   references stay valid; the new set has its own paths.
3. **`File > Find References`** (or `References` in the assembly tree) to
   repoint documents after a move, then save every parent.

If you must rename a file that is already committed, do it in one commit that
includes every parent, and say so in the PR title: `refactor(cad): rename
Componenta 1 to arm-bracket (references updated)`.

## 6. Adding a new file type

If the team starts using a format that is not in `.gitattributes` (for
example `*.sldsim` or a new export), add the pattern **before** the first
commit:

```text
*.sldsim  filter=lfs diff=lfs merge=lfs -text
```

Then check:

```powershell
git check-attr filter -- path/to/file.sldsim
git lfs ls-files
```

A file committed before the pattern existed stays in normal Git history even
after you add the pattern. Fixing that requires a history rewrite
(`git lfs migrate import`), which everyone must coordinate on. Ask first.

## 7. Releases and build baselines

Tag a release when the design is reviewed and buildable:

```powershell
git tag -a v0.2.0 -m "Arm v2 baseline"
git push origin v0.2.0
```

Before tagging, export a STEP of the top assembly and a PDF of the main
drawing into `exports/v0.2.0/` and commit them. The build team can download
the release assets without installing Git LFS.

Naming: `vMAJOR.MINOR.PATCH`.

- `MAJOR` — geometry incompatible with the previous build (mounts moved).
- `MINOR` — new features, compatible interfaces.
- `PATCH` — fixes that do not change interfaces.

## 8. Working offline

Git is distributed, so you can commit locally on the bus. You cannot push
until you are online. Before you leave Wi-Fi:

```powershell
git fetch --all
git status
```

When you reconnect, `git pull --rebase` before opening SolidWorks. A long
offline branch is the most likely source of a binary conflict; keep offline
work to one small change.

## 9. Definition of done

A CAD change is done when:

- [ ] the file lock is claimed and released;
- [ ] the assembly opens with no missing references on a clean clone;
- [ ] the change is committed on a branch and pushed;
- [ ] the PR has a screenshot or STEP and a short explanation;
- [ ] the LFS check passes;
- [ ] one reviewer approved it;
- [ ] the BOM/drawing is updated if the change affects a purchased part;
- [ ] the branch is merged and deleted.

If any box is unticked, it is not done — it is a future broken build.
