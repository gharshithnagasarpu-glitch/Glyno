# BHARATI rain and sweat casing prototype

This prototype targets rain and sweat exposure while keeping the curved body at **50 × 31 × 14.85 mm** overall and **13.95 mm** at the centre. It uses the existing 20 mm strap, PCB placement, battery, thermal stack and magnetic wireless puck. The amber and green lights sit flush on top and remain visible through the puck’s existing viewing channel. The powered USB-C puck is for dry use.

## CAD and STL parts

| STL | Function |
| --- | --- |
| `band-shell.stl` | Upper shell with two stepped LED seats and a recessed side-button boot seat |
| `band-base.stl` | Curved wrist base with perimeter groove, optical-window seat and blind force-sensor pocket |
| `seam-bead-reference.stl` | Nominal cured-in-place bond volume, 0.80 mm wide × 0.30 mm deep |
| `optical-window.stl` | Flush stepped clear insert, 11.70 × 7.70 mm with 0.36 mm maximum nominal thickness |
| `button-boot.stl` | Flexible boot with 0.32 mm membrane and integral stem |
| `force-puck.stl` | Internal load-transfer disc, Ø4.0 × 0.90 mm, above the unpierced force-sensor pocket |
| `top-light-pipe.stl` | One of two identical clear pipes, Ø1.30 mm stem with Ø2.05 mm flush cap |
| `puck-body.stl` and `puck-lid.stl` | Existing charging puck and matching viewing channel |

The rigid shell and base STLs are fit models in their CAD export orientations. The small-part STLs define nominal geometry for separate fabrication. The seam STL is a reference for a continuous cured adhesive bead. Apply an enclosure-compatible elastomeric adhesive in the seam groove and fixture both halves at the mating stops through cure. This is a bonded assembly that requires cutting the seam to reopen. Check bead continuity and squeeze-out before any powered build. Bond the optical window, boot and both light caps separately with materials validated for adhesion, sweat exposure and the intended skin contact. Use optically clear stock or a molded lens for the window and pipes. Check button travel, force-sensor response and optical signal after bonding.

The body height is already bounded by the current nominal board, protected cell, thermal and coil stack. The seals sit inside recessed seats, so this revision adds no external height. The optical window has 0.14 mm nominal clearance to the sensor envelope at the centre. Measure the actual board, window, bond thickness, and printed dimensions before final fabrication. Check that print porosity and roughness at bond surfaces suit the sealing process selected.

## Verification and intended use

Verify fit and water ingress on an unpowered enclosure first. Test the assembled enclosure for splash ingress to IEC 60529 IPX4 and separately test sealing and material stability after sweat exposure and repeated button operation. Then validate charging and temperatures with the real parts in the final sealed assembly before wear. This revision has no tested IP rating. Keep powered samples dry until validated. [IEC 60529](https://webstore.iec.ch/en/publication/2452)
