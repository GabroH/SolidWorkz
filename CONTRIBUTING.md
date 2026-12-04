# Contributing to SolidWorkz

This project is mostly **binary CAD**, so the rules are a little different
from a software repository. Read this once; it saves a lot of broken
assemblies later.

## Before your first commit

```powershell
git config --global user.name "Your Real Name"
git config --global user.email "you@example.com"
git lfs install
```

Use the same name and email on every machine. A commit that says
`Gabro` on one laptop and `gabriel.bantis` on another makes the history
harder to follow, especially when we need to find who changed a part.

## Branches

| Prefix | Use it for | Example |
| --- | --- | --- |
| `design/` | New or changed geometry | `design/gabro-arm-mount-v2` |
| `fix/` | Repairing a broken model or reference | `fix/mg996r-mate-offset` |
| `docs/` | README, drawings, BOM, process | `docs/bom-servo-columns` |
| `chore/` | Tooling, scripts, CI | `chore/lfs-check-action` |

Branch from the latest `main`:

```powershell
git switch main
git pull
git switch -c design/gabro-arm-mount-v2
```

Keep one branch to one topic. A branch that changes a mount **and** rewrites
the BOM is hard to review and harder to revert.

## Commits

Use a short imperative title and a body that explains *why*. The type prefix
is informative, not bureaucracy:

```text
feat(cad): add MG996R servo mount to arm assembly

The original bracket flexed under load in the first print. This version
adds two ribs and moves the mounting holes 3 mm outboard so the horn
clears the frame.
```

Useful types: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`.
Scope is usually `cad`, `bom`, `docs`, `scripts` or `ci`.

Commit **after closing SolidWorks**. If a commit contains `~$Asamblare.SLDASM`
or a `.bak` file, the `.gitignore` is not doing its job — stop and check.

## Pull requests

Every change reaches `main` through a pull request, including a one-line BOM
fix. The PR template asks for:

- what changed and which files;
- a screenshot or an exported STEP for anything visual;
- confirmation that the assembly opens without missing references;
- the LFS check result.

A good PR is small enough to review in ten minutes. If it is not, split it.

### Reviewing CAD

You cannot review a `.SLDPRT` diff. Review the **effect** instead:

1. Pull the branch locally and open the main assembly.
2. Check for missing components, broken mates and obviously wrong geometry.
3. Compare against the screenshot/STEP in the PR description.
4. Check the BOM and drawing callouts if the change affects a purchased part.

One approval is enough while the team is small. The CAD lead (currently
`@GabroH`) is the default reviewer.

## Merging

Use **Squash and merge** and delete the branch. A squashed commit keeps
`main` linear and means the LFS history does not accumulate intermediate
versions that nobody needs. Never force-push `main`.

## When two people changed the same file

Git will show a conflict on a binary file, and there is no useful automatic
merge. Do not try to resolve it by hand. Pick the version that should survive:

```powershell
git switch main
git pull
git switch -c fix/keep-gabro-arm
git checkout --theirs -- "cad/Asamblare.SLDASM"
git add "cad/Asamblare.SLDASM"
git commit -m "fix(cad): keep reviewed arm assembly after conflict"
```

Then re-apply the other person's intended change **in SolidWorks** and open
a new PR. Record what was lost in the PR description so it does not happen
again. This is exactly why the lock issue exists.

## Releases

Tag only baselines that are safe to build from:

```powershell
git switch main
git pull
git tag -a v0.2.0 -m "Arm v2 baseline: reviewed, printable, BOM updated"
git push origin v0.2.0
```

Before tagging:

1. The main assembly opens with no missing references on a clean clone.
2. `scripts/Test-Repo.ps1` passes.
3. `exports/` contains a STEP of the assembly and a PDF of the drawing.
4. The BOM matches the CAD.

Create the GitHub Release from the tag and attach the exported STEP/PDF.
Reviewers and the build team can then download one file instead of cloning
LFS history.

## Do not commit

- `~$*` SolidWorks lock files, `.bak` backups, `*.dwl` / `*.dwl2`.
- eDrawings copies (`*.edrw`, `*.eprt`, `*.easm`).
- A `.SLDPRT` renamed in Explorer without fixing references.
- Personal notes, API keys, or a local `.env`.
- A 300 MB simulation result "just in case". Export the conclusion instead.

If you already committed something that should have been LFS, tell the CAD
lead **before** pushing. Rewriting history after other people pulled is much
more expensive than fixing it early.
