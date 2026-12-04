# Troubleshooting

Start with the repository health check:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Test-Repo.ps1
```

It catches the most common problems: CAD files that missed LFS, pointer files
that were never downloaded, and oversized non-LFS files. If it passes and the
problem is inside SolidWorks, use the sections below.

## A CAD file is 130 bytes and starts with "version https://git-lfs..."

That is an LFS **pointer**, not the model. Git LFS is installed but the
content was not downloaded (common after a clone made with LFS disabled, or
after a bandwidth quota error).

```powershell
git lfs install
git lfs pull
```

Then verify:

```powershell
git lfs ls-files
Get-Item "cad\Asamblare.SLDASM" | Select-Object Length
```

`Asamblare.SLDASM` should be about 400 KB, not 130 bytes.

If `git lfs pull` says `batch response: This repository is over its data
quota`, the owner's monthly LFS bandwidth is exhausted. Wait for the reset,
or ask the owner to check **Settings → Billing → Git LFS**. Do not delete and
re-clone; that makes it worse.

## The assembly opens with missing components

The part exists but SolidWorks cannot resolve its stored path. Causes, in
order of likelihood:

1. **The parent was moved without its children.** Use *File > Find
   References*, repoint each missing document, save the assembly.
2. **The clone is incomplete.** Run `git lfs pull`, then reopen.
3. **Someone renamed a file in Explorer.** Check `git log --follow -- <old
   path>` and the PR that touched it. Restore the old name, or update all
   parents in one commit.
4. **A search path points at an old folder.** *Tools > Options > System
   Options > External References* — remove machine-specific search paths;
   this repository uses relative paths.

Do not suppress missing components to make the warning go away. The next
person will inherit a silently incomplete assembly.

## "This file was saved by a newer version of SolidWorks"

The file's service pack or major version is newer than yours. Update
SolidWorks, or ask the author to save a version you can open. Do not use a
"version downgrade" hack on a binary file; it corrupts features silently.

The team standard is **SolidWorks Student Edition 2026**, same service pack
where possible.

## "Access is denied" or "the file is locked" when saving/committing

- SolidWorks still has the file open. Close it and retry.
- A `~$` lock file is left over after a crash. Close SolidWorks, delete the
  `~$...` file, reopen.
- OneDrive/Google Drive is syncing the folder. Move the repository out of a
  synced folder; cloud sync and Git do not mix.
- Windows itself is blocking the file (read-only attribute, antivirus scan).
  Wait a few seconds and retry; if it persists, check the file's properties.

## Push rejected: file too large (GH001) or "exceeds 100 MB"

A CAD file was committed **without** LFS. The `.gitattributes` must exist and
match the extension *before* the first `git add`.

Check what Git thinks:

```powershell
git check-attr filter -- "cad/your-file.SLDPRT"
```

It must print `filter: lfs`. If it prints `filter: unspecified`, the pattern
is missing or misspelled. Add it to `.gitattributes`, then:

```powershell
git rm --cached "cad/your-file.SLDPRT"
git add "cad/your-file.SLDPRT"
git commit --amend --no-edit
```

If the file is already pushed, **stop**. Rewriting pushed history requires
`git lfs migrate import` plus a force-push, and everyone must re-clone or
reset. Coordinate with the CAD lead first.

## Merge conflict on a `.SLDASM` / `.SLDPRT`

Expected: Git cannot merge binary files. Do not open the conflicted file in
SolidWorks and save it — you will commit a corrupt half-merge.

```powershell
git status
git checkout --ours -- "cad/Asamblare.SLDASM"     # or --theirs
git add "cad/Asamblare.SLDASM"
git commit -m "fix(cad): keep reviewed assembly after binary conflict"
```

Then re-apply the other side's *intent* manually in SolidWorks and open a new
PR. Note in the PR what was re-applied. See
[`CONTRIBUTING.md`](../CONTRIBUTING.md#when-two-people-changed-the-same-file).

## `git lfs lock` says locking is not supported

Correct. GitHub's LFS server does not implement the locking API, so the
command cannot work. Locking is handled by the `[LOCK]` issue form. If you
need enforced locks, read
[`COLLABORATION_OPTIONS.md`](COLLABORATION_OPTIONS.md) (Anchorpoint, SVN,
Perforce, PDM).

## The CI check "CAD files are in Git LFS" fails

Open the failed run and read the `::error file=...` line. It names the file
that is not stored in LFS. Usually:

- a new extension was committed before it was added to `.gitattributes`;
- someone used `git add -f` on a file that `.gitignore` excluded;
- a file was copied from another repository with its history.

Fix locally, amend if the commit is not pushed, then push again. If it is
already on `main`, the CAD lead must decide between a history rewrite and
accepting the bloat.

## PowerShell says "running scripts is disabled on this system"

Windows' default execution policy blocks `.ps1` files. Run the script with a
one-process bypass:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Setup-Repo.ps1
```

This does not change the machine policy; it applies only to that process.
(If you use PowerShell 7, `pwsh` works the same way.)

## `git status` shows a CAD file as modified but I changed nothing

Usually a line-ending or filter issue, or SolidWorks rewrote the file on open
(SolidWorks sometimes touches the file even without a save).

```powershell
git diff --stat
git restore "cad/the-file.SLDPRT"
```

If it keeps coming back, the LFS filter is not installed:

```powershell
git lfs install --local
git config --get filter.lfs.clean
```

The last command must print `git-lfs clean -- %f`.

## Clone is slow or fills the disk

LFS downloads the latest version of every tracked file. For a quick look
without the models:

```powershell
$env:GIT_LFS_SKIP_SMUDGE = "1"
git clone https://github.com/GabroH/SolidWorkz.git
```

You get pointer files; run `git lfs pull` only for the folders you need. If
you need one file:

```powershell
git lfs pull --include="cad/Asamblare.SLDASM"
```

## "detected dubious ownership in repository"

Git refuses a repository owned by another Windows account (common on a shared
lab PC). Add the folder as a safe directory:

```powershell
git config --global --add safe.directory "D:/path/to/SolidWorkz"
```

Only do this for a folder you trust.

## Student Edition watermark or "educational file" warning

Expected. Files saved by Student Edition are flagged. Commercial seats may
open them for review but the flag remains, and they must not be used for
commercial production. If a sponsor needs clean files, export STEP and send
that instead of the native Student file.

## I committed a bad change — how do I undo it?

- **Not pushed yet:** `git reset --soft HEAD~1` (keeps your files), fix, and
  commit again.
- **Already pushed to a branch:** `git revert <sha>` creates a new commit that
  undoes it. Do not force-push a shared branch.
- **Already merged to `main`:** revert on a new branch, open a PR, and tag the
  fix. The history should show both the mistake and the correction; that is
  useful, not embarrassing.
- **Lost work because SolidWorks crashed:** check
  `%LOCALAPPDATA%\SolidWorks\Backup` (or the path set in *Backup/Recover*)
  before doing anything else. Then commit the recovered file on a branch.

## Still stuck?

Open a **Bug report** issue with:

- the exact file path and the commit SHA (`git rev-parse --short HEAD`);
- your SolidWorks version and service pack;
- the output of `scripts/Test-Repo.ps1`;
- a screenshot of the error.

That is usually enough to reproduce the problem without a screen-share.
