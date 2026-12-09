import { fetchResume } from './api.js';
import { h } from './dom.js';
import { labels, SUPPORTED_LANGUAGES } from './i18n.js';
import { prefersReducedMotion, reducedMotionQuery } from './motion.js';
import { renderResume } from './render.js';
import { createSegmented } from './segmented.js';
import { createThemeToggle } from './theme.js';

const root = document.documentElement;
const container = document.getElementById('resume');
const printButton = document.getElementById('print-button');

// Animasyonlar yalnızca html.motion varken çalışıyor (site.css).
// "Hareketi azalt" açıksa yerlerine kısa solmalar geçiyor.
const syncMotion = () => root.classList.toggle('motion', !prefersReducedMotion());
syncMotion();
reducedMotionQuery.addEventListener('change', syncMotion);

const cache = new Map();
let currentLang = null;
let latestRequest = 0;

const theme = createThemeToggle(document.getElementById('theme-toggle'));
const languageControl = createSegmented(document.getElementById('lang-toggle'), (lang) => show(lang));

// Öncelik: ?lang= parametresi, sonra son seçilen dil, yoksa Türkçe.
function initialLanguage() {
  const fromUrl = new URLSearchParams(window.location.search).get('lang');
  if (SUPPORTED_LANGUAGES.includes(fromUrl)) return fromUrl;

  const saved = readSavedLanguage();
  return SUPPORTED_LANGUAGES.includes(saved) ? saved : 'tr';
}

// Gizli sekmede ya da kapalı depolamada localStorage hata fırlatabiliyor.
function readSavedLanguage() {
  try {
    return localStorage.getItem('lang');
  } catch {
    return null;
  }
}

function saveLanguage(lang) {
  try {
    localStorage.setItem('lang', lang);
  } catch {
    // tercih kaydedilemezse sorun değil
  }
}

function updatePageChrome(lang, { animate = true } = {}) {
  const t = labels[lang];
  root.lang = lang;
  languageControl.select(lang, { animate });

  document.getElementById('skip-link').textContent = t.skipLink;
  document.getElementById('footer-text').textContent = t.footer;
  document.getElementById('footer-link').textContent = t.source;
  printButton.setAttribute('aria-label', t.print);
  printButton.title = t.print;
  theme.setLabels(t);

  // Paylaşılan link aynı dili açsın diye dili adrese yazıyoruz.
  const url = new URL(window.location.href);
  if (lang === 'tr') {
    url.searchParams.delete('lang');
  } else {
    url.searchParams.set('lang', lang);
  }
  window.history.replaceState(null, '', url);
}

async function load(lang) {
  if (!cache.has(lang)) {
    cache.set(lang, await fetchResume(lang));
  }
  return cache.get(lang);
}

const wait = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function show(lang) {
  const request = ++latestRequest;
  const t = labels[lang];
  const switching = currentLang !== null && currentLang !== lang;

  updatePageChrome(lang, { animate: currentLang !== null });
  saveLanguage(lang);
  container.setAttribute('aria-busy', 'true');
  // Dil değişirken kartın içi bulanıklaşıp kaybolur, yeni metin netleşerek gelir (site.css: .is-leaving).
  if (switching) container.classList.add('is-leaving');

  try {
    const [data] = await Promise.all([load(lang), switching ? wait(200) : null]);
    // Cevap gelene kadar başka bir dil seçildiyse eski cevabı çizme.
    if (request !== latestRequest) return;

    container.replaceChildren(...renderResume(data, t));
    document.getElementById('copyright').textContent = `© ${new Date().getFullYear()} ${data.profile.fullName}`;
    document.title = `${data.profile.fullName} — ${data.profile.headline}`;
    currentLang = lang;
  } catch (error) {
    if (request !== latestRequest) return;
    console.error(error);
    container.replaceChildren(h('p', { class: 'status' }, t.loadError));
  } finally {
    if (request === latestRequest) {
      container.classList.remove('is-leaving');
      container.setAttribute('aria-busy', 'false');
    }
  }
}

printButton.addEventListener('click', () => window.print());

show(initialLanguage());
