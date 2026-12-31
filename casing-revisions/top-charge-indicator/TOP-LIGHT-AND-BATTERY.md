# BHARATI top charge lights and battery readout

The curved band remains 50 × 31 × 14.85 mm overall, with a 13.95 mm centre depth and 20 mm strap mounts. Two clear light pipes terminate flush on the top. The magnetic wireless puck has a 3.60 mm wide capsule-shaped viewing channel aligned with both pipes. The opening clears the coil and controller envelopes in CAD. The puck remains 10.50 mm thick.

## Mechanical fit

| Feature | Prototype design |
| --- | --- |
| Amber and green centres | x = 19.05 mm, y = −4.65 mm and −7.65 mm in casing coordinates |
| Shell bores | Ø1.60 mm at 3.00 mm centre spacing |
| Light pipe envelopes | Ø1.30 × 10.10 mm, from the maximum mounted LED height to the top surface |
| Puck viewing channel | 3.60 × 6.60 mm overall through the body and lid, aligned to both centres |

Use these STLs for an unpowered fit sample. The clear pipes are separate pieces. Fit and retain pipes with a measured seating method, confirm optical brightness and separation in both docked and undocked states, and validate the shell seal before wear. A clear puck insert can be evaluated if better visibility is required. Print-test the small bores with the selected process. The CAD uses nominal placement envelopes and leaves the real PCB, cell, leads, and tolerance stack to be measured.

## PCB circuit

| State | Ref | Part | Drive |
| --- | --- | --- | --- |
| Charging | D1 | [Würth 150060AS75000](https://www.we-online.com/components/products/datasheet/150060AS75000.pdf) | Raytac pad 38 / P0.16 through cathode net CHG_AMBER_N |
| Full | D2 | [Würth 150060VS75000](https://www.we-online.com/components/products/datasheet/150060VS75000.pdf) | Raytac pad 39 / P0.15 through cathode net CHG_GREEN_N |

Both indicators are active low. R31 and R32 are separate 680 Ω 1% 0402 anode resistors from 3V3. Initialize both outputs high before enabling indicator drive. Validate the 3.3 V rail, actual LED current and brightness, and the Raytac drive setting on a bench unit. The revised KiCad files contain draft schematic capture, LED and resistor land patterns, and mechanical placement. Copper routing, electrical-rule and design-rule closure, and fabrication outputs remain pending. [Raytac module pinout](https://www.tme.eu/Document/ed86b366eb746e61142b1a3449e1d421/MDBT50Q-U1MV2-INS.pdf)

## App and firmware contract

Send the MAX17048 state of charge as tenths of a percent in bytes 16–17 of the existing 20-byte v3 frame. Reserve 65535 for an unavailable estimate. In byte 1, set bit 3 when valid charger status is available. Bits 4, 5 and 6 indicate active charging, confirmed completion and paused charging respectively. Set at most one of those state bits. The app shows an estimate from live data and displays “Fully charged” only on a confirmed completion flag. [MAX17048 gauge datasheet](https://www.analog.com/media/en/technical-documentation/data-sheets/MAX17048-MAX17049.pdf)

The BQ25180 STAT0 charge-state value 0b11 also covers host-disabled charging. Confirm valid input, charging enabled and absence of a blocking fault or temperature pause before classifying that value as complete. Amber is on during active charging, green is on after confirmation, and both are off when charging pauses, the puck is removed, or status is unavailable. The dashboard demo simulates this behavior. Actual charge status requires Raytac firmware and off-wrist verification. [BQ25180 charger datasheet](https://www.ti.com/lit/ds/symlink/bq25180.pdf)
