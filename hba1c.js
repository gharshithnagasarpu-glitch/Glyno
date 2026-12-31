/* Five-minute demo CGM slots; no optical trial or journal data enters this calculation. */
(function (root) {
  'use strict';
  const INTERVAL = 5 * 60 * 1000;
  const DAY = 24 * 60 * 60 * 1000;
  const SLOTS = 14 * 288;
  const MINIMUM = Math.ceil(SLOTS * 0.7);

  function summarize(readings, end) {
    const start = end - 14 * DAY;
    const buckets = new Map();
    for (const reading of readings) {
      if (!Number.isFinite(reading.timestamp) || !Number.isFinite(reading.glucose) || reading.glucose <= 0 || reading.timestamp < start || reading.timestamp >= end) continue;
      const slot = Math.floor((reading.timestamp - start) / INTERVAL);
      // One time-weighted contribution per slot, even with duplicate samples.
      if (!buckets.has(slot)) buckets.set(slot, reading.glucose);
    }
    const daily = Array.from({ length: 14 }, (_, index) => ({ timestamp: start + index * DAY, count: 0, sum: 0 }));
    let sum = 0;
    for (const [slot, glucose] of buckets) {
      sum += glucose;
      daily[Math.floor(slot / 288)].count++;
      daily[Math.floor(slot / 288)].sum += glucose;
    }
    const count = buckets.size;
    const mean = count ? sum / count : null;
    return { start, end, count, mean, coverage: count / SLOTS * 100,
      gmi: count >= MINIMUM ? 3.31 + 0.02392 * mean : null,
      needed: Math.max(0, MINIMUM - count),
      daily: daily.map(day => ({ ...day, mean: day.count ? day.sum / day.count : null })) };
  }

  function makeDemo(end, days = 14) {
    return Array.from({ length: days * 288 }, (_, index) => {
      const phase = index % 288 / 288;
      const day = Math.floor(index / 288);
      const meal = [0.33, 0.55, 0.8].reduce((sum, peak) => sum + 37 * Math.exp(-(((phase - peak) / 0.055) ** 2)), 0);
      return { timestamp: end - days * DAY + index * INTERVAL, glucose: Math.round((119 + 8 * Math.sin(phase * Math.PI * 2) + 6 * Math.sin(day * 0.8) + meal) * 10) / 10 };
    });
  }

  if (typeof module !== 'undefined' && module.exports) module.exports = { summarize, makeDemo, MINIMUM, SLOTS, DAY };
  if (!root.document) return;
  const get = id => document.getElementById(id);
  const endDate = new Date();
  // UTC midnight gives exactly 288 slots per day, including daylight-saving changes.
  const end = Date.UTC(endDate.getUTCFullYear(), endDate.getUTCMonth(), endDate.getUTCDate());
  const dateLabel = timestamp => new Date(timestamp).toLocaleDateString(undefined, { month: 'short', day: 'numeric', timeZone: 'UTC' });
  const fullDemo = makeDemo(end);

  function renderDemo() {
    const choice = get('a1c-dataset').value;
    const stats = summarize(choice === 'full' ? fullDemo : choice === 'partial' ? fullDemo.slice(-864) : [], end);
    get('gmi-value').textContent = stats.gmi === null ? '—' : stats.gmi.toFixed(1);
    get('gmi-unit').hidden = stats.gmi === null;
    get('gmi-status').textContent = stats.gmi === null ? 'Waiting for enough glucose data. Estimate hidden.' : 'Demo ready · calculated from 14 days of generated glucose data.';
    get('a1c-window').textContent = dateLabel(stats.start) + ' – ' + dateLabel(end - DAY) + ', ' + new Date(end - DAY).getUTCFullYear() + ' · UTC · 5-minute samples';
    get('a1c-mean').textContent = stats.mean === null ? '—' : stats.mean.toFixed(1);
    get('a1c-coverage').textContent = stats.coverage.toFixed(1) + '%';
    get('a1c-count').textContent = stats.count.toLocaleString();
    get('a1c-days').textContent = stats.daily.filter(day => day.count > 0).length + ' / 14';
    get('a1c-progress').value = stats.coverage;
    get('a1c-needed').textContent = stats.needed ? stats.needed.toLocaleString() + ' more unique readings needed in this window.' : 'Data-volume requirement met · simulated data only.';
    const chart = get('a1c-chart');
    chart.replaceChildren();
    const maximum = Math.max(180, ...stats.daily.map(day => day.mean || 0));
    for (const day of stats.daily) {
      const column = document.createElement('div');
      column.className = 'a1c-day';
      const value = document.createElement('span');
      value.textContent = day.mean === null ? '—' : Math.round(day.mean);
      const track = document.createElement('div');
      track.className = 'a1c-bar-track';
      const bar = document.createElement('i');
      bar.style.height = (day.mean === null ? 0 : day.mean / maximum * 100) + '%';
      track.append(bar);
      const label = document.createElement('small');
      label.textContent = new Date(day.timestamp).getUTCDate();
      column.setAttribute('aria-label', dateLabel(day.timestamp) + ': ' + (day.mean === null ? 'no readings' : day.mean.toFixed(1) + ' mg/dL, ' + day.count + ' simulated readings'));
      column.title = column.getAttribute('aria-label');
      column.append(value, track, label);
      chart.append(column);
    }
  }
  get('a1c-dataset').addEventListener('change', renderDemo);
  renderDemo();

  const storageKey = 'bharati-band-hba1c-v1';
  const localToday = () => {
    const now = new Date();
    return `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}-${String(now.getDate()).padStart(2, '0')}`;
  };
  function validDate(date) {
    return typeof date === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(date) && Number.isFinite(Date.parse(date)) && new Date(date).toISOString().slice(0, 10) === date && date <= localToday();
  }
  let results = [];
  try {
    const saved = JSON.parse(localStorage.getItem(storageKey) || '[]');
    if (Array.isArray(saved)) results = saved.filter(item => item && Number.isFinite(item.value) && item.value >= 1 && item.value <= 30 && validDate(item.date));
  } catch { get('a1c-save-status').textContent = 'Saved results could not be read. New entries will stay in memory if storage is unavailable.'; }

  function persist(message) {
    try { localStorage.setItem(storageKey, JSON.stringify(results)); get('a1c-save-status').textContent = message; }
    catch { get('a1c-save-status').textContent = 'Updated for this session only. Browser storage is unavailable.'; }
    renderLab();
  }
  function renderLab() {
    results.sort((a, b) => b.date.localeCompare(a.date));
    const latest = results[0];
    get('a1c-lab-value').textContent = latest ? latest.value.toFixed(1) : '—';
    get('a1c-lab-date').textContent = latest ? 'Lab report dated ' + latest.date + ' · entered by you' : 'Add a result from your laboratory report.';
    const history = get('a1c-history');
    history.replaceChildren();
    if (!results.length) { const empty = document.createElement('li'); empty.textContent = 'No lab results saved yet.'; history.append(empty); }
    for (const result of results) {
      const item = document.createElement('li');
      const label = document.createElement('span');
      label.textContent = result.date + ' · ' + result.value.toFixed(1) + '% HbA1c';
      const remove = document.createElement('button');
      remove.type = 'button'; remove.className = 'button subtle'; remove.textContent = 'Delete';
      remove.setAttribute('aria-label', 'Delete HbA1c result ' + result.date + ' ' + result.value.toFixed(1) + '%');
      remove.addEventListener('click', () => { results = results.filter(item => item !== result); persist('Lab result deleted.'); });
      item.append(label, remove); history.append(item);
    }
  }
  get('a1c-date').max = localToday();
  get('a1c-date').value = localToday();
  get('a1c-form').addEventListener('submit', event => {
    event.preventDefault();
    const value = get('a1c-result').valueAsNumber;
    const date = get('a1c-date').value;
    if (!Number.isFinite(value) || value < 1 || value > 30 || !validDate(date)) { get('a1c-save-status').textContent = 'Enter a valid lab value and a test date no later than today.'; return; }
    results.unshift({ value, date });
    persist('Lab result saved in this browser.');
    get('a1c-result').value = '';
  });
  renderLab();
})(typeof globalThis === 'undefined' ? this : globalThis);
