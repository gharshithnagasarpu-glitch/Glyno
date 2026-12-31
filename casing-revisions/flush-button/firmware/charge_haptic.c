#include "charge_haptic.h"

enum {
    VIN_POWER_GOOD = 1u << 0,
    THERMISTOR_OPEN = 1u << 7,
    HOST_CHARGE_DISABLED = 1u << 7,
    CHARGE_MODE_SHIFT = 5,
    CHARGE_MODE_MASK = 3,
    CONSTANT_CURRENT = 1,
    CONSTANT_VOLTAGE = 2,
    START_STABLE_MS = 250,
    UNDOCK_STABLE_MS = 1000,
    MAX_SAMPLE_GAP_MS = 150,
    CHARGE_START_EFFECT = 6,
    DRV_MODE = 0x01,
    DRV_WAVESEQ1 = 0x04,
    DRV_WAVESEQ2 = 0x05,
    DRV_GO = 0x0c,
    DRV_RESET_STANDBY_OR_EXTERNAL = 0xc7
};

static enum bharati_charge_observation observe_charger(
    struct bharati_charger_sample sample)
{
    if (!sample.valid) {
        return BHARATI_CHARGE_UNKNOWN;
    }
    if (!(sample.stat0 & VIN_POWER_GOOD)) {
        return BHARATI_CHARGE_NO_INPUT;
    }
    if (sample.charging_inhibited || (sample.stat0 & THERMISTOR_OPEN) ||
        (sample.ichg_ctrl & HOST_CHARGE_DISABLED)) {
        return BHARATI_CHARGE_INACTIVE;
    }

    uint8_t mode = (sample.stat0 >> CHARGE_MODE_SHIFT) & CHARGE_MODE_MASK;
    return (mode == CONSTANT_CURRENT || mode == CONSTANT_VOLTAGE)
        ? BHARATI_CHARGE_ACTIVE : BHARATI_CHARGE_INACTIVE;
}

uint8_t bharati_charge_haptic_update(struct bharati_charge_haptic *state,
                                    uint32_t now_ms,
                                    struct bharati_charger_sample sample)
{
    enum bharati_charge_observation observation = observe_charger(sample);
    if (state->observation != observation ||
        now_ms - state->previous_poll_ms > MAX_SAMPLE_GAP_MS) {
        state->observation = observation;
        state->since_ms = now_ms;
    }
    state->previous_poll_ms = now_ms;

    uint32_t stable_ms = now_ms - state->since_ms;
    if (observation == BHARATI_CHARGE_NO_INPUT &&
        stable_ms >= UNDOCK_STABLE_MS) {
        state->armed = true;
    }
    if (state->armed && observation == BHARATI_CHARGE_ACTIVE &&
        stable_ms >= START_STABLE_MS) {
        state->armed = false;
        return CHARGE_START_EFFECT;
    }
    return 0;
}

bool bharati_charge_haptic_play(struct bharati_haptic_bus bus, uint8_t effect)
{
    uint8_t mode;
    uint8_t go;
    if (effect != CHARGE_START_EFFECT ||
        !bus.read(bus.context, DRV_MODE, &mode) ||
        (mode & DRV_RESET_STANDBY_OR_EXTERNAL) ||
        !bus.read(bus.context, DRV_GO, &go) || (go & 1u)) {
        return false;
    }

    return bus.write(bus.context, DRV_WAVESEQ1, effect) &&
           bus.write(bus.context, DRV_WAVESEQ2, 0) &&
           bus.write(bus.context, DRV_GO, 1);
}
