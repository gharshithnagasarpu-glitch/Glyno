#pragma once
#include <Wire.h>
#include <MAX30105.h>
#include <heartRate.h>
#include <math.h>
#include "Telemetry.h"

class Sensors {
 public:
  void begin() {
    Wire.begin(); // Uses the selected Arduino board's SDA/SCL defaults.
    Wire.setClock(100000);
    uint8_t identity;
    motionReady = readRegisters(0x75, &identity, 1) && identity == 0x68 &&
                  writeRegister(0x6B, 1) && writeRegister(0x1A, 3) &&
                  writeRegister(0x1B, 0) && writeRegister(0x1C, 0);
    pulseReady = optical.begin(Wire, I2C_SPEED_STANDARD);
    if (pulseReady) {
      optical.setup(contactCurrent, 1, 2, 100, 411, 4096);
      optical.setPulseAmplitudeRed(0);
    }
    Serial.printf("MPU6050: %s; MAX30102: %s\n",
                  motionReady ? "ready" : "missing", pulseReady ? "ready" : "missing");
  }

  void poll(uint32_t now) {
    if (motionReady && now - lastMotionPoll >= 20) {
      lastMotionPoll = now;
      readMotion(now);
    }
    if (pulseReady) {
      if (opticalAsleep) {
        if (now - sleptAt < 4000) return;
        optical.wakeUp();
        optical.clearFIFO();
        opticalAsleep = false;
      }
      optical.check();
      unsigned pending = optical.available();
      while (optical.available()) {
        const uint32_t ir = optical.getFIFOIR();
        optical.nextSample();
        // Reconstruct approximate sample times when a FIFO read returns more than one.
        const uint32_t sampleMs = now - 10 * (--pending);
#if BHARATI_LOG_RAW_IR
        Serial.printf("RAW_IR,%lu,%lu\n", static_cast<unsigned long>(sampleMs),
                      static_cast<unsigned long>(ir));
#endif
        readPulse(ir, sampleMs);
        if (opticalAsleep) break;
      }
    }
  }

  Reading reading(uint32_t now) const {
    const bool motionValid = motionSeen && now - lastMotion <= 250;
    const bool pulseValid = pulseSeen && now - lastPulse <= 250 &&
                            bpm && now - lastBeat <= 2000;
    return {now, motionValid ? steps : UINT32_MAX,
            motionValid ? acceleration : UINT16_MAX,
            uint8_t(pulseValid ? bpm : 0),
            motionValid && now - lastMovement < 400, false, INT16_MIN, UINT16_MAX, UINT16_MAX,
            !pulseReady ? PulseState::Unknown : !contact ? PulseState::OffWrist :
            !pulseValid ? PulseState::PoorSignal : workout ? PulseState::Workout : PulseState::Idle, false, false};
  }

 private:
  static constexpr uint8_t address = 0x68; // Set to 0x69 if AD0 is high.
  static constexpr uint32_t contactThreshold = 30000; // Tune to the module and enclosure.
  static constexpr uint8_t contactCurrent = 0x1f;
  static constexpr uint8_t idleCurrent = 0x18;
  static constexpr uint8_t workoutCurrent = 0x28;
  MAX30105 optical;
  bool contact = false, workout = false, opticalAsleep = false;
  uint8_t lowContactSamples = 0, highContactSamples = 0;
  uint32_t sleptAt = 0;
  uint8_t activeCurrent = contactCurrent;
  bool motionReady = false, pulseReady = false;
  bool motionSeen = false, pulseSeen = false;
  bool stepArmed = true, beatSeen = false;
  uint32_t lastMotionPoll = 0, lastMotion = 0, lastMovement = 0;
  uint32_t lastStep = 0, steps = 0, lastPulse = 0, lastBeat = 0;
  uint16_t acceleration = 0;
  float gravity = 1.0f;
  uint8_t bpm = 0;

