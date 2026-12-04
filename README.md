# SolidWorkz

**One place for our robot CAD, documentation, BOM and decisions — versioned with Git and stored with Git LFS.**

[![CAD checks](https://github.com/GabroH/SolidWorkz/actions/workflows/lfs-check.yml/badge.svg)](https://github.com/GabroH/SolidWorkz/actions/workflows/lfs-check.yml)
[![Git LFS](https://img.shields.io/badge/CAD-Git%20LFS-blue)](.gitattributes)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

## Why this repository exists

We design the robot in **SolidWorks Student Edition 2026**. The 3DEXPERIENCE
collaboration add-in is not part of that license, so we use a workflow that
does not need it: every file is versioned in Git, the big CAD binaries are
stored in Git LFS, and changes reach `main` through reviewed pull requests.

This is not a replacement for a PDM vault. SolidWorks files are binary and
Git cannot merge them. The workflow below is built around that one fact:
**one person owns a file at a time, and the owner is visible before anyone
opens it.**

If you are deciding whether this is the right tool for the team, read
[`docs/COLLABORATION_OPTIONS.md`](docs/COLLABORATION_OPTIONS.md).

## Repository map

| Path | What lives there | Storage |
| --- | --- | --- |
| [`cad/`](cad/) | Native `.SLDPRT` / `.SLDASM` / `.SLDDRW` plus vendor STEP files | Git LFS |
| [`bom/`](bom/) | Bill of materials and purchasing status | Git |
| [`exports/`](exports/) | Frozen STEP / STL / PDF snapshots for reviews and release tags | Git LFS |
| [`templates/`](templates/) | Part, assembly and drawing templates used by the team | Git LFS |
| [`docs/`](docs/) | Workflow, SolidWorks setup, project management, troubleshooting | Git |
| [`scripts/`](scripts/) | Setup and repository health checks | Git |
| [`.github/`](.github/) | Issue forms, PR checklist, CI checks | Git |

## Quick start (new teammate)

Prerequisites: Git for Windows (includes Git LFS), SolidWorks Student Edition
2026, and a GitHub account that has been added as a collaborator.

```powershell
git clone https://github.com/GabroH/SolidWorkz.git
cd SolidWorkz
git lfs install
git lfs pull
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Setup-Repo.ps1
```

`ExecutionPolicy Bypass` applies only to that process; it is needed because
Windows blocks unsigned scripts by default. If you use PowerShell 7, replace
`powershell` with `pwsh`.

Then read [`docs/WORKFLOW.md`](docs/WORKFLOW.md) before your first edit.

## The daily loop

```text
1. git switch main && git pull            # start from the latest design
2. Claim the file in the LOCK issue        # say what you are about to edit
3. git switch -c design/<you>-<topic>      # work on a branch, never on main
4. Open SolidWorks, edit, save, CLOSE it   # close before committing
5. git add <files> && git commit -m "..."  # small, described change
6. git push -u origin <branch>             # open a pull request on GitHub
7. Reviewer checks, merges, deletes branch # main is always a good baseline
```

The full version, including how to handle assemblies, vendor parts, renames
and releases, is in [`docs/WORKFLOW.md`](docs/WORKFLOW.md).

## Rules that keep the CAD usable

1. **Pull before you open SolidWorks.** An old assembly saved over a newer
   part is the most common way a team loses a day of work.
2. **One owner per file.** Assemblies, parts and drawings are binary; two
   people saving the same file means one version disappears. Claim it first.
3. **Never rename or move a referenced file in Explorer.** Use *Pack and Go*
   or *Find References* so the assembly keeps its links.
4. **Close SolidWorks before committing.** It keeps `~$` lock files and can
   hold a file handle that confuses Git.
5. **Small commits, pushed daily.** A commit is a checkpoint, not a backup
   of your whole hard drive.
6. **Never edit `main` directly.** Branch, push, open a pull request. The
   branch protection rule is there to protect the baseline.

## Git LFS in one minute

`.gitattributes` marks every CAD extension as LFS. Git then stores a small
pointer in history and uploads the real bytes to LFS storage, so a clone does
not download every historical version of every part.

Check what is tracked:

```powershell
git lfs ls-files
git lfs status
```

If a CAD file opens as a 130-byte text file starting with
`version https://git-lfs.github.com/spec/v1`, LFS content was not downloaded:

```powershell
git lfs install
git lfs pull
```

GitHub Free includes a limited LFS quota (currently about **1 GB of storage
and 1 GB of download bandwidth per month** for the repository owner). That is
enough for this project if we keep history clean, but it is not unlimited.
Our CI deliberately checks pointers **without downloading LFS content**, so
pull requests do not burn bandwidth. Large assemblies should be exported to
STEP for review instead of committing dozens of intermediate versions.

## Managing the project

- **Issues** are the task list: design changes, bugs, build tasks and file
  locks each have a form under [`.github/ISSUE_TEMPLATE/`](.github/ISSUE_TEMPLATE/).
- **Projects** is the board: *Backlog → In progress → In review → Done*.
- **Milestones** mark design reviews and build dates.
- **Pull requests** are the only way into `main`, and every CAD PR needs a
  screenshot or STEP export because GitHub cannot diff a `.SLDASM`.

Setup, labels and the weekly rhythm are in
[`docs/PROJECT_MANAGEMENT.md`](docs/PROJECT_MANAGEMENT.md).

## SolidWorks Student Edition notes

- Files saved with Student Edition carry an educational watermark and are
  licensed for learning/competition work, not commercial production. Check
  the education EULA before publishing files or using them outside the team.
- A commercial SolidWorks seat may refuse to open Student Edition files.
  Everyone on this project should use the same major version (2026).
- The 3DEXPERIENCE *Collaborative Designer* add-in is entitlement-based: it
  needs a role on the 3DEXPERIENCE platform, which the Student license does
  not include. No third-party plug-in can grant that entitlement. This repo
  is the practical alternative.

## License

Code, scripts and documentation are MIT licensed (see [`LICENSE`](LICENSE)).
CAD models are shared for the team's educational robotics work; if you want
an open-hardware license for the design itself (for example CERN-OHL-W-2.0),
open an issue and we will switch it before publishing outside the team.

---

Questions, ideas or a broken reference? Open an issue using the
**Bug report** form — it asks for the exact file and the SolidWorks version,
which is usually enough to fix it quickly.
