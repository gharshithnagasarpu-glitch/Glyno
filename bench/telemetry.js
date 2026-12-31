'use strict';

const SERVICE_ID = '915a0040-7af7-43a5-a619-c85ba9b15d00';
const DATA_ID = '915a0041-7af7-43a5-a619-c85ba9b15d00';

const SYNC_ID = '915a0042-7af7-43a5-a619-c85ba9b15d00';
const pulseMessages = ['', 'Idle', 'Workout', 'Off wrist', 'Reading unavailable · check strap fit or hold still'];

function decodePacket(view) {
  const legacy = view.byteLength === 14 && view.getUint8(0) === 1;
  const adaptive = view.byteLength === 20 && view.getUint8(0) === 3;
  const extended = adaptive || (view.byteLength === 20 && view.getUint8(0) === 2);
  if (!legacy && !extended) {
    throw new Error('Unsupported telemetry packet.');
  }
  const flags = view.getUint8(1);
  const steps = view.getUint32(6, true);
  const accelerationMg = view.getUint16(10, true);
  const wrist = extended ? view.getInt16(14, true) : -32768;
  const battery = extended ? view.getUint16(16, true) : 65535;
  const pressure = extended ? view.getUint16(18, true) : 65535;
  return {
    wristC: wrist === -32768 ? null : wrist / 100,
    batteryPercent: battery <= 1000 ? battery / 10 : null,
    pressureHpa: pressure >= 3000 && pressure <= 12500 ? pressure / 10 : null,
    simulated: Boolean(flags & 1),
    moving: Boolean(flags & 2),
    uptimeMs: view.getUint32(2, true),
    steps: steps === 0xffffffff ? null : steps,
    accelerationMg: accelerationMg === 0xffff ? null : accelerationMg,
    pulse: view.getUint8(12),
    pulseState: adaptive ? view.getUint8(13) : 0,
    history: adaptive && Boolean(flags & 4),
    charging: adaptive && (flags & 8) ? Boolean(flags & 16) : null,
    chargeFull: adaptive && Boolean(flags & 8) && Boolean(flags & 32),
    chargePaused: adaptive && Boolean(flags & 8) && Boolean(flags & 64)
  };
}

function batteryReading(sample) {
  const state = sample.chargePaused ? 'paused' : sample.charging ? 'charging'
    : sample.chargeFull ? 'full' : 'idle';
  const level = state === 'full' ? '100%'
    : sample.batteryPercent === null ? '—'
    : (state === 'charging' || state === 'paused'
        ? Math.min(99, Math.round(sample.batteryPercent))
        : Math.round(sample.batteryPercent)) + '%';
  const status = {
    paused: 'Charging paused', charging: 'Charging', full: 'Fully charged',
    idle: sample.batteryPercent === null ? 'Battery level unavailable' : 'Estimated battery level'
  }[state];
  return { level, status, state };
}

if (typeof module !== 'undefined') module.exports = { decodePacket, batteryReading };

