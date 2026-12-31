# Glyno band and puck PCB review

**Fabrication release is pending.** This folder contains revised KiCad drafts and rule-check reports.

| Review | Raytac band | ST puck |
| --- | --- | --- |
| Nominal bare board | 40.00 × 22.00 × 0.80 mm | 19.60 × 16.60 × 0.80 mm |
| Land patterns placed | Raytac module, ST receiver, two LEDs, two resistors | ST transmitter, GCT USB-C |
| Copper routed | Two LED anode connections, four segments | Pending |
| ERC | 10 errors | 15 errors, 1 warning |
| DRC | 51 clearance errors and 26 unconnected pairs | 14 edge-clearance errors and 44 unconnected pairs |

The reports use the local FixturFab WASM build of KiCad 10.0.0. Native schematic parity and the final fabricator rule deck remain pending. Zero DRC errors on the incoming puck outline reflected its lack of footprints and copper. [KiCad CLI documentation](https://docs.kicad.org/10.0/en/cli/cli.html) · [WASM check engine](https://github.com/FixturFab/kicad-utilities-wasm)

## Band

- Captured all 61 Raytac lands, assigned P0.05 to the BQ25180 fault interrupt and added its pull-up. Added the TPS63031 reference input bypass and second output capacitor and changed the inductor to the reference 1.5 µH. [Raytac](https://www.tme.eu/Document/ed86b366eb746e61142b1a3449e1d421/MDBT50Q-U1MV2-INS.pdf) · [TI charger](https://www.ti.com/lit/ds/symlink/bq25180.pdf) · [TI regulator](https://www.ti.com/lit/ds/symlink/tps63031.pdf)
- Placed Raytac and ST receiver land patterns and routed each 680 Ω resistor to its LED anode. Both LED centres align with the latest light-bar stems. R31 and R32 were repositioned to clear the board edge. The LED cathodes, rail and remaining circuits still require complete placement and routing.
- The ST receiver has 0.214 mm lands on 0.40 mm pitch. The 0.186 mm nominal gap is below the current 0.20 mm rule. Confirm the breakout, mask and via process before freezing the rule deck. The RX sense, enable and service connections still need closure. [HDI fabrication guidance](https://jlcpcb.com/help/article/via-in-pad-pofv-guide)

## Puck

- Captured all 72 transmitter balls, including the separate analog, signal and power returns. Added the reference NTC bias and VIN bypass capacitors. The ASK sense circuit, VIN/VINV integration, reset, USB-C current handling and controller settings still need closure. [ST TN1442 Rev 2](https://device.report/m/4f6283364ec61f935e283a860711dd8defbf2eff2d481db58eaf25dcdd306154.pdf)
- The actual USB4500-03-0-A land pattern reveals 12 signal-pad and two forward shell-slot edge violations at the draft 4.98 × 9.10 mm notch. The contact copper starts about 0.07 mm from the draft cut edge and the forward mounting lands intersect the end edge. Check the connector-specific cutout and its retention support together with the puck port before ordering. [GCT mechanical drawing](https://www.avelmak.sk/media/dsc_items/91549/usb4500.pdf)

Radio footprint geometry comes from the KiCad RF_Module library. The ST and USB-C pad data comes from the JLCEDA/EasyEDA Official Library, © JLCEDA/EasyEDA, part records C5267845, C5267847 and C5354966. Cross-check orientation, plating, paste and mask with the manufacturer and assembler before release. [KiCad footprint library](https://gitlab.com/kicad/libraries/kicad-footprints) · [JLCEDA](https://lceda.cn/) · [EasyEDA](https://easyeda.com/)

## Hardware bring-up and validation

Host tests passed for the app’s charging, paused, full and disconnect states, and for the haptic module’s charge-start logic. A Glyno assembly and programmer are needed to flash and measure the actual hardware.

1. Finish the schematic and routing and run native KiCad ERC, DRC with schematic parity, and CAM review. Compare the assembled board, actual connector and harnesses with the enclosure.
2. Check the supply rails, SWD, idle current and motor startup on a current-limited bench supply. Bring up BLE and compare each sensor and the battery gauge with references.
3. Verify ST configuration, charging current, fault response and temperatures off-wrist with the final magnetic and coil stack. Confirm the haptic pulse, amber light and green full indication on hardware.
4. Test the seals on the unpowered enclosure and repeat after sweat exposure and button cycling. Record splash and temporary-immersion results separately if both are claimed. [IEC 60529](https://webstore.iec.ch/en/publication/2452)
