# SolidWorks setup for this repository

The goal is simple: every teammate opens the same assembly and sees the same
geometry, with no "missing component" prompts and no version surprises.

## 1. Version alignment

Everyone must use **SolidWorks Student Edition 2026**. A file saved by a
newer service pack can refuse to open on an older one, and Student Edition
files are flagged as educational. Mixing a commercial seat into the team is
possible to read files, but expect watermark and licensing differences.

Check your version: *Help > About SOLIDWORKS*.

## 2. First-run options

Set these once per machine. They are stored in your user profile, not in the
repository.

### Units and templates

*Tools > Options > System Options > Default Templates* → point the part,
assembly and drawing templates at the team templates once
[`templates/`](../templates/) is populated.

*Tools > Options > Document Properties > Units* → **MMGS** (millimeter, gram,
second) for every document. Mixed units are the most common cause of a part
that looks right and is 25.4× too big.

### External references

*Tools > Options > System Options > External References*:

- Enable **Load referenced documents** so the assembly loads its parts.
- Leave **Open referenced documents with read-only access** **off** for
  normal work; turn it on when you only need to inspect someone else's
  assembly.
- Keep **Search paths** empty unless the team agrees on a shared folder. This
  repository relies on relative paths, not on machine-specific search paths.

### Backup and auto-recover

*Tools > Options > System Options > Backup/Recover*:

- Auto-recover every **10 minutes**.
- Keep **2** backup copies.
- Know where the folder is; it is outside the repository and is not a
  substitute for a commit.

### Performance

For assemblies above a few hundred components:

- *Tools > Options > System Options > Performance* → enable **Use Large
  Design Review** and consider **SpeedPak** for purchased subassemblies.
- *Tools > Options > System Options > Assemblies* → **Large assembly mode**
  threshold around 500 components.

## 3. Working with the repository

### Where to save

Save every native file in [`cad/`](../cad/). If a new part belongs to a
subsystem, create the subsystem folder with *Pack and Go*, not by dragging
files in Explorer. The assembly's stored relative path is what matters.

### Opening an assembly after a pull

1. `git pull` first.
2. Open the `.SLDASM` from `cad/`, not from a recent-files shortcut that
   points at an old folder.
3. If SolidWorks asks to rebuild or find a reference, cancel and check
   `git lfs ls-files`. A file that is 130 bytes is a pointer, not a model.
4. Use *File > Find References* if a path is wrong; save the parent after
   repointing.

### Saving

- **Ctrl+S** saves the active document only. An assembly with changed
  children needs each child saved.
- *File > Save As* with **references** creates copies; plain *Save As*
  renames the current file and can orphan parents.
- After a big change, run *Tools > Evaluate > Check* on the assembly before
  committing.

### Exporting for review

GitHub cannot preview `.SLDPRT`. For a PR, export a lightweight visual:

- **STEP**: *File > Save As* → `STEP AP242` → units **mm** → save into
  `exports/` with a descriptive name.
- **STL/3MF**: only for 3D printing checks; keep the resolution moderate.
- **PNG/PDF**: screenshot the isometric view or export the drawing as PDF.

Attach the file to the PR or commit it under `exports/`. A reviewer should
not need SolidWorks to understand the intent.

## 4. Assemblies and mates

- Fully define the first component (three mates to the origin) before adding
  the rest.
- Mate to planes/axes/points that belong to the part, not to transient
  faces, when the interface matters.
- Name mates meaningfully (`M_ARM_PIVOT`, `M_SERVO_MOUNT`), not `Mate17`.
- Avoid chains of 20 mates; use a subassembly with a clear interface.
- When a mate flips, fix the geometry or the reference, not the suppression
  state.

## 5. Student Edition specifics

- Files created in Student Edition are marked as educational and may carry a
  watermark in drawings/renders. Do not use them for commercial work.
- A commercial license can generally open them for review, but the
  educational flag stays with the file. Check before sending anything to a
  sponsor or manufacturer.
- The 3DEXPERIENCE add-in requires a platform role. The Student license does
  not include one, so the add-in will not authenticate even if it is
  installed. See [`COLLABORATION_OPTIONS.md`](COLLABORATION_OPTIONS.md).
- Student licenses are per student and non-transferable. Do not share your
  login with a teammate; each designer needs their own seat.

## 6. Pre-commit checklist

- [ ] Units are MMGS.
- [ ] The assembly opens from `cad/` with no missing references.
- [ ] No `~$` lock file or `.bak` is staged.
- [ ] New files are inside `cad/` (or `templates/`, `exports/` as appropriate).
- [ ] New binary extensions are covered by `.gitattributes`.
- [ ] SolidWorks is closed.
- [ ] `scripts/Test-Repo.ps1` passes.
