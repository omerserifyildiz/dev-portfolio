import { prefersReducedMotion } from './motion.js';

const root = document.documentElement;
const STORAGE_KEY = 'theme';

function readSavedTheme() {
  try {
    return localStorage.getItem(STORAGE_KEY);
  } catch {
    return null;
  }
}

function saveTheme(theme) {
  try {
    localStorage.setItem(STORAGE_KEY, theme);
  } catch {
    // seçim kaydedilemezse sorun değil
  }
}

/**
 * Güneş/ay düğmesi. İkonun dönüşümü CSS'te (site.css: .theme-icon).
 * Sayfa yeni temaya View Transitions API ile, düğmeden yayılan bir daireyle geçiyor;
 * "hareketi azalt" açıksa iki tema yumuşakça birbirine solar. API'yi desteklemeyen
 * tarayıcıda tema doğrudan değişir.
 */
export function createThemeToggle(button) {
  const themeColor = document.querySelector('meta[name="theme-color"]');
  let labels = null;

  const current = () => (root.dataset.theme === 'dark' ? 'dark' : 'light');

  function updateLabel() {
    if (!labels) return;
    const label = current() === 'dark' ? labels.themeToLight : labels.themeToDark;
    button.setAttribute('aria-label', label);
    button.title = label;
  }

  function apply(theme) {
    root.dataset.theme = theme;
    themeColor?.setAttribute('content', getComputedStyle(root).getPropertyValue('--bg').trim());
    updateLabel();
  }

  button.addEventListener('click', () => {
    const next = current() === 'dark' ? 'light' : 'dark';
    saveTheme(next);

    if (typeof document.startViewTransition !== 'function') {
      apply(next);
      return;
    }

    if (prefersReducedMotion()) {
      document.startViewTransition(() => apply(next));
      return;
    }

    const rect = button.getBoundingClientRect();
    const x = rect.left + rect.width / 2;
    const y = rect.top + rect.height / 2;
    const radius = Math.hypot(Math.max(x, window.innerWidth - x), Math.max(y, window.innerHeight - y));

    root.classList.add('theme-transition');
    const transition = document.startViewTransition(() => apply(next));

    transition.ready
      .then(() => {
        root.animate(
          { clipPath: [`circle(0px at ${x}px ${y}px)`, `circle(${radius}px at ${x}px ${y}px)`] },
          { duration: 650, easing: 'cubic-bezier(.4, 0, .2, 1)', pseudoElement: '::view-transition-new(root)' },
        );
      })
      .catch(() => {});

    transition.finished.finally(() => root.classList.remove('theme-transition'));
  });

  // Kullanıcı henüz seçim yapmadıysa işletim sisteminin temasını takip et.
  window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', (event) => {
    if (!readSavedTheme()) apply(event.matches ? 'dark' : 'light');
  });

  apply(current());

  return {
    setLabels(newLabels) {
      labels = newLabels;
      updateLabel();
    },
  };
}
