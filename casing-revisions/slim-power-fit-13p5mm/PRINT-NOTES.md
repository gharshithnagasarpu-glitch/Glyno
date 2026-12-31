# BHARATI 13.5 mm casing fit prototype

Order one shell and one base for an unpowered fit check. Import both STLs in millimetres at 100% scale. The assembled body is 50 × 31 × 13.5 mm, or 62.4 mm long including the 20 mm strap lugs. The original slip-fit base mates with the deeper shell. Use inert component models for assembly checks.

| Feature | Nominal allowance |
| --- | --- |
| Cell | 24 × 20 × 4.4 mm, offset 6 mm along the long axis |
| Protection electronics | 10 × 8 × 2.5 mm above the PCB at the opposite end from the cell. Confirm the protected-pack assembly and lead routing before placement. |
| Passive thermal interface | 12 × 8 × 0.8 mm for an insulated spreader and interface material beneath the upper shell, next to the protection bay |
| Vertical spacing | 0.9 mm between the nominal PCB component envelope and cell. 1.0 mm above the cell for thermistor, insulation and supplier clearance. |

The provisional stack requires 13.4 mm before rounding to 13.5 mm. The 1.0 mm allowance must be checked against the selected cell and its mounting requirements. The thermal pocket reserves space and guide ribs for a component to be fitted separately. The PA12 shell itself does not provide a validated heat path. See POWER-THERMAL-REQUIREMENTS.md for the bench checks.

For a graphite finish, request MJF PA12 with graphite blasting. The Invella mount has a 20.20 mm opening and provisional blind seats 1.10 mm in diameter and 1.30 mm deep. Give the shop the actual strap and ask it to confirm the finished pin fit. Keep the battery, electronics and thermal interface dimensions editable in casing-draft.scad until measured.