  static bool writeRegister(uint8_t reg, uint8_t value) {
    Wire.beginTransmission(address);
    Wire.write(reg);
    Wire.write(value);
    return Wire.endTransmission() == 0;
  }

  static bool readRegisters(uint8_t reg, uint8_t* data, uint8_t count) {
    Wire.beginTransmission(address);
    Wire.write(reg);
    if (Wire.endTransmission(false) != 0) return false;
    if (Wire.requestFrom(address, count) != count) return false;
    for (uint8_t i = 0; i < count; i++) data[i] = uint8_t(Wire.read());
    return true;
  }

  static int16_t signedWord(const uint8_t* data) {
    const uint16_t raw = (uint16_t(data[0]) << 8) | data[1];
    return int16_t(raw <= INT16_MAX ? int32_t(raw) : int32_t(raw) - 65536);
  }

  void readMotion(uint32_t now) {
    uint8_t raw[14];
    if (!readRegisters(0x3B, raw, sizeof(raw))) return;
    const float x = signedWord(raw) / 16384.0f;
    const float y = signedWord(raw + 2) / 16384.0f;
    const float z = signedWord(raw + 4) / 16384.0f;
    const float gx = signedWord(raw + 8) / 131.0f;
    const float gy = signedWord(raw + 10) / 131.0f;
    const float gz = signedWord(raw + 12) / 131.0f;
    const float magnitude = sqrtf(x*x + y*y + z*z);
    if (!motionSeen) {
      gravity = magnitude;
      lastMovement = now - 8000;
    }
    gravity += 0.04f * (magnitude - gravity);
    const float dynamic = magnitude - gravity;
    if (fabsf(dynamic) > 0.12f || gx*gx + gy*gy + gz*gz > 625.0f) lastMovement = now;
    if (dynamic < 0.06f) stepArmed = true;
    if (dynamic > 0.20f && stepArmed) {
      stepArmed = false;
      if (now - lastStep >= 300 && steps < UINT32_MAX - 1) {
        steps++;
        lastStep = now;
      }
    }
    acceleration = uint16_t(lroundf(magnitude * 1000.0f));
    lastMotion = now;
    motionSeen = true;
  }

  void setCurrent(uint8_t current) {
    if (activeCurrent == current) return;
    activeCurrent = current;
    optical.setPulseAmplitudeIR(current);
    // Keep the unused red emitter off in pulse-only mode.
    optical.setPulseAmplitudeRed(0);
    bpm = 0;
    beatSeen = false;
  }

  void readPulse(uint32_t ir, uint32_t now) {
    const uint32_t threshold = contact
        ? contactThreshold * activeCurrent / contactCurrent * 3 / 4
        : contactThreshold;
    if (ir < threshold) {
      highContactSamples = 0;
      bpm = 0;
      beatSeen = false;
      if (++lowContactSamples >= 20) {
        lowContactSamples = 0;
        contact = false;
        workout = false;
        setCurrent(contactCurrent);
        optical.shutDown();
        opticalAsleep = true;
        sleptAt = now;
      }
      return;
    }
    lowContactSamples = 0;
    if (!contact) {
      if (++highContactSamples < 10) return;
      highContactSamples = 0;
      contact = true;
    }
    workout = motionSeen && now - lastMovement < 8000;
    setCurrent(workout ? workoutCurrent : idleCurrent);
    lastPulse = now;
    pulseSeen = true;
    const bool beat = checkForBeat(int32_t(ir));
    if (ir >= 260000 || (workout && acceleration > 1450)) {
      bpm = 0;
      beatSeen = false;
      return;
    }
    if (!beat) return;
    const uint32_t interval = now - lastBeat;
    if (beatSeen && interval < 300) return;
    bpm = beatSeen && interval <= 1500 ? uint8_t((60000 + interval/2) / interval) : 0;
    lastBeat = now;
    beatSeen = true;
  }
};
