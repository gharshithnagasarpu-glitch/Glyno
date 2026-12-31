(() => {
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
  const charts = [];
  let frame = null;

  function drawChart(chart) {
    const { canvas, values, color, minimumRange } = chart;
    const width = canvas.clientWidth;
    const height = canvas.clientHeight;
    if (!width || !height) return;
    const pixelRatio = Math.min(window.devicePixelRatio || 1, 2);
    const context = canvas.getContext('2d');
    canvas.width = Math.round(width * pixelRatio);
    canvas.height = Math.round(height * pixelRatio);
    context.setTransform(pixelRatio, 0, 0, pixelRatio, 0, 0);
    if (!values.length) return;
    const padding = 8;
    const low = Math.min(...values);
    const high = Math.max(...values);
    const spread = Math.max(high - low, minimumRange);
    const center = (high + low) / 2;
    const bottom = center - spread * 0.65;
    const range = spread * 1.3;
    const points = values.map((value, index) => ({
      x: padding + ((60 - values.length + index) / 59) * (width - padding * 2),
      y: height - padding - ((value - bottom) / range) * (height - padding * 2)
    }));

    if (canvas.id === 'pulse-chart') {
      context.strokeStyle = '#eef0f5';
      context.lineWidth = 1;
      for (const fraction of [0.25, 0.5, 0.75]) {
        context.beginPath();
        context.moveTo(0, height * fraction);
        context.lineTo(width, height * fraction);
        context.stroke();
      }
    }
    context.strokeStyle = color;
    context.lineWidth = 2.5;
    context.lineCap = 'round';
    context.lineJoin = 'round';
    context.beginPath();
    points.forEach((point, index) => {
      if (index === 0) context.moveTo(point.x, point.y);
      else context.lineTo(point.x, point.y);
    });
    context.stroke();

    const last = points.at(-1);
    if (!last) return;
    const first = points[0];
    context.lineTo(last.x, height);
    context.lineTo(first.x, height);
    context.closePath();
    const gradient = context.createLinearGradient(0, 0, 0, height);
    gradient.addColorStop(0, color + '30');
    gradient.addColorStop(1, color + '00');
    context.fillStyle = gradient;
    context.fill();
    context.beginPath();
    context.arc(last.x, last.y, 3.5, 0, Math.PI * 2);
    context.fillStyle = color;
    context.fill();
  }

  function scheduleDraw() {
    if (frame !== null || document.hidden) return;
    frame = requestAnimationFrame(() => {
      frame = null;
      charts.forEach(drawChart);
    });
  }

  const specifications = [
    { canvas: document.getElementById('pulse-chart'), source: 'pulse', color: '#ed536f', minimumRange: 12 },
    ...Array.from(document.querySelectorAll('canvas.sensor-trend'), canvas => ({
      canvas,
      source: canvas.dataset.source,
      color: canvas.dataset.color || '#168ec7',
      minimumRange: canvas.dataset.source === 'acceleration' ? 0.4 : 4
    }))
  ];

  for (const specification of specifications) {
    const { canvas, source } = specification;
    const output = document.getElementById(source);
    if (!canvas || !output || !canvas.getContext('2d')) continue;
    const chart = { ...specification, values: [], lastSample: 0 };
    charts.push(chart);
    const record = () => {
      if (document.hidden) return;
      const value = Number(output.textContent);
      const now = performance.now();
      if (!Number.isFinite(value)) return;
      if (chart.values.length && now - chart.lastSample < 850) return;
      chart.lastSample = now;
      chart.values.push(value);
      if (chart.values.length > 60) chart.values.shift();
      scheduleDraw();
    };
    record();
    new MutationObserver(record).observe(output, { childList: true, characterData: true, subtree: true });
    new ResizeObserver(scheduleDraw).observe(canvas);
  }

  document.getElementById('reset')?.addEventListener('click', () => {
    for (const chart of charts) {
      chart.values = [];
      chart.lastSample = 0;
    }
    scheduleDraw();
  });
  document.addEventListener('visibilitychange', scheduleDraw);

  const navigation = Array.from(document.querySelectorAll('nav a[href^="#"]'));
  const sections = navigation.map(link => document.querySelector(link.getAttribute('href'))).filter(Boolean);
  const visibleSections = new Set();
  const setCurrent = id => {
    for (const link of navigation) {
      const active = link.getAttribute('href') === '#' + id;
      link.classList.toggle('is-active', active);
      if (active) link.setAttribute('aria-current', 'location');
      else link.removeAttribute('aria-current');
    }
  };
  const sectionObserver = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (entry.isIntersecting) visibleSections.add(entry.target);
      else visibleSections.delete(entry.target);
    }
    const current = sections.find(section => visibleSections.has(section));
    if (current) setCurrent(current.id);
  }, { rootMargin: '-15% 0px -50% 0px', threshold: 0 });
  sections.forEach(section => sectionObserver.observe(section));
  if (sections.length) setCurrent(sections[0].id);
  navigation.forEach(link => link.addEventListener('click', () => setCurrent(link.hash.slice(1))));

  const orb = document.getElementById('breathing-orb');
  const breathingStatus = document.getElementById('breathing-status');
  if (orb && breathingStatus) {
    const updateBreathing = () => {
      const text = breathingStatus.textContent;
      orb.classList.toggle('is-inhaling', text.startsWith('Breathe in'));
      orb.classList.toggle('is-exhaling', text.startsWith('Breathe out'));
      orb.classList.toggle('reduced-motion', reducedMotion.matches);
    };
    new MutationObserver(updateBreathing).observe(breathingStatus, { childList: true, subtree: true });
    reducedMotion.addEventListener('change', updateBreathing);
    updateBreathing();
  }
})();
