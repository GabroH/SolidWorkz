# CAD workspace

All native SolidWorks and vendor CAD files live **flat in this folder on
purpose**. SolidWorks stores references between an assembly and its parts as
relative paths, and the simplest way to keep those references valid after a
clone is to keep the whole set together.

Current baseline:

| File | Type | Notes |
| --- | --- | --- |
| `Asamblare.SLDASM` | Assembly | Main robot assembly |
| `Componenta 1.SLDPRT` | Part | Referenced by the assembly |
| `Servo Motor MG996R.STEP` | Vendor STEP | Referenced by the assembly |
| `Servo Motor Micro 9g.STEP` | Vendor STEP | Referenced by the assembly |

## Rules for this folder

1. **Pull before opening.** If `git status` is behind, pull first, then start
   SolidWorks. Opening an old assembly and saving over a newer part is the
   most common way teams lose work.
2. **Don't rename or move a referenced file in Explorer.** SolidWorks will not
   find it on the next open. Use *File > Pack and Go*, *File > Find
   References*, or *Save As* with references instead.
3. **Add subfolders only through Pack and Go.** If the assembly references
   `../parts/x.SLDPRT`, the relative path must stay correct for everyone.
4. **New vendor files:** import the STEP, save the native `.SLDPRT` next to
   it, and name both clearly (`Servo Motor MG996R.STEP` and
   `Servo Motor MG996R.SLDPRT`). Keep the vendor STEP as the traceable source.
5. **Don't commit** `~$*` lock files, `.bak` backups or eDrawings copies; the
   root `.gitignore` already covers them.

If a component opens as missing after a clone, see
[`docs/TROUBLESHOOTING.md`](../docs/TROUBLESHOOTING.md).
