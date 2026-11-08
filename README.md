# dev-portfolio

Kişisel özgeçmiş sayfam. Next.js 16 (App Router) ile yazıldı, statik olarak dışa aktarılıp GitHub Pages üzerinde yayınlanıyor.

Canlı: https://omerserifyildiz.github.io/dev-portfolio/

## Nasıl çalışıyor

- Tüm içerik `data/resume.json` içinde, Türkçe ve İngilizce olarak iki ayrı blokta duruyor. Arayüz bu dosyadan besleniyor; metin değiştirmek için bileşenlere dokunmak gerekmiyor.
- `next.config.js` içinde `output: 'export'` ayarlı. Build sonunda `out/` klasörü çıkıyor, sunucu tarafı yok.
- Tema (açık/koyu) `next-themes` ile, dil seçimi bileşen içindeki state ile yönetiliyor.
- Yazı tipi olarak yerel Inter kullanılıyor (`public/fonts`).

## Geliştirme

```bash
npm install
npm run dev
```

## Yayınlama

`main` dalına yapılan her push, `.github/workflows/nextjs.yml` ile build alınıp GitHub Pages'e gönderilir.

## Dizin yapısı

```text
app/            layout, sayfa, global CSS, tema sağlayıcısı
components/
  resume/       özgeçmiş içeriğini çizen bileşenler
  ui/           tema ve dil düğmeleri, footer
  icons/        svg ikonlar
data/           resume.json
lib/            resume.json'ı okuyan yardımcı
public/fonts/   Inter
```
