# Bill of materials

[`BOM.csv`](BOM.csv) is the single source of truth for what the robot is made
of, what we still need to buy, and what has arrived. It is plain CSV so it
diffs cleanly in a pull request and can be opened in Excel, LibreOffice or
Google Sheets.

## Columns

| Column | Meaning |
| --- | --- |
| `Part Number` | `SWZ-###`. Assembly = `000`–`099`, structure = `100`–`199`, actuation = `200`–`299`, electronics = `300`–`399`, fasteners = `900`–`999` |
| `Description` | Human name, matching the drawing |
| `Subsystem` | Structure, Actuation, Electronics, Fasteners, Assembly |
| `Qty` | Per robot. Include spares in `Notes`, not here |
| `Material` / `Finish` | What to buy or print with |
| `Source` | `Team` (we make it), `Vendor`, `Donated` |
| `Vendor` | Shop or supplier |
| `Unit Price` / `Currency` | Last known price; do not guess silently |
| `Lead Time` | Days, if known |
| `Status` | `In design`, `To order`, `Ordered`, `Received`, `Printed`, `Dropped` |
| `CAD File` | Path inside this repository |
| `Notes` | Spares, substitutes, links, why a part is blocked |

## Rules

1. Every CAD file that represents a physical part gets a row. A part without
   a BOM row will be missing from the build.
2. Update `Status` in the same PR that changes the design, not a week later.
3. Do not delete rows when a part is dropped; set `Status` to `Dropped` and
   say why in `Notes`. The history is useful.
4. Prices are approximate and may be stale; the vendor quote wins when
   ordering. Put the quote date in `Notes` if it matters.
5. Open the CSV in Excel with **Data → From Text/CSV** and UTF-8 to keep the
   `î`/`ș` characters intact. Save as CSV UTF-8, not `.xlsx`.
