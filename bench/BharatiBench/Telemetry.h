#pragma once
#include <stdint.h>

constexpr char SERVICE_ID[] = "915a0040-7af7-43a5-a619-c85ba9b15d00";
constexpr char DATA_ID[] = "915a0041-7af7-43a5-a619-c85ba9b15d00";
constexpr char SYNC_ID[] = "915a0042-7af7-43a5-a619-c85ba9b15d00";

enum class PulseState : uint8_t { Unknown, Idle, Workout, OffWrist, PoorSignal };

constexpr unsigned PACKET_BYTES = 20;

struct Reading {
  uint32_t uptimeMs;
  uint32_t steps;
  uint16_t accelerationMg;
  uint8_t pulseBpm;
  bool moving;
  bool simulated;
  int16_t wristCentiC;
  uint16_t batteryPermille;
  uint16_t pressureDeciHpa;
  PulseState pulseState;
  bool chargeStatusKnown;
  bool charging;
};

inline void encode(const Reading& reading, uint8_t (&out)[PACKET_BYTES], bool history = false) {
  out[0] = 3;
  out[1] = (reading.simulated ? 1 : 0) | (reading.moving ? 2 : 0) | (history ? 4 : 0) |
           (reading.chargeStatusKnown ? 8 : 0) | (reading.charging ? 16 : 0);
  for (unsigned i = 0; i < 4; i++) {
    out[2 + i] = uint8_t(reading.uptimeMs >> (8 * i));
    out[6 + i] = uint8_t(reading.steps >> (8 * i));
  }
  out[10] = uint8_t(reading.accelerationMg);
  out[11] = uint8_t(reading.accelerationMg >> 8);
  out[12] = reading.pulseBpm;
  out[13] = uint8_t(reading.pulseState);
  const uint16_t extras[] = {uint16_t(reading.wristCentiC),
                            reading.batteryPermille, reading.pressureDeciHpa};
  for (unsigned i = 0; i < 3; i++) {
    out[14 + 2 * i] = uint8_t(extras[i]);
    out[15 + 2 * i] = uint8_t(extras[i] >> 8);
  }
}

inline Reading demoReading(uint32_t ms) {
  const uint32_t second = ms / 1000;
  const bool moving = second % 20 >= 10;
  const uint32_t steps = 2 * ((second / 20) * 10 +
                             (moving ? second % 20 - 10 : 0));
  return {ms, steps, uint16_t(moving ? 1200 + second % 6 * 40 : 1000),
          uint8_t((moving ? 88 : 70) + second % 7), moving, true,
          int16_t(3270 + second % 31), uint16_t(820 - (second / 30) % 120),
          uint16_t(9560 + second % 11), moving ? PulseState::Workout : PulseState::Idle, false, false};
}
