#pragma once
#include <Wire.h>
#include <math.h>
#include "Telemetry.h"

#if BHARATI_BAROMETER
#include <Adafruit_BMP3XX.h>
#endif

class ExtraSensors {
 public:
  void begin() {
#if BHARATI_BAROMETER
    pressureReady = barometer.begin_I2C(0x77, &Wire) ||
                    barometer.begin_I2C(0x76, &Wire);
#endif
  }

  // Called at the telemetry rate. Failed reads leave the field unavailable.
  void sample(Reading& reading) {
    uint16_t raw;
    if (readWord(0x48, 0x0F, raw) && (raw & 0x0fff) == 0x0117 &&
        readWord(0x48, 0x00, raw)) {
      const int32_t signedRaw = raw <= INT16_MAX ? raw : int32_t(raw) - 65536;
      reading.wristCentiC = int16_t(lroundf(signedRaw * (100.0f / 128.0f)));
    }
    if (readWord(0x36, 0x04, raw)) {
      const uint32_t permille = (uint32_t(raw) * 10 + 128) / 256;
      reading.batteryPermille = uint16_t(permille > 1000 ? 1000 : permille);
    }
#if BHARATI_BAROMETER
    if (pressureReady && barometer.performReading() &&
        barometer.pressure >= 30000 && barometer.pressure <= 125000) {
      reading.pressureDeciHpa = uint16_t(lroundf(barometer.pressure / 10));
    }
#endif
  }

 private:
#if BHARATI_BAROMETER
  Adafruit_BMP3XX barometer;
  bool pressureReady = false;
#endif

  static bool readWord(uint8_t address, uint8_t reg, uint16_t& value) {
    Wire.beginTransmission(address);
    Wire.write(reg);
    if (Wire.endTransmission(false) != 0 || Wire.requestFrom(address, uint8_t(2)) != 2) {
      return false;
    }
    const uint16_t high = uint8_t(Wire.read());
    value = (high << 8) | uint8_t(Wire.read());
    return true;
  }
};
