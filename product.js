(() => {
  const track = document.querySelector('.highlight-track');
  const previous = document.querySelector('#highlight-prev');
  const next = document.querySelector('#highlight-next');
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  const motion = document.querySelector('#motion-control');
  function update() {
    previous.disabled = track.scrollLeft < 2;
    next.disabled = track.scrollLeft + track.clientWidth >= track.scrollWidth - 2;
  }
  function move(direction) {
    const card = track.querySelector('.highlight-card');
    track.scrollBy({ left: direction * (card.getBoundingClientRect().width + 24), behavior: reduced.matches ? 'instant' : 'smooth' });
  }
  previous.addEventListener('click', () => move(-1));
  next.addEventListener('click', () => move(1));
  track.addEventListener('scroll', update, { passive: true });
  new ResizeObserver(update).observe(track);
  motion.addEventListener('click', () => {
    const paused = document.body.classList.toggle('motion-off');
    motion.textContent = paused ? 'Resume band motion' : 'Pause band motion';
    motion.setAttribute('aria-pressed', String(paused));
  });
  update();
})();
