# dev-portfolio

Kişisel özgeçmiş sayfamın kaynak kodu. [Canlı siteyi aç](https://omerserifyildiz.github.io/dev-portfolio/)

İlk sürümü 2025’in sonunda Next.js ile hazırladım. Sonra sayfayı işte her gün kullandığım araçlarla baştan yazmak istedim. Bir özgeçmiş için ASP.NET Core Web API, Dapper ve SQL Server biraz fazla gelebilir. Yine de kodu inceleyen birinin, küçük bir proje üzerinden günlük işimde nasıl çalıştığımı görebilmesi fikri hoşuma gitti.

## Sayfa nasıl çalışıyor?

Özgeçmişin Türkçe ve İngilizce metinlerini SQL Server’da tutuyorum. API, seçilen dil için gereken verileri Dapper ile tek seferde alıp JSON olarak döndürüyor. Tarayıcı da bu verilerle sayfayı oluşturuyor. Ön yüzde birkaç JavaScript modülü var. Tarayıcı bunları doğrudan yüklediği için ayrıca bir build adımı gerekmiyor.

GitHub Pages yalnızca statik dosyalar sunabiliyor. Bu yüzden her push’ta GitHub Actions bir SQL Server container’ı başlatıyor, veritabanını hazırlıyor ve testleri çalıştırıyor. Ardından API’yi başlatıp Türkçe ve İngilizce yanıtları ayrı JSON dosyalarına kaydediyor. Bu dosyalar siteyle birlikte yayımlanıyor. Örneğin Türkçe özgeçmişin adresi her iki ortamda da `api/resume/tr.json`. Bu adresi yerelde API karşılıyor, yayında ise tarayıcı hazır dosyayı okuyor.

## Kodda ne nerede?

| Klasör | İçeriği |
| --- | --- |
| `src/Portfolio.Api` | Web API ve `wwwroot` altındaki ön yüz dosyaları |
| `src/Portfolio.Database` | Veritabanını hazırlayan SQL dosyaları ve bunları sırayla çalıştıran konsol uygulaması |
| `tests/Portfolio.Api.Tests` | xUnit testleri |

## Üzerinde durduğum birkaç detay

Türkçe ve İngilizce metinleri SQL dosyasında yan yana yazdım. Bir cümleyi değiştirirken çevirisini de aynı satırda görüyorum. `Every_item_exists_in_both_languages` testi de her öğenin iki dilde karşılığı olduğunu kontrol ediyor. API tarafında dil kodunu veritabanındaki alanla aynı tipte (`CHAR(2)`) gönderiyorum. Böylece SQL Server’ın sorgu sırasında ek bir tip dönüşümü yapmasına gerek kalmıyor.

Dil ve tema seçicilerindeki geçişler için yay hareketini taklit eden küçük bir animasyon yazdım. Cihazda “hareketi azalt” ayarı açıksa geçişler anında tamamlanıyor.

Özgeçmişi PDF olarak göndermek istediğimde tarayıcının yazdırma seçeneğini kullanıyorum. Baskı düzenini iki A4 sayfasına sığacak şekilde hazırladım. Metnin sırasını da işe alım sistemlerinin okuyabileceği şekilde düzenledim.

## Bilgisayarında çalıştırmak için

Yerelde çalıştırmak için .NET 10 SDK ve SQL Server LocalDB gerekiyor. LocalDB’yi Visual Studio ile birlikte kurabilirsin. Projenin ana klasöründe şu iki komutu sırayla çalıştırman yeterli.

```powershell
dotnet run --project src/Portfolio.Database
dotnet run --project src/Portfolio.Api
```

İlk komut LocalDB’de `Portfolio` veritabanını hazırlar. İkinci komut API’yi başlatır. Siteye [localhost:5208](http://localhost:5208), Swagger’a ise [localhost:5208/swagger](http://localhost:5208/swagger) adresinden ulaşabilirsin.

Veritabanını başka bir SQL Server üzerinde kurmak istersen ilk komuta bağlantı bilgisini ekleyebilirsin.

```powershell
dotnet run --project src/Portfolio.Database -- "Server=.;Database=Portfolio;Trusted_Connection=True;TrustServerCertificate=True"
```

### Testler

Testleri `dotnet test` ile çalıştırabilirsin. Veritabanına bağlanan testler, `PORTFOLIO_TEST_DB` tanımlıysa çalışır. Bu değişkeni tanımlamazsan yalnızca o testler atlanır.

```powershell
$env:PORTFOLIO_TEST_DB = "Server=(localdb)\MSSQLLocalDB;Database=Portfolio_Tests;Trusted_Connection=True;TrustServerCertificate=True"
dotnet test
```

## Özgeçmişi nasıl güncelliyorum?

Metinleri değiştirmek için `src/Portfolio.Database/Scripts/003_seed.sql` dosyasını düzenleyip değişiklikleri `main` dalına gönderiyorum. GitHub Actions iki dilin dosyalarını yeniden oluşturup siteyi yayımlıyor.