if (typeof document !== 'undefined' && document.getElementById('pair-dialog')) {
  const get = id => document.getElementById(id);
  const status = get('status');
  const connect = get('connect');
  const mock = get('mock');
  const disconnect = get('disconnect');
  const pair = get('pair');
  const dialog = get('pair-dialog');
  const record = get('record');
  const download = get('export');
  const recordStatus = get('record-status');
  const samples = [];
  const maxSamples = 3600;
  let recording = false;

  function setRecording(active) {
    recording = active;
    record.setAttribute('aria-pressed', String(active));
    record.textContent = active ? 'Stop recording' : 'Start recording';
    record.disabled = samples.length >= maxSamples;
    recordStatus.textContent = samples.length >= maxSamples
      ? 'Recording limit reached. Download the CSV.'
      : `${samples.length.toLocaleString()} samples recorded${active ? ' · Recording' : ''}.`;
  }

  record.addEventListener('click', () => setRecording(!recording));
  download.addEventListener('click', () => {
    const header = 'received_utc,source,simulated,uptime_ms,steps,moving,pulse_bpm,acceleration_mg,wrist_c,battery_percent,pressure_hpa,pulse_state,history,charging';
    const csv = [header, ...samples.map(row => row.join(','))].join('\r\n');
    const url = URL.createObjectURL(new Blob([csv], {type:'text/csv;charset=utf-8'}));
    const link = document.createElement('a');
    link.href = url;
    link.download = 'bharati-session.csv';
    document.body.append(link);
    link.click();
    link.remove();
    setTimeout(() => URL.revokeObjectURL(url), 1000);
  });

  pair.addEventListener('click', () => {
    get('pair-help').textContent = navigator.bluetooth
      ? 'Turn on your band and keep it nearby, or try a simulated connection.'
      : 'This browser does not support the Bluetooth picker. You can still try a simulated connection.';
    dialog.showModal();
  });
  get('pair-demo').addEventListener('click', () => {
    dialog.close();
    mock.click();
  });
  const readings = ['pulse', 'steps', 'motion', 'acceleration', 'uptime', 'wrist', 'battery', 'pressure'];
  let device;
  let characteristic;
  let timer;
  let lastReading;

  function updateBattery(sample) {
    const reading = sample ? batteryReading(sample) : null;
    get('battery').textContent = reading?.level ?? '—';
    get('battery-status').textContent = reading?.status ?? 'Waiting for band';
    get('battery-status').dataset.chargeState = reading?.state ?? 'idle';
  }

  function display(view, source) {
    const sample = decodePacket(view);
    const received = Date.now();
    if (recording || sample.history) {
      if (samples.length < maxSamples) samples.push([new Date(received).toISOString(), source,
        sample.simulated, sample.uptimeMs, sample.steps,
        sample.accelerationMg === null ? null : sample.moving, sample.pulse || null,
        sample.accelerationMg, sample.wristC, sample.batteryPercent, sample.pressureHpa,
        sample.pulseState, sample.history, sample.charging]);
      download.disabled = samples.length === 0;
      setRecording(recording && samples.length < maxSamples);
    }
    if (sample.history) return;
    get('source').textContent = source + (sample.simulated ? ' · Simulated readings' : ' · Sensor readings');
    get('pulse').textContent = sample.pulse ? sample.pulse + ' bpm' : pulseMessages[sample.pulseState] || 'Reading unavailable';
    get('steps').textContent = sample.steps?.toLocaleString() ?? '—';
    get('motion').textContent = sample.accelerationMg === null ? '—' : sample.moving ? 'Moving' : 'Still';
    get('acceleration').textContent = sample.accelerationMg === null ? '—' : (sample.accelerationMg / 1000).toFixed(3) + ' g';
    get('wrist').textContent = sample.wristC === null ? '—' : sample.wristC.toFixed(1) + ' °C';
    updateBattery(sample);
    get('pressure').textContent = sample.pressureHpa === null ? '—' : sample.pressureHpa.toFixed(1) + ' hPa';
    get('uptime').textContent = Math.floor(sample.uptimeMs / 1000) + ' s';
    lastReading = received;
  }

  function receive(event) {
    try {
      display(event.target.value, 'Bluetooth');
      status.textContent = 'Receiving Bluetooth data. Idle updates arrive about every 30 seconds.';
    } catch (error) {
      status.textContent = error.message;
    }
  }

  function stop(message) {
    clearInterval(timer);
    characteristic?.removeEventListener('characteristicvaluechanged', receive);
    device?.removeEventListener('gattserverdisconnected', lost);
    if (device?.gatt.connected) device.gatt.disconnect();
    device = undefined;
    characteristic = undefined;
    lastReading = undefined;
    for (const id of readings) get(id).textContent = '—';
    updateBattery(null);
    get('source').textContent = 'No active source';
    mock.disabled = false;
    connect.disabled = !navigator.bluetooth;
    pair.disabled = false;
    disconnect.disabled = true;
    status.textContent = message;
  }

  function lost() { stop('Band disconnected. Reconnect to retrieve buffered summaries.'); }

  connect.addEventListener('click', async () => {
    dialog.close();
    stop('Choose your band in the Bluetooth picker.');
    connect.disabled = mock.disabled = pair.disabled = true;
    try {
      device = await navigator.bluetooth.requestDevice({ filters: [{ services: [SERVICE_ID] }] });
      const server = await device.gatt.connect();
      const service = await server.getPrimaryService(SERVICE_ID);
      characteristic = await service.getCharacteristic(DATA_ID);
      characteristic.addEventListener('characteristicvaluechanged', receive);
      await characteristic.startNotifications();
      let sync;
      try {
        sync = await service.getCharacteristic(SYNC_ID);
      } catch (error) {
        if (error.name !== 'NotFoundError') throw error;
      }
      if (sync) await sync.writeValueWithResponse(Uint8Array.of(1));
      device.addEventListener('gattserverdisconnected', lost);
      if (!device.gatt.connected) throw new Error('Band disconnected during setup.');
      disconnect.disabled = false;
      lastReading = Date.now();
      status.textContent = 'Connected. Waiting for a packet.';
    } catch (error) {
      stop('Bluetooth connection ended. ' + error.message);
    }
  });

  mock.addEventListener('click', () => {
    stop('Running the local packet simulator.');
    disconnect.disabled = false;
    const start = Date.now();
    function tick() {
      const ms = Date.now() - start;
      const second = Math.floor(ms / 1000);
      const phase = second % 20;
      const moving = phase >= 10;
      const frame = new DataView(new ArrayBuffer(20));
      const full = second >= 8;
      frame.setUint8(0, 3);
      frame.setUint8(1, 1 | (moving ? 2 : 0) | 8 | (full ? 32 : 16));
      frame.setUint32(2, ms, true);
      frame.setUint32(6, 2 * (10 * Math.floor(second / 20) + Math.max(0, phase - 10)), true);
      frame.setUint16(10, moving ? 1200 + second % 6 * 40 : 1000, true);
      frame.setUint8(12, (moving ? 88 : 70) + second % 7);
      frame.setInt16(14, 3270 + second % 31, true);
      frame.setUint16(16, full ? 1000 : 720 + second * 35, true);
      frame.setUint16(18, 9560 + second % 11, true);
      display(frame, 'Local simulator');
    }
    tick();
    timer = setInterval(tick, 1000);
  });

  disconnect.addEventListener('click', () => {
    if (recording) setRecording(false);
    stop('Session ended.');
  });
  setInterval(() => {
    if (device?.gatt.connected && lastReading && Date.now() - lastReading > 40000) {
      status.textContent = 'Bluetooth connected. Readings are stale.';
      for (const id of readings) get(id).textContent = '—';
      updateBattery(null);
    }
  }, 1000);
  stop(navigator.bluetooth ? 'Choose a data source.' : 'Bluetooth is unavailable here. The local simulator is ready.');
}
