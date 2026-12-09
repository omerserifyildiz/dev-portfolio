# dev-portfolio

Kişisel özgeçmiş sayfam: https://omerserifyildiz.github.io/dev-portfolio/

İş yerinde kullandığım yapının küçük bir örneği: ASP.NET Core Web API, Dapper ve MS SQL Server arka uç, saf JavaScript ön yüz. İçerik veritabanında duruyor; API saklı yordamdan tek çağrıda okuyup JSON döndürüyor, sayfa da bu JSON'u çiziyor.

## Yapı

```text
src/
  Portfolio.Api/              ASP.NET Core Web API (.NET 10)
    Controllers/              ResumeController: GET /api/resume/{lang}
    Services/                 dil kontrolü, tarih formatlama, satırları cevap modeline çevirme
    Data/                     Dapper ile saklı yordam çağıran repository, bağlantı fabrikası
    Contracts/                API'nin döndürdüğü modeller
    wwwroot/                  ön yüz: index.html, css/, js/ (ES modülleri, build adımı yok)
  Portfolio.Database/         SQL scriptleri ve onları sırayla çalıştıran konsol uygulaması
    Scripts/001_schema.sql    tablolar
    Scripts/002_procedures.sql
    Scripts/003_seed.sql      sayfadaki tüm içerik, TR ve EN yan yana
tests/
  Portfolio.Api.Tests/        xUnit: servis, API (WebApplicationFactory) ve SQL Server testleri
```

## Veritabanı

İçerik iki dilli. Dilden bağımsız alanlar (tarih, sıra, link) ana tabloda, çevrilen alanlar `*Text` tablolarında duruyor; örneğin `Experience` ve `ExperienceText (ExperienceId, LangCode, ...)`. Deneyim maddeleri ve yetkinlikler gibi listeler her dil için ayrı satır.

`dbo.usp_Resume_GetByLanguage` sayfanın ihtiyacı olan her şeyi dokuz result set olarak tek çağrıda döndürüyor; `ResumeRepository` bunları `QueryMultipleAsync` ile aynı sırada okuyor. Dil parametresi kolonla aynı tipte (`CHAR(2)`, ANSI) gönderiliyor ki SQL Server örtük dönüşüm yapmasın.

Seed scriptinde TR ve EN metinler aynı satırda yazılıp `CROSS APPLY (VALUES ...)` ile dil başına bir satıra açılıyor. Bir metin güncellenirken çevirisi yanında durduğu için gözden kaçmıyor; kaçarsa da `Every_item_exists_in_both_languages` testi yakalıyor.

Scriptler tekrar çalıştırılabilir: şema her seferinde baştan kuruluyor, içeriğin kaynağı seed dosyası.

## Ön yüz

Tek sayfalık bir özgeçmiş. Düzen projenin 2025'teki ilk sürümünden geliyor: noktalı zemin üzerinde tek bir cam kart, solda kimlik/iletişim/yetkinlikler/eğitim/sertifikalar, sağda özet, deneyim zaman çizelgesi ve projeler. Görsel dil Apple'ınki: SF Pro (Apple cihazlarda sistem fontu olarak), Apple renkleri, iOS bölümlü seçici, buzlu cam yüzeyler ve yay eğrileriyle hareket. Yazdırınca (ya da PDF olarak kaydedince) iki sütunlu, iki sayfalık bir A4 çıkıyor.

Framework ve build adımı yok; tarayıcının doğrudan yüklediği ES modülleri:

| Dosya | Görevi |
| --- | --- |
| `js/app.js` | dil seçimi, veriyi çekme, sayfayı çizme, yazdır düğmesi |
| `js/api.js` | `api/resume/{lang}.json` isteği (göreli yol; sunucuda da Pages'te de aynı) |
| `js/i18n.js` | iki dildeki arayüz metinleri (başlıklar, düğme etiketleri) |
| `js/render.js` | JSON'u DOM'a çeviriyor (`innerHTML` yok, metinler text node) |
| `js/dom.js` | `h()` yardımcısı ve SVG ikonlar |
| `js/segmented.js` | TR/EN seçici: kapsül yayla kayıyor, parmakla sürüklenebiliyor, bırakınca hızına göre oturuyor |
| `js/motion.js` | Apple'ın sönüm oranı/tepki süresi parametreleriyle küçük bir yay motoru, momentum tahmini, kenar direnci |
| `js/theme.js` | açık/koyu tema; geçiş View Transitions API ile düğmeden yayılan bir daire |
| `js/theme-init.js` | temayı ilk boyamadan önce uygulayan küçük senkron script |

CSS'teki geçişler de aynı yay modelinden örneklenmiş `linear()` eğrilerini kullanıyor (`--spring`, `--spring-bounce`).

Sayfa sıkı bir Content-Security-Policy ile geliyor: inline script ve inline stil yok, harici font ya da CDN yok. Kapsülün konumu gibi değişen değerler CSSOM (`element.style`) üzerinden yazılıyor.

Baskı stilleri PDF'in metin katmanını da gözetiyor: isimdeki degrade ve dar harf aralığı baskıda kapanıyor, büyük harfli başlıkların aralığı sıfırlanıyor ki başvuru sistemleri metni doğru okusun.

Sistemde "hareketi azalt" açıksa açılış ve yay animasyonları kapanıyor; tema ve dil geçişleri yalnızca solma olarak oynuyor. "Saydamlığı azalt" açıksa cam yüzeyler düz renge dönüyor.

## Lokalde çalıştırma

Gerekenler: .NET 10 SDK ve SQL Server LocalDB (Visual Studio ile birlikte geliyor).

```powershell
dotnet run --project src/Portfolio.Database   # LocalDB'de Portfolio veritabanını kurar
dotnet run --project src/Portfolio.Api        # http://localhost:5208, Swagger: /swagger
```

Başka bir SQL Server için bağlantı cümlesi parametre olarak verilebilir:

```powershell
dotnet run --project src/Portfolio.Database -- "Server=.;Database=Portfolio;Trusted_Connection=True;TrustServerCertificate=True"
```

## Testler

```powershell
dotnet test
```

SQL Server testleri `PORTFOLIO_TEST_DB` tanımlıysa çalışıyor, değilse atlanıyor. Test veritabanını her çalıştırmada scriptlerden yeniden kuruyorlar:

```powershell
$env:PORTFOLIO_TEST_DB = "Server=(localdb)\MSSQLLocalDB;Database=Portfolio_Tests;Trusted_Connection=True;TrustServerCertificate=True"
dotnet test
```

## Yayın

GitHub Pages sunucu tarafı kod çalıştıramıyor. Bu yüzden `.github/workflows/ci.yml` her push'ta şunları yapıyor:

1. SQL Server 2022 container'ı açıp scriptleri kuruyor.
2. Derleyip tüm testleri (SQL Server testleri dahil) koşuyor.
3. API'yi ayağa kaldırıp `/api/resume/tr.json` ve `/api/resume/en.json` cevaplarını dosyaya yazıyor, `wwwroot` ile birlikte Pages'e gönderiyor.

Ön yüz her iki ortamda da aynı göreli adresi (`api/resume/{lang}.json`) istiyor: sunucuda bunu controller karşılıyor (`{lang}.{format?}` route'u ve `[FormatFilter]`), Pages'te aynı yolda statik dosya duruyor. Uygulama IIS ya da başka bir sunucuya olduğu gibi de kurulabilir.

## İçerik güncelleme

`src/Portfolio.Database/Scripts/003_seed.sql` düzenlenip `main` dalına push ediliyor; gerisini CI yapıyor.
