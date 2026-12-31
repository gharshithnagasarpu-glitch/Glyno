(() => {
  const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');
  const finePointer = matchMedia('(hover: hover) and (pointer: fine)');
  const nav = document.querySelector('.topbar nav');
  const indicator = document.createElement('span');
  indicator.className = 'nav-indicator';
  indicator.setAttribute('aria-hidden', 'true');
  nav.prepend(indicator);
  nav.classList.add('has-glass-indicator');

  function positionIndicator() {
    const active = nav.querySelector('a.is-active');
    if (!active) return;
    indicator.style.width = active.offsetWidth + 'px';
    indicator.style.transform = 'translateX(' + active.offsetLeft + 'px)';
  }
  new ResizeObserver(positionIndicator).observe(nav);
  new MutationObserver(positionIndicator).observe(nav, {
    subtree: true, attributes: true, attributeFilter: ['class']
  });
  positionIndicator();

  const stage = document.querySelector('.band-stage');
  const product = stage.querySelector('.band-product');
  let motionFrame = 0;
  let pointerX = 0;
  let pointerY = 0;
  let stageVisible = true;
  function updateProduct() {
    motionFrame = 0;
    if (document.body.classList.contains('motion-off') || reducedMotion.matches || document.hidden || !stageVisible) return;
    const scroll = Math.min(20, Math.max(0, -stage.getBoundingClientRect().top * .04));
    product.style.setProperty('--band-x', (-pointerY * 5) + 'deg');
    product.style.setProperty('--band-y', (pointerX * 7) + 'deg');
    product.style.setProperty('--band-scroll', scroll + 'px');
  }
  function scheduleProduct() {
    if (!motionFrame && !reducedMotion.matches && stageVisible && !document.hidden) {
      motionFrame = requestAnimationFrame(updateProduct);
    }
  }
  stage.addEventListener('pointermove', event => {
    if (!finePointer.matches) return;
    const bounds = stage.getBoundingClientRect();
    pointerX = (event.clientX - bounds.left) / bounds.width - .5;
    pointerY = (event.clientY - bounds.top) / bounds.height - .5;
    scheduleProduct();
  });
  stage.addEventListener('pointerleave', () => {
    pointerX = pointerY = 0;
    scheduleProduct();
  });
  addEventListener('scroll', scheduleProduct, { passive: true });
  new IntersectionObserver(entries => {
    stageVisible = entries[0].isIntersecting;
    stage.classList.toggle('motion-paused', !stageVisible || document.hidden);
    if (stageVisible) scheduleProduct();
  }).observe(stage);

  document.addEventListener('visibilitychange', () => {
    stage.classList.toggle('motion-paused', document.hidden || !stageVisible);
  });

  const cards = document.querySelectorAll('.card');
  const reveal = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      entry.target.classList.add('is-revealed');
      reveal.unobserve(entry.target);
    }
  }, { threshold: .06 });
  for (const card of cards) {
    if (!reducedMotion.matches) {
      card.classList.add('reveal-on-scroll');
      reveal.observe(card);
    }
    let sheenFrame = 0;
    let latestEvent;
    card.addEventListener('pointermove', event => {
      if (!finePointer.matches || reducedMotion.matches) return;
      latestEvent = event;
      if (sheenFrame) return;
      sheenFrame = requestAnimationFrame(() => {
        const bounds = card.getBoundingClientRect();
        card.style.setProperty('--sheen-x', latestEvent.clientX - bounds.left + 'px');
        card.style.setProperty('--sheen-y', latestEvent.clientY - bounds.top + 'px');
        sheenFrame = 0;
      });
    });
  }
  reducedMotion.addEventListener('change', () => {
    if (!reducedMotion.matches) return;
    cancelAnimationFrame(motionFrame);
    motionFrame = 0;
    product.style.removeProperty('--band-x');
    product.style.removeProperty('--band-y');
    product.style.removeProperty('--band-scroll');
    cards.forEach(card => card.classList.add('is-revealed'));
  });
})();
