// Hareket yardımcıları: "hareketi azalt" tercihi ve küçük bir yay (spring) motoru.

export const reducedMotionQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
export const prefersReducedMotion = () => reducedMotionQuery.matches;

/**
 * Apple'ın kullandığı iki parametreyle yay:
 *   dampingRatio  1 = sekmeden oturur, 1'in altı hedefi biraz geçip geri döner
 *   response      hedefe ne kadar çabuk ulaştığı (saniye); sabit bir süre değil
 *
 * Hedef değiştiğinde yay o anki konumundan ve hızından devam eder. Böylece hareket
 * yarıda yakalanıp ters yöne çevrilebilir, araya sıçrama girmez.
 */
export function createSpring(initial, onUpdate, { dampingRatio = 1, response = 0.35, restDelta = 0.01 } = {}) {
  const stiffness = ((2 * Math.PI) / response) ** 2;
  const damping = (4 * Math.PI * dampingRatio) / response;

  let value = initial;
  let target = initial;
  let velocity = 0;
  let frame = 0;
  let lastTime = 0;

  function stop() {
    cancelAnimationFrame(frame);
    frame = 0;
  }

  function step(now) {
    // Sekme arka plandayken biriken süreyi tek karede oynatma.
    const elapsed = Math.min((now - lastTime) / 1000, 1 / 30);
    lastTime = now;

    // Kararlı kalsın diye kareyi küçük adımlara bölüyoruz.
    const substeps = 4;
    const dt = elapsed / substeps;
    for (let i = 0; i < substeps; i++) {
      const force = -stiffness * (value - target) - damping * velocity;
      velocity += force * dt;
      value += velocity * dt;
    }

    if (Math.abs(value - target) < restDelta && Math.abs(velocity) < restDelta * 10) {
      value = target;
      velocity = 0;
      frame = 0;
      onUpdate(value);
      return;
    }

    onUpdate(value);
    frame = requestAnimationFrame(step);
  }

  return {
    get value() {
      return value;
    },

    /** Yayı yeni hedefe gönderir. initialVelocity (birim/sn) verilirse parmağın hızı devralınır. */
    to(next, initialVelocity) {
      target = next;
      if (initialVelocity !== undefined) velocity = initialVelocity;

      if (prefersReducedMotion()) {
        stop();
        value = target;
        velocity = 0;
        onUpdate(value);
        return;
      }

      if (!frame) {
        lastTime = performance.now();
        frame = requestAnimationFrame(step);
      }
    },

    /** Değeri animasyonsuz ayarlar; sürüklerken 1:1 takip için. */
    set(next) {
      stop();
      value = next;
      target = next;
      velocity = 0;
      onUpdate(value);
    },
  };
}

/**
 * Parmak bırakıldığında hareketin nerede duracağını tahmin eder (Apple'ın örnek kodundaki
 * kaydırma yavaşlaması). Hız piksel/saniye; dönen değer piksel cinsinden ek mesafe.
 */
export function project(velocity, decelerationRate = 0.998) {
  return ((velocity / 1000) * decelerationRate) / (1 - decelerationRate);
}

/** Sınırın dışına çekildikçe artan direnç: sert bir duvar yerine yumuşak bir kenar. */
export function rubberband(overshoot, dimension, constant = 0.55) {
  return (overshoot * dimension * constant) / (dimension + constant * Math.abs(overshoot));
}
