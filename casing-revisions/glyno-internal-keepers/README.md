# Glyno band with internal steel keepers

This prototype targets rain and sweat exposure while keeping the curved body at **50 × 31 × 14.85 mm** overall and **13.95 mm** at the centre. It uses the existing 20 mm strap, PCB placement, battery, thermal stack and magnetic wireless puck. A flush 4.95 × 1.95 mm diffuser reads as one short bar. Its two stems couple to the existing amber and green LEDs and the bar aligns with the puck’s existing viewing channel. “Glyno” is physically recessed in calligraphy in the centre of the graphite shell. The powered USB-C puck is for dry use.

## CAD and STL parts

| STL | Function |
| --- | --- |
| `band-shell.stl` | Upper shell with engraved Glyno wordmark, interior-bonded diffuser opening, blind keeper recesses and graphite button boot seat |
| `band-base.stl` | Curved wrist base with perimeter groove, optical-window seat and blind force-sensor pocket |
| `seam-bead-reference.stl` | Nominal cured-in-place bond volume, 0.80 mm wide × 0.30 mm deep |
| `optical-window.stl` | Flush stepped clear insert, 11.70 × 7.70 mm with 0.36 mm maximum nominal thickness |
| `button-boot.stl` | Flush graphite boot with 6.00 × 2.80 mm face, 0.32 mm membrane and integral stem |
| `force-puck.stl` | Internal load-transfer disc, Ø4.0 × 0.90 mm, above the unpierced force-sensor pocket |
| `light-bar.stl` | One shared 4.95 × 1.95 mm visible diffuser with an inner bonding flange and two Ø1.30 mm stems |
| `puck-body.stl` and `puck-lid.stl` | Existing charging puck and matching viewing channel |

The rigid shell and base STLs are fit models in their CAD export orientations. The small-part STLs define nominal geometry for separate fabrication. The seam STL is a reference for a continuous cured adhesive bead. Apply an enclosure-compatible elastomeric adhesive in the seam groove and fixture both halves at the mating stops through cure. This is a bonded assembly that requires cutting the seam to reopen. Check bead continuity and squeeze-out before any powered build. Bond the optical window, boot and diffuser separately with materials validated for adhesion, sweat exposure and the intended skin contact. Use optically clear stock or a molded lens for the optical window and diffuser. Check button travel, force-sensor response and optical signal after bonding.

The face of the side button is coplanar with the graphite shell at y = −15.50 mm. The rounded 6.20 × 3.00 mm recessed seat leaves 0.10 mm nominal edge clearance on each straight side, and the membrane has a 0.23 mm nominal bond allowance over the seat. Match the pigment and low-gloss finish of the molded flexible boot to an actual shell sample. Bond the perimeter continuously and leave the membrane free over the central switch slot. Verify seal continuity, actuation travel and the printed seat dimensions before choosing a production tolerance.

The Glyno engraving is 0.16 mm deep and approximately 24 × 11 mm, adapted from outlined Snell Roundhand Bold. It is part of the shell STL. The top face remains continuous below the wordmark with 1.04 mm nominal roof material. Check stroke visibility on the intended print or machining process.

The light bar installs from inside the shell. Its continuous flange has 0.80 mm nominal overlap around the opening and a 0.10 mm axial bond allowance. Bond the flange all the way around to the roof, fixture the face flush through cure and check for voids. Use clear stems with a diffusing or frosted visible face. Measure amber and green brightness, uniformity and docked viewing angle.

Two Ø4 × 0.40 mm passive steel keepers are bonded into blind internal recesses and finish above the inner roof plane. Leave a continuous 0.70 mm nominal polymer roof above each recess and insulate the installed steel from the graphite thermal stack. The puck retains the active magnets, and its mating face stays flat. Moving the steel inside adds roughly 0.74 mm to the prior magnet-to-steel spacing. Check dock retention under pull, shear and strap movement, and then measure wireless transfer and temperature with the final steel, ferrite and enclosure materials.

The body height is already bounded by the current nominal board, protected cell, thermal and coil stack. The seals sit inside recessed seats, so this revision adds no external height. The optical window has 0.14 mm nominal clearance to the sensor envelope at the centre. Measure the actual board, window, bond thickness, and printed dimensions before final fabrication. Check that print porosity and roughness at bond surfaces suit the sealing process selected.

## Verification and intended use

Verify fit and water ingress on an unpowered enclosure first. Test the assembled band for splash ingress to IEC 60529 IPX4. For a temporary-immersion claim, also test to IPX7. Separately test sealing and material stability after sweat exposure and repeated button operation. Then validate charging and temperatures with the real parts in the final sealed assembly before wear. This revision has no tested IP rating. Keep powered samples dry until validated. [IEC 60529](https://webstore.iec.ch/en/publication/2452)

## Charging confirmation firmware

`firmware/charge_haptic.c` contains the Raytac integration logic. Poll it every 50 ms with a zero-initialized state and a coherent charger snapshot. Supply BQ25180 STAT0 (0x00), ICHG_CTRL (0x04), and the firmware's charging-inhibit flag from its fault and temperature handling. Mark the snapshot invalid if a required read or status check fails. The module arms after a second with input power absent and emits one event after 250 ms of valid, active charging. A short power dropout, a charging pause, or rebooting while docked produces no repeat click. [BQ25180 datasheet](https://www.ti.com/lit/ds/symlink/bq25180.pdf)

Pass a nonzero return to `bharati_charge_haptic_play` under the motor driver’s lock. Its callbacks wrap the existing DRV2605L I²C reads and writes. In the configured DRV2605L internal-trigger mode, play effect 6 once using waveform slots 1 and 2 (registers 0x04 and 0x05), with slot 2 set to zero, then assert GO (0x0C). Start only after the existing motor initialization and confirmed idle state, and drop a busy or failed request for that docking. The initial effect is a low-amplitude sharp click. The ERM library, rated voltage and drive clamp depend on the actual motor and must be configured and verified on hardware. [DRV2605L datasheet](https://www.ti.com/lit/ds/symlink/drv2605l.pdf)

The firmware module is host-tested. Raytac application integration, flashing and motor validation on the real band remain pending.
