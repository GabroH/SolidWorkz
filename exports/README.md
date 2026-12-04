# Exports

Frozen, reviewable snapshots of the design. These are committed **on purpose**
so a reviewer, a sponsor or the build team can download one file without
installing SolidWorks or cloning LFS history.

## Layout

```text
exports/
  v0.1.0/
    robot-assembly.step
    robot-assembly.stl
    drawing-arm.pdf
    README.md          # what this baseline contains and what changed
```

## Rules

1. Export from a tagged commit, not from a work-in-progress branch.
2. STEP: **AP242**, units **mm**, assembly as a single file unless a flat
   structure is requested.
3. STL/3MF: only for parts that will be printed; keep the triangle count
   reasonable (a 300 MB STL is not reviewable).
4. Name files by content (`arm-mount.step`), not `Part1(2).step`.
5. Do not commit intermediate exports. Replace them in a new release folder
   when the baseline changes.
6. `exports/` is LFS because the files are binary; keep each release small.
