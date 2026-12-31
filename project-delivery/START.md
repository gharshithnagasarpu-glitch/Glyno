# BHARATI build handoff

Use this folder for the January 15 and April 15 reviews. The bench simulator evidence is synthetic. Add hardware and laboratory evidence as those checks are completed.

Start with the [design plan](Design-plan.md) for the enclosure, sensor layout, charging interfaces and board release gates.

## Owners and loan requests

Gharshith is the proposed budget coordinator. At the first team check-in, record the confirmed budget owner and assign named owners for firmware and electronics, enclosure and strap, and Raman. For each owner, record a result, blocker and next test weekly.

Send this request to the electronics lab contact once identified.

> We are starting the approved BHARATI wearable project. Could the lab lend one BLE-capable ESP32 development board, breadboard, multimeter, USB data cable, jumpers, MAX30102, MPU6050 or a pulse reference device? Please share the exact module revisions, checkout process and earliest available slot.

Send this request to the Raman faculty contact once identified.

> Could we book a supervised feasibility session on the reference Raman instrument for sealed prepared liquid samples? Please confirm compatible containers, permitted sample materials, training and supervision, booking rate, and the excitation, filters and detector hardware that could be loaned. We will confirm the experimental procedure with the lab before scheduling sample runs.

## January 15 handoff

1. Record loan stock, request permission using [the first purchase draft](First-purchase-request.md), then log approvals and costs in [Procurement.csv](Procurement.csv). Keep original receipts and attach their reference IDs. Recalculate committed and paid totals separately, counting each purchase once against the ₹43,500 cap. Allocation is ₹23,500 wearable and acquisition, ₹12,000 compact optical head, and ₹8,000 lab and materials.
2. Follow the [bench guide](../bench/README.md). Record board revision, module markings, supply and logic voltage, SDA/SCL, I²C address, Arduino core and library versions, sketch hash and settings. Flash simulation first, then bring up motion and optical channels on USB one at a time. Get a teammate who did not assemble it to reproduce the run.
3. Use [Bench-trials.csv](Bench-trials.csv) for three stationary pulse comparisons using matched recording windows, three manually counted walking trials, and one contact-removal trial. Enter signed and absolute error for every usable pair. Leave missing measurements blank and record the reason. Save the original serial trace and any reference evidence under a dated run folder.
4. Use the [fit guide](../bench/cad/efficiency-fit/VALIDATION.md) to print the unpowered draft. Measure the modules, then check optical-window alignment, connector clearance, strap seating and fasteners. Photograph the fit and log required CAD changes.
5. Bring a short video, the fitted enclosure, pulse and motion outputs, and a brief Raman status to the review. Update [Test-log.csv](Test-log.csv) with evidence after each run.

## February through April

- Build around measured parts. Request a single-board assembly quote and release it only after repeatable USB results, fit review, schematic and layout review, written approval and a budget check. Record charger alignment, charge termination and temperatures on the bench.
- Follow the [Raman research plan](../hardware/rev-a/RAMAN-RESEARCH-PLAN.md) with the faculty lab. Use the reference instrument first. Lock calibration and signal rejection before evaluating the blinded batch and retain rejected scans in the coverage denominator. Start compact-head work only with confirmed loan optics and repeatable reference results.
- Evaluate stationary optical measurements with a reference. Keep ECG and skin-conductance electronics separately quoted pending core build results and budget review.
- Freeze the demo April 1–7 and rehearse twice. Keep the labeled simulator and a recording of a verified hardware run available. For April 15, submit the versioned firmware, wiring, parts list, inventory and expense log, and a one-page results sheet covering completed pulse, walking, charging and Raman checks.
