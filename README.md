# dev-portfolio

Kişisel özgeçmiş sayfamın kaynak kodu. Sayfanın kendisi burada: https://omerserifyildiz.github.io/dev-portfolio/

İlk sürümü 2025'in sonunda Next.js ile yapmıştım. Sonra her gün işte kullandığım araçlarla baştan yazmaya karar verdim: ASP.NET Core Web API, Dapper ve MS SQL Server. Bir özgeçmiş sayfası için biraz fazla olduğunun farkındayım. Ama profilime bakan biri günlük işimde nasıl kod yazdığımı merak ederse, küçük ve okunabilir bir örneğini burada bulsun istedim.

## Nasıl çalışıyor

Sayfadaki bütün metinler Türkçe ve İngilizce olarak veritabanında duruyor. API tek bir saklı yordamı çağırıyor ve seçilen dildeki özgeçmişi JSON olarak döndürüyor. Ön yüz de sayfayı bu JSON'dan çiziyor. Ön yüzde framework ya da build adımı yok, tarayıcının doğrudan yüklediği birkaç JavaScript modülünden ibaret.

İşin tek tuhaf yanı yayın. GitHub Pages sunucu tarafında kod çalıştıramıyor. Bu yüzden her push'ta GitHub Actions bir SQL Server container'ı açıyor, veritabanını kuruyor ve testleri koşuyor. Ardından API'yi ayağa kaldırıp iki dilin cevabını dosyaya yazıyor. Pages'e giden şey bu statik dosyalar. Ön yüz her iki durumda da aynı adresi (`api/resume/tr.json`) istediği için karşısında gerçek bir API mi yoksa bir dosya mı olduğunu bilmiyor.

```text
src/Portfolio.Api          Web API ve ön yüz (wwwroot altında)
src/Portfolio.Database     SQL scriptleri ve onları sırayla çalıştıran küçük bir konsol uygulaması
tests/Portfolio.Api.Tests  xUnit testleri
```

## Üzerinde biraz durduğum yerler

Seed scriptinde her metnin Türkçesi ile İngilizcesi aynı satırda yazılı. Bir cümleyi güncellerken çevirisini unutmak böylece zorlaşıyor. Yine de unutursam `Every_item_exists_in_both_languages` testi yakalıyor.

Saklı yordam, sayfanın ihtiyacı olan her şeyi tek çağrıda birkaç result set olarak döndürüyor. Dil parametresini kolonla aynı tipte (`CHAR(2)`) gönderiyorum ki SQL Server arka planda tip dönüşümü yapmasın.

TR/EN seçicisi ve tema geçişleri için küçük bir yay animasyonu motoru yazdım. Apple arayüzlerindeki o yumuşak hissi yakalamaya çalıştım. Sistemde "hareketi azalt" açıksa animasyonlar kapanıyor.

Sayfayı yazdırınca ya da PDF olarak kaydedince iki sayfalık düzgün bir A4 özgeçmiş çıkıyor. Başvuru sistemleri metni doğru okuyabilsin diye baskı stillerinde birkaç küçük ayar var.

## Kendi bilgisayarında çalıştırmak

.NET 10 SDK ve SQL Server LocalDB yeterli. LocalDB, Visual Studio ile birlikte geliyor.

```powershell
dotnet run --project src/Portfolio.Database
dotnet run --project src/Portfolio.Api
```

İlk komut LocalDB'de `Portfolio` veritabanını kuruyor, ikincisi siteyi http://localhost:5208 adresinde açıyor. Swagger da `/swagger` adresinde. Başka bir SQL Server kullanmak istersen bağlantı cümlesini ilk komuta parametre olarak verebilirsin:

```powershell
dotnet run --project src/Portfolio.Database -- "Server=.;Database=Portfolio;Trusted_Connection=True;TrustServerCertificate=True"
```

Testler için `dotnet test` yeterli. Veritabanına bağlanan testler yalnızca `PORTFOLIO_TEST_DB` tanımlıysa çalışıyor, değilse atlanıyor:

```powershell
$env:PORTFOLIO_TEST_DB = "Server=(localdb)\MSSQLLocalDB;Database=Portfolio_Tests;Trusted_Connection=True;TrustServerCertificate=True"
dotnet test
```

## İçeriği güncellemek

Özgeçmişte bir şeyi değiştirmem gerektiğinde `src/Portfolio.Database/Scripts/003_seed.sql` dosyasını düzenleyip `main` dalına push ediyorum. Gerisini CI hallediyor.
