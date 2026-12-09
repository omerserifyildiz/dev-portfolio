// Sunucuda bu isteği ResumeController karşılıyor (GET /api/resume/{lang}.json).
// GitHub Pages'te ise aynı yolda CI'ın API'den alıp yazdığı statik dosya duruyor.
// Yol bilerek göreli: site /dev-portfolio/ alt dizininde de çalışmalı.
export async function fetchResume(lang) {
  const response = await fetch(`api/resume/${lang}.json`, {
    headers: { Accept: 'application/json' },
  });

  if (!response.ok) {
    throw new Error(`api/resume/${lang}.json isteği ${response.status} döndü`);
  }

  return response.json();
}
