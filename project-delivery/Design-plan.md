# BHARATI Band design plan

Design one screenless wearable that can capture repeatable pulse and motion data, fit securely on the wrist, and transmit validated prototype readings to the bench dashboard. Keep the graphite housing, charcoal woven strap and detachable sage charging pack from the product concept. Use the existing Rev A enclosure as a fit target and the earlier printed housing as a test fixture.

## What goes where

| Interface | Design decision | Review evidence |
|---|---|---|
| Housing and strap | Start with the 50 × 34 × 15 mm Rev A envelope and 21 mm woven strap target. Locate the two strap attachments at opposite ends of the case. Test replaceable spring-bar end links against printed retainers and keep both attachment loads away from the sensor seat. | Show a fitted, unpowered mockup and record whether the strap slips, pulls out, obstructs the charger, or bridges the sensor window. |
| Skin contact | Put the MAX30102 window over the center of the wrist-facing base. Use a replaceable opaque gasket around the optical opening. Compare flat and curved bases on the same fixture and strap setting. Keep a separate thermally isolated location for the optional wrist-temperature sensor. | Check contact, light leakage, window clearance and comfort. Compare signal coverage and pulse error against the same reference before choosing a base. |
| Board and radio | Fit the provisional 40 × 22 × 0.8 mm PCB with the antenna at an end. Keep the cell, coil, conductor and fasteners out of the module's reference keepout. Reserve programming, reset and current-measurement access. | Obtain the exact drawings and check the assembled stack and RF keepout in CAD before routing. |
| Cell and charger | Put the receiver coil toward the outer lid and characterize it with a matched transmitter. Use keyed rails, a positive stop and a retention feature to seat the detachable pack repeatably. Keep USB-C on the pack. Choose the protected cell after measuring current in USB-independent operating modes and checking physical clearance. | Verify full seating and orientation on a fixture, then log charging alignment, temperature, termination and misalignment behavior before any on-wrist charging trial. |
| Research options | Use pulse and motion as the first release. Temperature and battery telemetry come after bench bring-up. Evaluate stationary SpO₂ separately against a reference using the existing optics. ECG and EDA require separate quotes, access to test equipment and electrical review. Raman remains a separate faculty-supervised bench study. | Record each channel as simulated, bench-measured or pending in the demo and evidence. |

## Design in this order

1. **Record the parts you can actually use.** Confirm lab-loan stock and lead times. Record the exact board and breakout revision, pinout, voltage, dimensions, cable exit and connector envelope. Use the existing ESP32C3, MAX30102 and MPU6050 bench profile to de-risk the sensors.
2. **Prove the signals before shrinking the package.** On USB, log raw infrared readings and motion. Capture three stationary pulse comparisons, three manually counted walking trials, and one contact-removal trial. Record signed and absolute errors and usable coverage. Fix wiring, optical contact or signal-quality issues before drawing a custom board.
3. **Print an unpowered fit mockup.** Compare the existing flat and curved bases, verify the optical gasket and both strap attachment points, and cycle the empty charging sleeve on its rail. Use measured component envelopes and cable clearances to update the CAD. The artwork and earlier print files illustrate the concept. The spring-bar hardware and the enclosure still need a matched physical fit.
4. **Close the power and mechanical design together.** Profile off-wrist, idle, active and sync current. Use measured average draw and desired runtime to size the cell, then recheck case thickness. Review coil clearance, antenna keepout and battery protection together. Treat the existing cell and coil dimensions as fit placeholders.
5. **Review and release a single board.** Obtain the schematic, routed PCB, assembly and mechanical drawings, and electrical and PCB rule-check results. Review sensor rails, pin assignments and protection with the lab. Get an itemized delivered quote and FIC permission. Order one assembled first article after the review and fit checks pass.
6. **Verify and document the prototype.** Run signal, reconnect, charging and temperature tests against the agreed setup. Save the firmware version, wiring, receipts and test evidence. Use the January 15 review for the fit mockup and available bench data, and the April 15 review for the integrated demo and results.

## Budget and release limits

The approved cap is **₹43,500**, allocated as ₹23,500 for wearable and acquisition, ₹12,000 for the compact optical head, and ₹8,000 for lab time and materials. Proposed equipment purchases and purchases of individual items above ₹10,000 require prior FIC permission. Keep receipts and inventory references. Use the [procurement log](Procurement.csv) to check commitments before agreeing to any custom PCB or charger quote.

- [Detailed board design](../hardware/rev-a/PCB-DESIGN.md)
- [Print and fit checks](../bench/cad/efficiency-fit/VALIDATION.md)
- [Test log](Test-log.csv)
