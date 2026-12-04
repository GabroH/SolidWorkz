# Managing the project on GitHub

The repository is the single source of truth for CAD. GitHub is where the
work is planned, reviewed and released. This page is the operating manual for
that side of the project.

## 1. The three layers

| Layer | Tool | What it answers |
| --- | --- | --- |
| Work items | **Issues** | What needs to be done, by whom, by when |
| Flow | **Projects** board | What is in progress and what is next |
| Change control | **Pull requests** | Is this change safe to put on `main`? |

Do not use issues as a chat. A decision that matters belongs in
[`docs/`](.) or in the PR description; issues get closed and forgotten.

## 2. Issues

Four forms are configured in
[`.github/ISSUE_TEMPLATE/`](../.github/ISSUE_TEMPLATE/):

| Form | Label | Use it for |
| --- | --- | --- |
| Design change | `design` | New geometry, a different mount, a revised assembly |
| Bug report | `bug` | Broken reference, wrong mate, failed print, CI failure |
| Task | `task` | Purchasing, machining, documentation, build work |
| File lock request | `lock` | Claiming CAD files before editing them |

Every design issue should name the **exact file paths**. "Fix the arm" is not
actionable; `cad/Asamblare.SLDASM` + `cad/Componenta 1.SLDPRT` is.

### Issue lifecycle

```text
Open → triaged (label + milestone + owner) → in progress → in review (PR) → closed
```

Close an issue only when the change is merged, or when the work is explicitly
abandoned with a comment saying why. A closed issue with no PR and no note is
a lost decision.

## 3. Labels

Create these once (the script in §7 does it for you):

| Label | Color | Meaning |
| --- | --- | --- |
| `design` | `#1D76DB` | Geometry or assembly change |
| `bug` | `#D73A4A` | Something is broken |
| `task` | `#0E8A16` | Non-CAD work |
| `lock` | `#FBCA04` | A file is claimed; do not edit it |
| `docs` | `#0075CA` | Documentation only |
| `bom` | `#5319E7` | Bill of materials / purchasing |
| `blocked` | `#B60205` | Waiting on a decision, part or person |
| `needs-review` | `#F9D0C4` | PR is ready for a reviewer |
| `p1` | `#B60205` | Do this first |
| `p2` | `#D93F0B` | Normal priority |
| `p3` | `#FBCA04` | Nice to have |

Keep the set small. A label nobody uses is noise.

## 4. Projects board

Create one project: **Robot build**.

Columns:

1. **Backlog** — everything accepted but not started.
2. **In progress** — claimed and being worked on (max 2 per person).
3. **In review** — PR open, waiting for a reviewer.
4. **Blocked** — waiting on a part, decision or sponsor.
5. **Done** — merged this cycle.

Settings:

- *Auto-add*: issues with label `design`, `bug` or `task`.
- *Auto-archive*: items closed for more than 14 days.
- Group by **Milestone**, sort by **Priority**.

The board is reviewed in the Monday stand-up. If a card has not moved in two
weeks, either split it, block it, or close it.

## 5. Milestones

Use dates that match the competition calendar, not arbitrary sprints:

| Milestone | Exit criterion |
| --- | --- |
| `M0 — Kickoff` | Repo set up, team onboarded, drivetrain concept chosen |
| `M1 — Concept review` | Layout assembly, mass budget, major interfaces agreed |
| `M2 — Detailed design` | Every part modeled, drawings and BOM complete |
| `M3 — Build` | Parts received/printed, assembly fits, wiring clearance checked |
| `M4 — Competition` | Robot tested, spare parts packed, release tagged |

A milestone is done when its exit criterion is true, not when the date
arrives. Move the date and say why in the milestone description.

## 6. Branch protection (do this once)

GitHub → **Settings → Branches → Add branch protection rule**:

- Branch name pattern: `main`
- **Require a pull request before merging** — yes
- **Require approvals** — 1
- **Dismiss stale approvals when new commits are pushed** — yes
- **Require status checks to pass** — select `CAD files are in Git LFS`
- **Require conversation resolution** — yes
- **Do not allow bypassing the above settings** — yes for everyone
- **Allow force pushes** — no
- **Allow deletions** — no

This is what makes "never edit main directly" real instead of a suggestion.
For a public repository on GitHub Free these rules are available.

## 7. One-time GitHub setup script

If the GitHub CLI (`gh`) is installed and authenticated:

```powershell
gh auth login
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Setup-GitHub.ps1
```

The script creates the labels and milestones above and prints the branch
protection checklist. It does not change repository settings silently.

## 8. Roles

| Role | Person | Responsibilities |
| --- | --- | --- |
| CAD lead | `@GabroH` | Reviews every CAD PR, owns `main`, cuts releases |
| Designers | team | Claim locks, branch, model, screenshot, PR |
| Build lead | team | Checks printability/manufacturability, updates build notes |
| BOM owner | team | Keeps [`bom/BOM.csv`](../bom/BOM.csv) and purchasing status current |
| Reviewer | rotating | Opens the branch locally, checks references and fit |

One person can hold two roles while the team is small, but the CAD lead
should not be the only reviewer forever. Add a second reviewer once someone
has merged three PRs.

## 9. Weekly rhythm

**Monday — 15 minutes**

- Walk the board right to left: Done, In review, Blocked, In progress.
- Every In-progress card gets an owner and a date.
- Every Blocked card gets a named person who will unblock it.
- Agree the week's merge target (usually one subsystem).

**Wednesday — midweek check**

- Any PR older than two days gets reviewed or closed.
- Any `[LOCK]` issue older than five days is released or escalated.

**Friday — merge window**

- Merge reviewed PRs.
- Tag a release only if the exit criterion is met.
- Update the BOM and the build log.

## 10. Definition of ready / done

An issue is **ready** when it has:

- exact file paths and a clear acceptance criterion;
- a priority label and a milestone;
- an owner (assigned);
- no unresolved dependency on an open question.

A PR is **done** when:

- CI passes and one reviewer approved;
- the assembly opens with no missing references;
- the BOM/drawing is updated if needed;
- the lock issue is closed;
- the branch is deleted after squash-merge.

## 11. When GitHub is not enough

If the team starts missing locks, losing updates weekly, or needs
where-used/revision workflows, stop adding process to GitHub and read
[`COLLABORATION_OPTIONS.md`](COLLABORATION_OPTIONS.md). The right answer may
be Anchorpoint or a PDM vault, not more labels.
