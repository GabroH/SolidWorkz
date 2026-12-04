## What changed

<!-- One paragraph. What, where, why. -->

## Files

<!-- Exact paths, e.g. cad/Asamblare.SLDASM, cad/Componenta 1.SLDPRT -->

## Why

<!-- The problem this solves. Link the issue: Closes #123 -->

## Evidence

<!--
GitHub cannot diff a .SLDPRT. Attach a screenshot of the isometric view,
a STEP export, or a PDF drawing. Reviewers should not need SolidWorks to
understand the intent.
-->

## CAD checklist

- [ ] I pulled the latest `main` before opening SolidWorks.
- [ ] I claimed these files with a `[LOCK]` issue and closed it (or will close it on merge).
- [ ] The assembly opens with **no missing references**.
- [ ] Only the intended files are in this PR (no `~$`, `.bak`, `.dwl` or exports I did not mean to commit).
- [ ] New binary formats are covered by `.gitattributes` (or there are no new formats).
- [ ] SolidWorks was closed before committing.
- [ ] `scripts/Test-Repo.ps1` passes locally.
- [ ] The BOM/drawing is updated if this changes a purchased part or an interface.

## Reviewer notes

<!--
Open the branch locally, open the main assembly, check mates and fit.
For binary conflicts, one side survives and the other change is re-applied.
-->
