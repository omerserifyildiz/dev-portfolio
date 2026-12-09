import { h, icon } from './dom.js';

// API cevabını (Contracts/ResumeResponse.cs) tek bir cam karta çevirir:
// solda kenar çubuğu (kimlik, iletişim, yetkinlikler, eğitim, sertifikalar),
// sağda özet, deneyim zaman çizelgesi ve projeler.

export function renderResume(data, t) {
  return [renderSidebar(data, t), renderMain(data, t)];
}

const NO_BREAK_SPACE = String.fromCharCode(160);

// "Ağu 2024" gibi ay-yıl çiftleri satır sonunda ikiye bölünmesin.
function date(text) {
  return text ? text.replace(/(\p{L}+) (\d{4})/gu, `$1${NO_BREAK_SPACE}$2`) : null;
}

// Tireli kelimeler (T-SQL, e-posta) satır sonunda bölünmesin. PDF'ten metin çıkarılırken
// satır sonundaki tire heceleme tiresi sanılıp siliniyor ve "T-SQL" "TSQL" diye okunuyor.
function prose(text) {
  return text.split(/(\S+-\S+)/u).map((part, index) => (index % 2 ? h('span', { class: 'nowrap' }, part) : part));
}

// Yazdırılan kopyada da okunabilsin diye linkler adres olarak yazılıyor.
function displayUrl(url) {
  return url.replace(/^https?:\/\/(www\.)?/, '').replace(/\/$/, '');
}

/* Kenar çubuğu ------------------------------------------------------------ */

function renderSidebar(data, t) {
  return h('aside', { class: 'sidebar' },
    renderProfile(data.profile, t),
    h('hr', { class: 'divider' }),
    sideSection('skills', t.skills, data.skills.map(renderSkillGroup)),
    sideSection('education', t.education,
      h('ol', { class: 'education-list' }, data.education.map(renderEducation))),
    sideSection('certificates', t.certificates,
      h('ul', { class: 'cert-list' }, data.certificates.map(renderCertificate))),
  );
}

function renderProfile(profile, t) {
  return h('header', { class: 'profile' },
    h('h1', { class: 'profile-name' }, profile.fullName),
    h('p', { class: 'profile-label' }, profile.headline),
    profile.focus.length > 0 && h('p', { class: 'profile-focus' }, profile.focus.join(' · ')),
    h('ul', { class: 'contact-list', 'aria-label': t.contact },
      contactItem('pin', profile.location),
      contactItem('mail', profile.email, `mailto:${profile.email}`),
      profile.linkedInUrl && contactItem('linkedin', displayUrl(profile.linkedInUrl), profile.linkedInUrl),
      profile.gitHubUrl && contactItem('github', displayUrl(profile.gitHubUrl), profile.gitHubUrl),
    ),
  );
}

function contactItem(iconName, text, href) {
  const content = [icon(iconName), h('span', null, text)];
  return h('li', null,
    href
      ? h('a', { class: 'contact-item', href }, content)
      : h('span', { class: 'contact-item' }, content),
  );
}

function sideSection(id, title, content) {
  return h('section', { class: 'side-section', id, 'aria-labelledby': `${id}-title` },
    h('h2', { class: 'section-title', id: `${id}-title` }, title),
    content,
  );
}

function renderSkillGroup(group) {
  return h('div', { class: 'skill-group' },
    h('h3', { class: 'skill-group-name' }, group.name),
    h('ul', { class: 'skill-container' }, group.items.map((item) => h('li', { class: 'skill-tag' }, item))),
    group.note && h('p', { class: 'skill-group-note' }, prose(group.note)),
  );
}

function renderEducation(item) {
  return h('li', null,
    h('h3', { class: 'edu-school' }, item.school),
    h('p', { class: 'edu-area' }, item.degree),
    item.note && h('p', { class: 'edu-note' }, item.note),
    h('p', { class: 'edu-date' }, date(item.period)),
  );
}

function renderCertificate(item) {
  return h('li', { class: 'cert-item' },
    h('span', { class: 'cert-dot', 'aria-hidden': 'true' }),
    h('div', null,
      h('p', { class: 'cert-name' }, item.name),
      h('p', { class: 'cert-meta' }, [item.issuer, date(item.issued)].filter(Boolean).join(' · ')),
    ),
  );
}

/* Ana içerik --------------------------------------------------------------- */

function renderMain(data, t) {
  return h('div', { class: 'main-content' },
    mainSection('about', t.about,
      h('div', { class: 'summary' }, data.profile.summary.map((text) => h('p', { class: 'paragraph' }, prose(text))))),
    mainSection('experience', t.experience,
      h('ol', { class: 'timeline' }, data.experience.map(renderJob))),
    mainSection('projects', t.projects,
      h('div', { class: 'projects-grid' }, data.projects.map(renderProject))),
  );
}

function mainSection(id, title, content) {
  return h('section', { class: 'main-section', id, 'aria-labelledby': `${id}-title` },
    h('h2', { class: 'h2-title', id: `${id}-title` }, title),
    content,
  );
}

function renderJob(job) {
  return h('li', { class: 'timeline-item' },
    h('span', { class: 'timeline-dot', 'aria-hidden': 'true' }),
    h('div', { class: 'job-header' },
      h('h3', { class: 'job-company' },
        job.company,
        job.city && h('span', { class: 'job-city' }, ` · ${job.city}`)),
      h('span', { class: 'date-badge' }, date(job.period)),
    ),
    h('p', { class: 'job-position' }, job.position),
    h('ul', { class: 'job-points' }, job.highlights.map((text) => h('li', null, prose(text)))),
  );
}

function renderProject(project) {
  return h('article', { class: 'project-card' },
    h('div', { class: 'project-header' },
      h('h3', { class: 'project-name' }, project.name),
      project.period && h('span', { class: 'date-badge' }, date(project.period)),
    ),
    h('p', { class: 'project-context' }, project.context),
    project.tags.length > 0 && h('p', { class: 'project-tech' },
      h('span', { class: 'tech-dot', 'aria-hidden': 'true' }),
      project.tags.join(' · ')),
    ...project.summary.map((text) => h('p', { class: 'paragraph' }, prose(text))),
    project.url && h('a', { class: 'project-link', href: project.url, target: '_blank', rel: 'noopener noreferrer' }, displayUrl(project.url), icon('arrow')),
  );
}
