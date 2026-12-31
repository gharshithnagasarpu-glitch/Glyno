#ifndef BHARATI_CHARGE_HAPTIC_H
#define BHARATI_CHARGE_HAPTIC_H

#include <stdbool.h>
#include <stdint.h>

enum bharati_charge_observation {
    BHARATI_CHARGE_UNKNOWN,
    BHARATI_CHARGE_NO_INPUT,
    BHARATI_CHARGE_INACTIVE,
    BHARATI_CHARGE_ACTIVE
};

struct bharati_charge_haptic {
    enum bharati_charge_observation observation;
    uint32_t since_ms;
    uint32_t previous_poll_ms;
    bool armed;
};

struct bharati_charger_sample {
    bool valid;
    bool charging_inhibited;
    uint8_t stat0;
    uint8_t ichg_ctrl;
};

/* Start with a zero-initialized state. Call every 50 ms, including on read
 * failure. Returns a DRV2605L effect ID once per confirmed docking, or zero. */
uint8_t bharati_charge_haptic_update(struct bharati_charge_haptic *state,
                                    uint32_t now_ms,
                                    struct bharati_charger_sample sample);

struct bharati_haptic_bus {
    void *context;
    bool (*read)(void *context, uint8_t reg, uint8_t *value);
    bool (*write)(void *context, uint8_t reg, uint8_t value);
};

/* Call under the haptic driver's lock, with the motor configured and awake. */
bool bharati_charge_haptic_play(struct bharati_haptic_bus bus, uint8_t effect);

#endif
