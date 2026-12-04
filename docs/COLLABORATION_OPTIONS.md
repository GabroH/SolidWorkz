# Collaboration options for a Student Edition team

The short answer: **the 3DEXPERIENCE add-in cannot be unlocked by a plug-in.**
It is an entitlement on Dassault's cloud platform, not a feature of the
SolidWorks installer. What you *can* change is the workflow around SolidWorks.
This page compares the realistic options for a 2–5 person robotics team.

## 1. What is actually blocked

The add-in that appears in SolidWorks (Collaborative Designer for SOLIDWORKS,
or the 3DEXPERIENCE connector) authenticates against a **3DEXPERIENCE
platform**. Your account needs a role such as *Collaborative Designer* on a
platform tenant. SolidWorks Student Edition includes the desktop CAD license,
not a platform role, so the add-in has nothing to log in to.

Consequences:

- Installing the add-in again, repairing the installation, or using a
  third-party "connector" will not create the entitlement.
- A plug-in can add features *inside* SolidWorks, but it cannot grant a
  Dassault cloud subscription.
- Education offerings change every year. If your school or team has a
  sponsored 3DEXPERIENCE tenant, ask the administrator to assign you a role —
  that is the only legitimate way to turn the add-in on.

Everything below is about replacing the *workflow*, not the entitlement.

## 2. What "collaboration" needs to cover

| Need | Why it matters | Git LFS covers it? |
| --- | --- | --- |
| Version history | Recover a design from last week | Yes |
| Review before merge | Catch a broken mate before it reaches the build | Yes (PR + screenshot) |
| File locking | Stop two people saving the same part | **No** (human protocol) |
| Concurrent editing | Two people in one assembly at once | No (no CAD tool does this well) |
| BOM / purchasing | Know what to order and what changed | Partly (CSV + issues) |
| Release snapshots | Freeze a buildable baseline | Yes (tags + STEP exports) |

No Git-based tool gives you true CAD locks on GitHub, because GitHub's LFS
server does not implement the locking API. `git lfs lock` will fail with
"locking not enabled". A front-end can add locks on top of Git (see
Anchorpoint), or you can use a server that supports them (SVN, Perforce, PDM).

## 3. The options, honestly compared

### A. Git + GitHub LFS — what this repository uses

**Cost:** free (GitHub Free). **Setup:** 30 minutes per person.
**Best for:** a small team that can agree on file ownership.

- Full history, branches, pull requests, issue tracking, CI checks.
- Works offline; every clone is a complete backup.
- CAD binaries are stored in LFS, not in normal Git history.
- **No server-side lock.** The `[LOCK]` issue form is the lock.
- A binary conflict cannot be merged; one side must be chosen and the other
  change re-applied by hand.
- Free LFS quota is small (roughly 1 GB storage + 1 GB/month bandwidth for
  the owner). Every committed version of a 2 MB part costs 2 MB.

Use it if the team will actually follow the pull/claim/branch/PR loop. If
people will edit the same assembly simultaneously "just this once", it will
hurt.

### B. Git + Anchorpoint

**Cost:** Team plan from €20/user/month; Personal is free for one
non-commercial user but has no file locking and is GitHub-only.
**Best for:** designers who want a visual client and real locks without
leaving Git.

Anchorpoint is a desktop client that sits on top of a normal Git repository
(including this one) and adds thumbnails, selective checkout, and **file
locking**: a file you check out is write-protected for everyone else until
you release it. Your data still lives in GitHub; Anchorpoint only stores
metadata.

That lock is enforced by the client, not by GitHub, so every teammate must use
Anchorpoint for it to mean anything. It is the closest thing to "PDM-lite"
without changing CAD tools.

### C. SolidWorks PDM Standard

**Cost:** included with SolidWorks Professional/Premium subscriptions; not
Student. **Setup:** a Windows Server (or a dedicated VM) with SQL Server
Express, plus a vault.

- Native check-in/check-out, revisions, workflow, BOM, where-used.
- The real answer if the team ever gets commercial seats.
- Heavy for five students, and the Student license cannot join a vault as a
  licensed client.

### D. 3DEXPERIENCE platform roles

**Cost:** paid per role, usually annual. **Best for:** teams that need cloud
review, concurrent-ish collaboration and a single data source.

- The native continuation of the blocked add-in.
- Education tenants exist; ask your school or Dassault education reseller
  whether a role is included.
