(() => {
  const story = document.querySelector('.product-story');
  const stage = story.querySelector('.assembly-stage');
  const view = story.querySelector('.assembly-view');
  const whole = view.querySelector('.assembly-complete');
  const layers = [...view.querySelectorAll('.assembly-layer')];
  const notes = [...story.querySelectorAll('article')];
  const compact = matchMedia('(prefers-reduced-motion: reduce), (max-height: 440px)');
  const nav = document.querySelector('.topbar');
  const clamp = x => Math.max(0, Math.min(1, x));
  const ease = x => x * x * (3 - 2 * x);
  let frame = 0;

  let model, loading = false, visible = false, progress, lastTick;
  function loadModel() {
    if (model || loading || !visible || compact.matches || location.protocol === 'file:') return;
    loading = true;
    import('./assets/turntable/band.js?v=trackside1').then(({makeBand}) => {
      if (compact.matches) { loading = false; return; }
      model = makeBand(view);
      model.canvas.addEventListener('webglcontextlost', () => {
        model.canvas.remove();
        model = null;
        story.classList.remove('has-turntable');
        layout();
      });
      story.classList.add('has-turntable');
      layout();
    }).catch(() => { /* The illustrated teardown remains available without WebGL. */ });
  }
  function render(now = performance.now()) {
    frame = 0;
    if (compact.matches || !visible) return;
    const top = nav.offsetHeight;
    const travel = Math.max(1, story.offsetHeight - stage.offsetHeight);
    const target = clamp((top - story.getBoundingClientRect().top) / travel);
    const elapsed = Math.min(60, Math.max(1, now - (lastTick ?? now - 16)));
    lastTick = now;
    progress = progress == null ? target : progress + (target - progress) * (1 - Math.exp(-elapsed / 85));
    if (Math.abs(target - progress) < .00015) progress = target;

    const blend = ease(clamp((progress - .30) / .12));
    if (model) {
      model.canvas.style.opacity = 1 - blend;
      if (blend < 1) model.draw(progress);
    }
    whole.style.opacity = model ? 0 : 1 - blend;
    const active = progress < .33 ? 0 : Math.min(layers.length, 1 + Math.floor((progress-.33)/.095));
    notes.forEach((note,i) => { note.hidden = i !== active; });

    // Art-directed centres in the common 1024 × 1536 photographic master.
    const centres = [167,415,635,806,988,1162,1590];
    const offsets = [0];
    for (let i=1;i<layers.length;i++) {
      const gap = ease(clamp((progress - .33 - (i-1)*.087) / .15));
      offsets.push(offsets[i-1] + 20 + gap*(centres[i]-centres[i-1]-20));
    }
    const width = view.clientWidth, height = view.clientHeight;
    const strapHalfHeight = 297;
    const chargerHalfHeight = 145;
    const frameHeight = offsets.at(-1) + strapHalfHeight + chargerHalfHeight;
    const scale = Math.min(width*.78/890, height*.94/frameHeight);
    const mid = (offsets.at(-1) + strapHalfHeight - chargerHalfHeight)/2;
    layers.forEach((layer,i) => {
      layer.style.zIndex = layers.length-i;
      layer.style.opacity = blend;
      layer.style.transform = 'translate(-50%,-50%) translateY('+((offsets[i]-mid)*scale)+'px) scale('+scale+')';
    });
    if (progress !== target) schedule();
  }
  function schedule() { if (!frame) frame = requestAnimationFrame(render); }
  function layout() {
    story.classList.toggle('assembly-ready', !compact.matches);
    stage.style.setProperty('--nav-height', nav.offsetHeight + 'px');
    if (compact.matches) notes.forEach(note => { note.hidden = false; });
    if (model && !compact.matches) model.resize();
    loadModel();
    schedule();
  }
  new IntersectionObserver(([entry]) => {
    visible = entry.isIntersecting;
    if (visible) { progress = undefined; loadModel(); schedule(); }
  }, {rootMargin:'300px 0px'}).observe(story);
  new ResizeObserver(() => {
    if (model && !compact.matches) { model.resize(); schedule(); }
  }).observe(view);
  new ResizeObserver(layout).observe(nav);
  addEventListener('resize', layout);
  addEventListener('scroll', schedule, { passive: true });
  compact.addEventListener('change', layout);
  layout();

  const dialog = document.querySelector('#connection-dialog');
  const status = document.querySelector('#connection-status');
  const title = document.querySelector('#connection-title');
  const real = document.querySelector('#connect-real');
  const demo = document.querySelector('#connect-demo');
  const disconnect = document.querySelector('#disconnect-real');
  const batteryLevel = document.querySelector('#dashboard-battery-level');
  const batteryStatus = document.querySelector('#dashboard-battery-status');
  let timer;
  let chargeDemo;
  let batteryCharacteristic;
  let device;
  let attempt = 0;
  function showBattery(sample, prefix = '') {
    const reading = sample && batteryReading(sample);
    batteryLevel.textContent = reading?.level ?? '—';
    batteryStatus.textContent = reading ? prefix + reading.status : 'Band disconnected';
    batteryStatus.dataset.chargeState = reading?.state ?? 'idle';
  }
  function showLiveBattery(value) {
    try {
      const sample = decodePacket(value);
      if (!sample.history && !sample.simulated) showBattery(sample);
    } catch {
      // Ignore incompatible packets and wait for live battery data.
    }
  }
  function updateBattery(event) { showLiveBattery(event.target.value); }
  function clearChargeDemo() { clearTimeout(chargeDemo); }
  function state(kind, heading, message) {
    dialog.classList.toggle('pair-searching', kind === 'searching');
    dialog.classList.toggle('pair-success', kind === 'success');
    title.textContent = heading;
    status.textContent = message;
    real.disabled = demo.disabled = kind === 'searching';
  }
  document.querySelectorAll('[data-open-pair]').forEach(button => button.addEventListener('click', () => dialog.showModal()));
  document.querySelector('.pair-close').addEventListener('click', () => dialog.close());
  dialog.addEventListener('close', () => {
    clearTimeout(timer);
    attempt++;
    if (!device?.gatt?.connected) state('idle', 'Your next connection.', 'Choose a real band or preview the animation.');
  });
  demo.addEventListener('click', () => {
    if (device?.gatt?.connected) return;
    clearChargeDemo();
    state('searching', 'Finding your rhythm…', 'Animation preview · no hardware connection.');
    timer = setTimeout(() => {
      state('success', 'Hello, BHARATI.', 'Demo pairing complete · no device connected.');
      showBattery({batteryPercent: 72, charging: true}, 'Demo · ');
      chargeDemo = setTimeout(() => showBattery({batteryPercent: 100, chargeFull: true}, 'Demo · '), 4500);
    }, 2300);
  });
  real.addEventListener('click', async () => {
    if (!navigator.bluetooth) {
      state('idle', 'Bluetooth needs a compatible browser.', 'Try Chrome on Android or desktop, or preview the animation here.');
      return;
    }
    clearChargeDemo();
    showBattery(null);
    const current = ++attempt;
    state('searching', 'Looking for your band…', 'Select your compatible BHARATI prototype in the Bluetooth chooser.');
    let selected;
    try {
      selected = await navigator.bluetooth.requestDevice({ filters: [{ services: [SERVICE_ID] }] });
      if (current !== attempt) return;
      device = selected;
      const server = await selected.gatt.connect();
      const service = await server.getPrimaryService(SERVICE_ID);
      if (current !== attempt) { selected.gatt.disconnect(); return; }
      selected.addEventListener('gattserverdisconnected', () => {
        if (device !== selected) return;
        batteryCharacteristic?.removeEventListener('characteristicvaluechanged', updateBattery);
        batteryCharacteristic = undefined;
        showBattery(null);
        disconnect.hidden = true;
        real.hidden = demo.hidden = false;
        state('idle', 'Band disconnected.', 'Reconnect whenever you are ready.');
      }, { once: true });
      batteryStatus.textContent = 'Waiting for battery data';
      const characteristic = await service.getCharacteristic(DATA_ID);
      if (current !== attempt || !selected.gatt.connected) { selected.gatt.disconnect(); return; }
      batteryCharacteristic = characteristic;
      characteristic.addEventListener('characteristicvaluechanged', updateBattery);
      await characteristic.startNotifications();
      if (current !== attempt || !selected.gatt.connected) { selected.gatt.disconnect(); return; }
      if (characteristic.properties.read) {
        try {
          const value = await characteristic.readValue();
          if (current === attempt && selected.gatt.connected) showLiveBattery(value);
        } catch {
          // Some prototypes only deliver live notifications.
        }
      }
      if (current !== attempt || !selected.gatt.connected) { selected.gatt.disconnect(); return; }
      disconnect.hidden = false;
      real.hidden = demo.hidden = true;
      state('success', 'You’re connected.', 'Your band battery appears on the dashboard. Activity readings remain simulated.');
    } catch (error) {
      if (selected?.gatt?.connected) selected.gatt.disconnect();
      if (current === attempt) state('idle', 'Let’s try again.', error.name === 'NotFoundError' ? 'No band selected. You can retry or preview the animation.' : 'Connection could not be completed. Check that your prototype is powered on and advertising.');
    }
  });
  disconnect.addEventListener('click', () => device?.gatt?.disconnect());
})();
