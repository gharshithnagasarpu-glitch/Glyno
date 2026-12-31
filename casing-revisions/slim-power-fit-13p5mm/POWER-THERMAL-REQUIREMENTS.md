# BHARATI power and thermal requirements

The 50 × 31 × 13.5 mm casing is an **unpowered fit prototype**. It has a provisional battery envelope, a protection electronics bay and an outward-facing thermal interface. Recheck the stack with the actual protected pack, wiring and insulation. Validate the heat path and clearances on the bench before considering powered wear.

## Electrical protection

- Select a protected single-cell pack with supplier documentation for the exact cell or pack and obtain its IEC 62133-2 test evidence where applicable. Use hardware that disconnects the battery under a load short circuit, excessive charge or discharge current, overcharge or deep discharge. Verify that the protector thresholds, switching devices and fault energy suit the cell and wiring. A cell protector cannot interrupt a short inside the cell.
- Include a hardware current limit and fault cutoff on the electronics supply, coordinated with the primary pack protector. If the charger has an external input, protect that input independently. A reset or crashed microcontroller must leave hardware protection active.
- Use a charger that independently enforces the selected cell’s charge limits. Place a dedicated charger thermistor against the cell as its supplier specifies. Verify that invalid thermistor readings inhibit charging. Keep charging off the wrist for the first powered revision. Review the detachable pack as a separate battery-powered subsystem before integrating it.
- Route and secure wires away from the seam, pin seats and fasteners. Insulate the cell and exposed conductors, provide strain relief, and check the maximum stack and cell expansion allowances. Keep metal hardware electrically isolated from the power circuitry.

## Heat control

- Start by reducing power dissipation in the charger, radio and LEDs. Evaluate passive heat spreading toward the outward-facing shell. Keep the wrist side and battery out of the primary heat path. Confirm the spreader material and thermal path using measured hot spots before committing to production geometry.
- Measure the cell, charger and skin-contact surface independently. Design a hardware thermal cutoff for sustained overheating that still operates if firmware hangs. Firmware may reduce load and report a fault earlier.
- Set charging thresholds from the selected cell’s datasheet and surface-temperature limits from a documented safety review. IEC 63203-406-1 provides a method for measuring wrist-contact surface temperature. Use an instrumented fixture with the strap fitted and test normal operation, highest expected load and ambient temperature, covered operation, and off-wrist charging.

## Release checks

A qualified electronics reviewer should approve the schematic, layout and mechanical stack. Use a current-limited supply or battery emulator to exercise output shorts, overload, disconnected or shorted temperature sensing, stalled firmware, and recovery. Record peak current, cutoff behavior and temperatures. Have a qualified lab handle any live-cell abuse testing. Review sweat ingress, insulation, strap retention and enclosure integrity before any powered wear test. If ECG or EDA electrodes are fitted, include a separate review of patient-contact current and charging interlocks.

References  
[TI single-cell hardware protection example](https://www.ti.com/product/BQ2970)  
[TI charger with battery thermistor monitoring](https://www.ti.com/product/BQ25180)  
[IEC portable lithium cell and battery safety](https://webstore.iec.ch/en/publication/70017)  
[IEC wrist-worn contact-temperature test method](https://webstore.iec.ch/en/publication/62634)