- Overkill and over-budget for most student robotics teams unless sponsored.

### E. Subversion (SVN) + TortoiseSVN

**Cost:** free; you need a server (a spare PC, a NAS, or a hosted SVN).
**Best for:** teams that want *real* locks and do not need GitHub.

- `svn:needs-lock` marks a file read-only until someone locks it, which is
  exactly the CAD check-out model.
- Centralized: no local history, and a dead server stops the team.
- No pull requests, no issue tracker, no free hosting with the same
  ecosystem. You can run SVN alongside GitHub, but then you have two sources
  of truth.

### F. Perforce Helix Core

**Cost:** free tier for small teams (check the current user/workspace limit).
**Best for:** game/CAD pipelines that need locking and large binaries.

- Excellent binary handling and locking.
- Requires a server and an administrator; no SolidWorks integration out of
  the box.
- More machinery than a five-person robotics team usually wants.

### G. BOM-only tools (OpenBOM and similar)

These add a SolidWorks add-in for extracting a BOM and managing parts and
purchasing. They do **not** version CAD files or lock them. Useful later,
once the BOM in [`bom/`](../bom/) becomes painful; not a replacement for this
repository.

### H. Cloud drives (OneDrive, Google Drive, Dropbox)

Do not put a live SolidWorks assembly in a synced folder. Sync clients
create conflict copies of binary files, break references when they rename
folders, and cannot lock. Use them for sharing exports, not for the working
CAD.

### I. A different CAD tool (Onshape, Fusion)

Cloud CAD gives true concurrent editing and built-in version control, but it
is a different modeling kernel and file format. Switching means rebuilding
the robot, not importing it. Only worth it if the team is changing tools
anyway.

## 4. Recommendation for this team

Start with **Git + LFS and the ownership protocol** (this repository). It
costs nothing, teaches a workflow that transfers to professional engineering,
and is enough for 2–5 people if the lock issue is taken seriously.

Add **Anchorpoint** only if lost updates actually happen and the team is
willing to pay for the Team plan. It integrates with this same GitHub
repository, so nothing is thrown away.

Revisit **PDM Standard** if the team obtains Professional/Premium licenses.
Do not build a PDM server around Student seats; it will not be licensable.

## 5. What about "external plugins we can import"?

Be careful with the wording. There are three different things people sell:

1. **SolidWorks add-ins** (a `.dll` loaded in *Tools > Add-Ins*). They add
   commands inside SolidWorks — BOM export, batch export, parameter tools.
   They cannot add a 3DEXPERIENCE entitlement or a cloud backend.
2. **Git clients with CAD features** (Anchorpoint, GitHub Desktop, Sourcetree).
   They run beside SolidWorks and manage the files. Anchorpoint is the only
   one in this list that adds CAD-aware locking.
3. **PDM/PLM connectors** (SolidWorks PDM, 3DEXPERIENCE, Teamcenter, Aras).
   They require a server and licenses; they are not plug-ins you drop into a
   Student install.

If a product claims it can "merge SolidWorks files", ask for a demo on an
assembly with two conflicting mates. Binary CAD has no merge; the claim is
usually about comparing metadata or visuals, not geometry.

## 6. Student Edition licensing caution

Student Edition is for learning and competition work, not commercial
production. Files carry an educational flag, and publishing them publicly
(as this repository does) is a decision the team should make deliberately.
If sponsors or manufacturers will receive the CAD, check the education EULA
and consider exporting neutral STEP instead of sharing native Student files.
The MIT license in this repository covers the team's own code and docs; it
cannot override Dassault's license terms for the CAD files.

## Sources

- [Git LFS on GitHub — limits and pointer files](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-git-large-file-storage)
- [Git LFS billing and free quota](https://docs.github.com/en/billing/concepts/product-billing/git-lfs)
- [Anchorpoint — Git for SolidWorks and pricing](https://www.anchorpoint.app/blog/git-with-solidworks)
- [Anchorpoint pricing — file locking is a Team-plan feature](https://www.anchorpoint.app/pricing)
- [GrabCAD Workbench retirement (2022)](https://blog.grabcad.com/blog/2022/08/09/a-fond-farewell-to-grabcad-workbench/)
- [SolidWorks education licensing](https://www.solidworks.com/sw/docs/EDU_EULA_EducationEdition_ENG.pdf)
