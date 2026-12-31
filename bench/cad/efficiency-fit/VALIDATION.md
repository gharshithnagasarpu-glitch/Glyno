# BHARATI efficiency prototype

Use parts 01 and 03 together. This prototype uses the existing V2 housing envelope
to compare fit and validate charging-pack alignment. The [graphite band with charcoal strap](../previews/bharati-graphite-design.png) shows the current appearance concept.

1. **Print both bases.** Print 02 flat and 05 curved. On 05 the recess faces the
   wrist and the flat mounting face can go on the build plate. Print 06 in
   opaque soft TPU and check that it surrounds the sensor without covering it.
   Inspect the window, screw alignment and strap fit before adding electronics.
2. **Compare pulse readings.** Compare flat and curved bases with and without the
   gasket. Use the same wearer, reference chest strap, strap tension and
   durations at rest and walking. Record median absolute error, fraction of time
   with a usable reading, and comfort. Tune the contact threshold and drive
   settings using these comparisons.
3. **Test the slide-on pack.** Try seating the tall rail in its matching groove.
   With the pack fully seated, check the 1.2 mm printed bore with a smooth 0.8 mm
   removable test pin. Keep the pin captive for later wearable revisions. For
   this fit prototype, test on a fixture. Repeat seating with the coils installed
   and log watt-hours drawn from the pack, watt-hours delivered to the receiver,
   charge time and peak skin-side temperature. Confirm electrical charge status
   and repeat with deliberate misalignment on the bench.
4. **Profile battery drain.** Measure total current at the battery input on a
   bench setup with USB disconnected. Log off-wrist, idle worn, active worn and
   BLE sync separately. Compare identical use profiles. Use a meter/logger that
   can capture radio and LED bursts. Validate the estimate with a full discharge.
5. **Size the battery.** Weighted average current = sum of each mode's current
   multiplied by its fraction of use. Required rated capacity = runtime in hours
   × average current in mA ÷ usable fraction. For example, 72 h × 4 mA ÷ 0.80
   gives 360 mAh. Verify cell dimensions, protection and actual usable capacity.
6. **Verify reconnect.** Start a workout, disconnect for at least 90 seconds and
   reconnect. Export the CSV and look for three snapshots (depending on sample
   timing) marked as history with increasing board uptime. Live values should
   continue independently. Repeat while an idle snapshot is due.
7. **Keep the Raman study on the bench.** Use prepared samples, blanks and held-out
   controls with separate records. The fitness dashboard does not use those
   readings as wearable glucose or HbA1c measurements.

The exporter checks mesh validity, sleeve travel, and reversed orientation
interference. Physical tolerances, charging, runtime and performance require hardware testing.
