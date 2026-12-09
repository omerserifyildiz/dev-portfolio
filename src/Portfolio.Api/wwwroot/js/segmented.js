import { createSpring, prefersReducedMotion, project, rubberband } from './motion.js';

const PRESSED_SCALE = 0.93;
const DRAG_THRESHOLD = 4;
const VELOCITY_WINDOW_MS = 100;

/**
 * iOS'taki bölümlü seçici (segmented control).
 *
 * Seçili bölümün altındaki kapsül bir yayla kayar. Seçili bölüme basınca kapsül hemen
 * hafifçe küçülür ve parmakla sürüklenebilir; kenarlarda yumuşak bir direnç var.
 * Bırakınca parmağın hızından nereye gideceği tahmin edilir, kapsül en yakın bölüme
 * aynı hızla devam ederek oturur.
 *
 * Kapsülün konumu ve ölçeği CSSOM ile yazılıyor (CSP satır içi stile izin vermiyor,
 * element.style ise serbest).
 */
export function createSegmented(root, onChange) {
  const thumb = root.querySelector('.segmented-thumb');
  const options = [...root.querySelectorAll('.segmented-option')];

  let selected = Math.max(0, options.findIndex((option) => option.getAttribute('aria-pressed') === 'true'));
  let x = 0;
  let scale = 1;
  let drag = null;
  let suppressClick = false;

  const render = () => {
    thumb.style.transform = `translateX(${x}px) scale(${scale})`;
  };

  const position = createSpring(0, (value) => { x = value; render(); }, { dampingRatio: 1, response: 0.35 });
  const press = createSpring(1, (value) => { scale = value; render(); }, { dampingRatio: 1, response: 0.25, restDelta: 0.0005 });

  const offsetOf = (index) => options[index].offsetLeft - options[0].offsetLeft;
  const maxOffset = () => offsetOf(options.length - 1);

  function nearestIndex(offset) {
    let best = 0;
    for (let i = 1; i < options.length; i++) {
      if (Math.abs(offsetOf(i) - offset) < Math.abs(offsetOf(best) - offset)) best = i;
    }
    return best;
  }

  function mark(index) {
    selected = index;
    options.forEach((option, i) => option.setAttribute('aria-pressed', String(i === index)));
  }

  function choose(index, velocity) {
    const changed = index !== selected;
    mark(index);
    position.to(offsetOf(index), velocity);
    if (changed) onChange(options[index].dataset.value);
  }

  // Basılı tutunca kapsül hemen küçülür: geri bildirim parmak kalkınca değil, basınca gelir.
  root.addEventListener('pointerdown', (event) => {
    if (event.button !== 0) return;
    const index = options.indexOf(event.target.closest('.segmented-option'));
    if (index !== selected) return;

    root.setPointerCapture(event.pointerId);
    drag = {
      id: event.pointerId,
      startX: event.clientX,
      origin: position.value, // animasyon sürüyorsa o anki konumdan devam
      moved: false,
      samples: [{ x: event.clientX, t: event.timeStamp }],
    };
    if (!prefersReducedMotion()) press.to(PRESSED_SCALE);
  });

  root.addEventListener('pointermove', (event) => {
    if (!drag || event.pointerId !== drag.id) return;

    const dx = event.clientX - drag.startX;
    if (!drag.moved && Math.abs(dx) < DRAG_THRESHOLD) return;
    drag.moved = true;

    const max = maxOffset();
    let next = drag.origin + dx;
    if (next < 0) next = -rubberband(-next, root.offsetWidth);
    else if (next > max) next = max + rubberband(next - max, root.offsetWidth);
    position.set(next);

    drag.samples.push({ x: event.clientX, t: event.timeStamp });
    while (drag.samples.length > 2 && event.timeStamp - drag.samples[0].t > VELOCITY_WINDOW_MS) {
      drag.samples.shift();
    }
  });

  function release(event) {
    if (!drag || event.pointerId !== drag.id) return;
    const { moved, samples } = drag;
    drag = null;
    press.to(1);
    if (!moved) return;

    // Sürüklemenin ardından gelen click yeni bir seçim sayılmasın.
    suppressClick = true;
    setTimeout(() => { suppressClick = false; });

    const first = samples[0];
    const last = samples[samples.length - 1];
    const seconds = (last.t - first.t) / 1000;
    const velocity = seconds > 0 ? (last.x - first.x) / seconds : 0;

    choose(nearestIndex(position.value + project(velocity)), velocity);
  }

  root.addEventListener('pointerup', release);
  root.addEventListener('pointercancel', release);

  root.addEventListener('click', (event) => {
    if (suppressClick) return;
    const index = options.indexOf(event.target.closest('.segmented-option'));
    if (index >= 0 && index !== selected) choose(index);
  });

  // Klavyede ok tuşları bölümler arasında gezer.
  root.addEventListener('keydown', (event) => {
    if (event.key !== 'ArrowLeft' && event.key !== 'ArrowRight') return;
    event.preventDefault();
    const step = event.key === 'ArrowRight' ? 1 : -1;
    const index = (selected + step + options.length) % options.length;
    options[index].focus();
    choose(index);
  });

  position.set(offsetOf(selected));

  return {
    /** Dışarıdan seçim (ör. sayfa ?lang=en ile açıldığında). */
    select(value, { animate = true } = {}) {
      const index = options.findIndex((option) => option.dataset.value === value);
      if (index < 0 || index === selected) return;
      mark(index);
      if (animate) position.to(offsetOf(index));
      else position.set(offsetOf(index));
    },
  };
}
