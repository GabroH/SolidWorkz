# Templates

Put the team's SolidWorks templates here once they are agreed:

| File | Type | Used for |
| --- | --- | --- |
| `part.prtdot` | Part template | MMGS, named properties, material defaults |
| `assembly.asmdot` | Assembly template | MMGS, no stray components |
| `drawing.drwdot` | Drawing template | A3/A4 sheet, title block, revision table |

`.prtdot`, `.asmdot` and `.drwdot` are already covered by `.gitattributes`
(they are binary and stored in LFS).

## Rules

- One template per type, not five variants. Change the template in a PR and
  tell the team, because it affects every new document.
- Units: **MMGS**.
- The title block should carry: project name, part number, revision, date,
  designer, material and finish.
- Do not put a personal username or a machine-specific path in a template.
- After changing a template, existing parts are **not** updated
  automatically. Apply the change deliberately or leave old parts alone.

Point SolidWorks at these files in *Tools > Options > System Options >
Default Templates*.
