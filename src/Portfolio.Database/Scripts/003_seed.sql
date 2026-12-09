/*
    Sitedeki tüm içerik. Metni değiştirmek için yalnızca bu dosya düzenlenir;
    CI her push'ta veritabanını bu scriptten yeniden kurar.

    Çevrilen metinler aynı satırda TR ve EN olarak yan yana yazılıp
    CROSS APPLY (VALUES ...) ile dil başına bir satıra açılır. Böylece bir metin
    güncellenirken çevirisi gözden kaçmaz. EN NULL bırakılırsa TR metin kullanılır
    (teknoloji adları gibi).
*/
SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

INSERT INTO dbo.Language (LangCode, Name)
VALUES ('tr', N'Türkçe'),
       ('en', N'English');

-- Profil ---------------------------------------------------------------------

INSERT INTO dbo.Profile (ProfileId, FullName, Email, GitHubUrl, LinkedInUrl)
VALUES (1, N'Ömer Şerif Yıldız', 'omerserifyildiz@outlook.com.tr',
        'https://github.com/omerserifyildiz', 'https://www.linkedin.com/in/omerserifyildiz');

INSERT INTO dbo.ProfileText (ProfileId, LangCode, Headline, Focus, Location, Summary)
VALUES
(1, 'tr', N'Yazılım Geliştirme Uzmanı', N'.NET · MS SQL · Üretim Yazılımları · ERP Entegrasyonu', N'İzmir',
N'Yaklaşık beş yıldır kurumsal yazılım ve ERP projelerinde çalışıyorum. Veritabanını MS SQL Server’da tasarlıyor, servisleri C#/.NET ile yazıyor ve kullanıcı ekranlarını React ile geliştiriyorum.

Planet Yazılım’da yaklaşık üç yıl boyunca Logo Netsis ERP projeleri yürüttüm. O dönemde üretim süreçlerini doğrudan fabrika sahasında tanıdım. Bugün de yeni bir modül tasarlarken önce o işi yapan kişilerle konuşuyor, hangi adımın zaman aldığını ve yazılımın o adımı nasıl kolaylaştırabileceğini belirliyorum.'),
(1, 'en', N'Software Development Specialist', N'.NET · MS SQL · Manufacturing Software · ERP Integration', N'İzmir, Türkiye',
N'I have been working on enterprise software and ERP projects for about five years. I design databases in MS SQL Server, write services in C#/.NET and build user interfaces in React.

At Planet Yazılım I ran Logo Netsis ERP projects for about three years, and that is where I got to know production processes first-hand on the factory floor. Today, when I design a new module, I first talk to the people who do that work, find out which steps take time and work out how the software can make those steps easier.');

-- Deneyim --------------------------------------------------------------------

INSERT INTO dbo.Experience (ExperienceId, StartDate, EndDate, SortOrder)
VALUES (1, '2024-08-01', NULL,         1),  -- Bambi Yatak
       (2, '2022-01-01', '2024-08-01', 2),  -- Planet Yazılım
       (3, '2019-03-01', '2021-11-01', 3);  -- Metot

INSERT INTO dbo.ExperienceText (ExperienceId, LangCode, Company, Position, City)
VALUES (1, 'tr', N'Bambi Yatak',    N'Yazılım Geliştirme Uzmanı',               N'İzmir'),
       (1, 'en', N'Bambi Yatak',    N'Software Development Specialist',         N'İzmir'),
       (2, 'tr', N'Planet Yazılım', N'Yazılım Proje ve Destek Uzmanı',          N'İzmir'),
       (2, 'en', N'Planet Yazılım', N'Software Project and Support Specialist', N'İzmir'),
       (3, 'tr', N'Metot Bağımsız Denetim ve Danışmanlık A.Ş.', N'İdari İşler Elemanı',  NULL),
       (3, 'en', N'Metot Bağımsız Denetim ve Danışmanlık A.Ş.', N'Administrative Staff', NULL);

INSERT INTO dbo.ExperienceHighlight (ExperienceId, LangCode, SortOrder, Body)
SELECT v.ExperienceId, t.LangCode, v.SortOrder, t.Body
FROM (VALUES
    -- Bambi Yatak
    (1, 1,
     N'İş birimlerinin ihtiyaçlarına göre modüller tasarladım ve bunları ASP.NET Core Web API ve React ile geliştirdim.',
     N'Designed modules around the needs of business units and built them with ASP.NET Core Web API and React.'),
    (1, 2,
     N'MS SQL Server’da veri modellerini tasarladım, T-SQL sorguları ve stored procedure’ler yazdım. Kritik raporlarda yavaşlığa yol açan sorguları ve indeksleri yeniden düzenleyerek raporların çalışma süresini kısalttım.',
     N'Designed data models on MS SQL Server and wrote T-SQL queries and stored procedures. Cut the run time of business-critical reports by reworking the queries and indexes that slowed them down.'),
    (1, 3,
     N'Bambi Kurumsal portalının ana sayfasını ve giriş ekranını React ile geliştirdim. Kullanıcıların aradıkları işlemleri daha kolay bulabilmesi için portalın görsel düzenini ve ekranlar arasındaki geçişleri sadeleştirdim.',
     N'Built the home page and sign-in screen of the Bambi corporate portal in React. Simplified the portal’s layout and the flow between screens so users can find what they are looking for more easily.'),
    (1, 4,
     N'Şirket içi uygulamaların Logo Netsis ERP ile veri alışverişini NetOpenX REST servisleri ve SQL stored procedure’leri üzerinden kurdum.',
     N'Set up data exchange between internal applications and Logo Netsis ERP through NetOpenX REST services and SQL stored procedures.'),
    (1, 5,
     N'Yeni modüllerde de kullandığımız katmanlı yapıyı Repository ve Dependency Injection ile kurdum. Kullanıcıların erişebileceği ekran ve işlemleri rollerine göre tanımladım.',
     N'Set up the layered structure, built with Repository and Dependency Injection, that new modules also use. Defined which screens and actions users can access based on their roles.'),
    (1, 6,
     N'Yazılımdaki değişiklikleri takip etmek için sürüm yönetimi ve dokümantasyon modülü geliştirdim. REST API’lerini Swagger ile belgeledim.',
     N'Built a release management and documentation module to keep track of changes to the software. Documented the REST APIs with Swagger.'),

    -- Planet Yazılım
    (2, 1,
     N'Logo Netsis ERP projelerinde proje sorumlusu olarak çalıştım. Kurumsal müşteriler için ihtiyaç analizini, sistemin yapılandırılmasını ve canlıya geçişi yönettim.',
     N'Worked as project lead on Logo Netsis ERP projects. Managed requirements analysis, system configuration and go-live for corporate customers.'),
    (2, 2,
     N'Üretim müdürleriyle fabrikaları gezip üretim akışını yerinde inceledim. Hangi işlemleri ERP üzerinden takip edeceklerini birlikte belirledik. Netsis’i her fabrikanın çalışma biçimine göre yapılandırdım.',
     N'Toured factories with production managers to study the production flow on site. Together we decided which operations they would track in the ERP, and I configured Netsis to fit the way each factory works.'),
    (2, 3,
     N'Müşterilerin kendi verilerini analiz edebilmeleri için T-SQL ile ihtiyaçlarına özel raporlar geliştirdim. HTML ve CSS ile hazırladığım fatura şablonlarını ERP’ye entegre ettim.',
     N'Built custom T-SQL reports so customers could analyse their own data. Integrated invoice templates I built in HTML and CSS into the ERP.'),
    (2, 4,
     N'Diğer Logo ürünlerini de devreye aldım. Sunucu geçişlerinde ve teknik altyapı projelerinde görev aldım.',
     N'Also deployed other Logo products, and worked on server migrations and infrastructure projects.'),

    -- Metot
    (3, 1,
     N'Mali müşavirler ve bağımsız denetçilerle birlikte çalıştım. Muhasebe fişlerini Luca’da kaydettim.',
     N'Worked alongside certified accountants and independent auditors. Recorded accounting vouchers in Luca.'),
    (3, 2,
     N'Vergi dairesi, ticaret odası ve diğer resmî kurumlardaki işlemleri yürüttüm, ilgili evrakları takip ettim.',
     N'Handled transactions with the tax office, the chamber of commerce and other public bodies, and kept track of the related paperwork.'),
    (3, 3,
     N'Bugün muhasebe modülleri geliştirirken ve bunları ERP’ye bağlarken, burada öğrendiğim muhasebe süreçlerinden yararlanıyorum.',
     N'Today I draw on the accounting processes I learned there when I build accounting modules and connect them to the ERP.')
) AS v (ExperienceId, SortOrder, BodyTr, BodyEn)
CROSS APPLY (VALUES ('tr', v.BodyTr),
                    ('en', v.BodyEn)) AS t (LangCode, Body);

-- Projeler -------------------------------------------------------------------

INSERT INTO dbo.Project (ProjectId, Url, StartDate, EndDate, SortOrder)
VALUES (1, NULL,                          NULL,         NULL, 1),  -- Personel Geri Bildirim Sistemi
       (2, NULL,                          NULL,         NULL, 2),  -- Bakım Yönetimi
       (4, NULL,                          NULL,         NULL, 3),  -- Bambi Terminal (mobil terminal)
       (3, 'https://footballkitclub.com', '2026-07-01', NULL, 4);  -- Football Kit Club

INSERT INTO dbo.ProjectText (ProjectId, LangCode, Name, Context, Summary)
VALUES
(1, 'tr', N'Personel Geri Bildirim Sistemi', N'Bambi Yatak · Turquality',
 N'Turquality programı için çalışanların geri bildirimlerini iletebildiği, yönetimin de bu bildirimleri takip edip raporlayabildiği bir sistem geliştirdim. İlgili ekiplerle yaptığım ilk görüşmelerden sistemin devreye alınmasına kadar projeyi tek başıma yürüttüm. Bugün yaklaşık 1.000 çalışan sistemi aktif olarak kullanıyor.'),
(1, 'en', N'Staff Feedback System', N'Bambi Yatak · Turquality',
 N'I built a system for the Turquality programme where employees can submit feedback and management can track and report on it. I ran the project on my own, from the first meetings with the teams involved to going live. About 1,000 employees actively use it today.'),

(2, 'tr', N'Bakım Yönetimi', N'Bambi Yatak',
 N'Bakım ekibi, makinelerin yerini ve hangi parçanın ne zaman kullanıldığını Excel’de takip ediyordu. Bu takibi tek bir uygulamaya taşımak için modülü sıfırdan tasarlayıp geliştirdim. Ekip artık her makinenin konumunu ve o makinede kullanılan yedek parçaların geçmişini buradan görebiliyor.'),
(2, 'en', N'Maintenance Management', N'Bambi Yatak',
 N'The maintenance team used to track in Excel where each machine was and which part was used when. I designed and built this module from scratch to bring that tracking into a single application. The team can now see each machine’s location and the history of the spare parts used on it.'),

(4, 'tr', N'Bambi Terminal', N'Bambi Yatak · Mobil terminal',
 N'Fabrika ve depo çalışanlarının mobil terminallerde kullandığı bu uygulamayı tek başıma tasarladım, geliştirdim ve devreye aldım. Çalışanlar ambar girişi, şubeler arası mal kabulü, iade kabulü, yedek parça kaydı, ürün toplama, kamyon yükleme, depolar arası transfer ve stok sayımı işlemlerine aynı menüden erişebiliyor.

Terminal yönetimini de uygulamaya ekledim. Stok hareketlerinin stored procedure’ler üzerinden Logo Netsis ERP’ye aktarılmasını sağladım.'),
(4, 'en', N'Bambi Terminal', N'Bambi Yatak · Mobile terminal',
 N'I designed, built and deployed this app on my own; factory and warehouse staff use it on mobile terminals. From a single menu they can handle goods receipt, receiving from other branches, returns, spare part entry, order picking, truck loading, transfers between warehouses and stock counts.

I also added terminal management to the app, and set up stock movements to be posted to Logo Netsis ERP through stored procedures.'),

(3, 'tr', N'Football Kit Club', N'Kişisel proje',
 N'Futbol formalarına ilgi duyanları bir araya getirmek için Football Kit Club’ı kurdum. Kendim tasarlayıp geliştirdiğim platformu Türkçe ve İngilizce olarak yayına aldım. Sitenin arama sonuçlarında daha görünür olması için SEO çalışmalarını da yürütüyorum.

Site Cloudflare Workers, D1 ve R2 üzerinde çalışıyor. Kod tabanını app, domain ve infra katmanlarına ayırdım. Yönetim panelini geliştirdim ve kullanıcıların erişimini rol ve izinlerine göre düzenledim. Üyelikte Google OAuth ve e-posta doğrulaması kullandım. Güvenlik için Turnstile, istek sınırlama ve HTTP güvenlik başlıklarını ekledim.

GitHub’a her kod gönderdiğimde Vitest testleri, lint ve tip kontrolleri GitHub Actions üzerinden otomatik çalışıyor.'),
(3, 'en', N'Football Kit Club', N'Personal project',
 N'I started Football Kit Club to bring together people who love football kits. I designed and built the platform myself and launched it in Turkish and English. I also handle its SEO so the site shows up better in search results.

The site runs on Cloudflare Workers, D1 and R2. I split the codebase into app, domain and infra layers, built the admin panel and set up user access by role and permission. Sign-up uses Google OAuth and email verification. For security I added Turnstile, rate limiting and HTTP security headers.

Every time I push code to GitHub, Vitest tests, lint and type checks run automatically in GitHub Actions.');

INSERT INTO dbo.ProjectTag (ProjectId, SortOrder, Tag)
VALUES (1, 1, N'ASP.NET Core Web API'),
       (1, 2, N'React'),
       (1, 3, N'Dapper'),
       (1, 4, N'MS SQL Server'),

       (2, 1, N'ASP.NET Core Web API'),
       (2, 2, N'React'),
       (2, 3, N'MS SQL Server'),

       (4, 1, N'ASP.NET Core Web API'),
       (4, 2, N'Stored procedure'),
       (4, 3, N'Logo Netsis ERP'),

       (3, 1, N'Next.js'),
       (3, 2, N'TypeScript'),
       (3, 3, N'Cloudflare Workers'),
       (3, 4, N'D1'),
       (3, 5, N'R2'),
       (3, 6, N'Drizzle ORM'),
       (3, 7, N'Vitest'),
       (3, 8, N'GitHub Actions');

-- Yetkinlikler ---------------------------------------------------------------

INSERT INTO dbo.SkillGroup (SkillGroupId, SortOrder)
VALUES (1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 6), (7, 7), (8, 8);

INSERT INTO dbo.SkillGroupText (SkillGroupId, LangCode, Name, Note)
SELECT v.SkillGroupId, t.LangCode, t.Name, t.Note
FROM (VALUES
    (1, N'Backend',              NULL,                          NULL, NULL),
    (2, N'Veritabanı',           N'Database',                   NULL, NULL),
    (3, N'Frontend',             NULL,                          NULL, NULL),
    (4, N'Mimari ve güvenlik',   N'Architecture and security',  NULL, NULL),
    (5, N'ERP ve entegrasyon',   N'ERP and integration',        NULL, NULL),
    (6, N'DevOps ve test',       N'DevOps and testing',         NULL, NULL),
    (7, N'Araçlar',              N'Tools',
        N'Kod, SQL ve testlerde Claude Code kullanıyor, çıktıları doğruluk ve güvenlik açısından inceliyorum.',
        N'I use Claude Code for code, SQL and tests, and review its output for correctness and security.'),
    (8, N'Temel düzeyde',        N'Familiar with',              NULL, NULL)
) AS v (SkillGroupId, NameTr, NameEn, NoteTr, NoteEn)
CROSS APPLY (VALUES ('tr', v.NameTr, v.NoteTr),
                    ('en', COALESCE(v.NameEn, v.NameTr), v.NoteEn)) AS t (LangCode, Name, Note);

INSERT INTO dbo.Skill (SkillGroupId, LangCode, SortOrder, Name)
SELECT v.SkillGroupId, t.LangCode, v.SortOrder, t.Name
FROM (VALUES
    (1, 1, N'C#',                        NULL),
    (1, 2, N'.NET',                      NULL),
    (1, 3, N'ASP.NET Core Web API',      NULL),
    (1, 4, N'RESTful servisler',         N'RESTful services'),
    (1, 5, N'async/await',               NULL),
    (1, 6, N'Entity Framework Core',     NULL),
    (1, 7, N'Dapper',                    NULL),

    (2, 1, N'MS SQL Server',             NULL),
    (2, 2, N'T-SQL',                     NULL),
    (2, 3, N'stored procedure',          NULL),
    (2, 4, N'indeksleme',                N'indexing'),
    (2, 5, N'sorgu optimizasyonu',       N'query optimization'),
    (2, 6, N'veritabanı tasarımı',       N'database design'),
    (2, 7, N'SQLite (Cloudflare D1)',    NULL),
    (2, 8, N'Drizzle ORM',               NULL),

    (3, 1, N'JavaScript',                NULL),
    (3, 2, N'TypeScript',                NULL),
    (3, 3, N'React',                     NULL),
    (3, 4, N'Next.js',                   NULL),
    (3, 5, N'HTML5',                     NULL),
    (3, 6, N'CSS3',                      NULL),

    (4, 1, N'Katmanlı mimari',           N'Layered architecture'),
    (4, 2, N'OOP',                       NULL),
    (4, 3, N'Repository',                NULL),
    (4, 4, N'Dependency Injection',      NULL),
    (4, 5, N'rol ve izin bazlı yetkilendirme', N'role- and permission-based authorization'),
    (4, 6, N'rate limiting',             NULL),
    (4, 7, N'HTTP güvenlik başlıkları',  N'HTTP security headers'),

    (5, 1, N'Logo Netsis ERP',           NULL),
    (5, 2, N'NetOpenX REST',             NULL),
    (5, 3, N'web servisleri',            N'web services'),

    (6, 1, N'Git',                       NULL),
    (6, 2, N'GitHub Actions',            NULL),
    (6, 3, N'IIS',                       NULL),
    (6, 4, N'Cloudflare Workers',        NULL),
    (6, 5, N'Vitest',                    NULL),

    (7, 1, N'Visual Studio',             NULL),
    (7, 2, N'Swagger',                   NULL),
    (7, 3, N'Postman',                   NULL),
    (7, 4, N'Claude Code',               NULL),
    (7, 5, N'ChatGPT',                   NULL),

    (8, 1, N'Docker',                    NULL),
    (8, 2, N'Redis',                     NULL),
    (8, 3, N'RabbitMQ',                  NULL),
    (8, 4, N'MongoDB',                   NULL),
    (8, 5, N'xUnit',                     NULL),
    (8, 6, N'SOAP',                      NULL),
    (8, 7, N'WCF',                       NULL)
) AS v (SkillGroupId, SortOrder, NameTr, NameEn)
CROSS APPLY (VALUES ('tr', v.NameTr),
                    ('en', COALESCE(v.NameEn, v.NameTr))) AS t (LangCode, Name);

-- Eğitim ---------------------------------------------------------------------

INSERT INTO dbo.Education (EducationId, StartYear, EndYear, SortOrder)
VALUES (1, 2022, 2026, 1),  -- Atatürk Üniversitesi
       (2, 2017, 2021, 2),  -- İzmir Demokrasi Üniversitesi
       (3, NULL, 2021, 3);  -- Anadolu Üniversitesi

INSERT INTO dbo.EducationText (EducationId, LangCode, School, Degree, Note)
VALUES (1, 'tr', N'Atatürk Üniversitesi', N'Bilgisayar Programcılığı, Ön Lisans',
        N'GNO 3,05 / 4,00 · Onur Belgesi (2022–2023 Bahar)'),
       (1, 'en', N'Atatürk University', N'Associate Degree, Computer Programming',
        N'GPA 3.05 / 4.00 · Honour certificate (Spring 2022–2023)'),
       (2, 'tr', N'İzmir Demokrasi Üniversitesi', N'İşletme, Lisans', NULL),
       (2, 'en', N'İzmir Democracy University', N'Bachelor’s Degree, Business Administration', NULL),
       (3, 'tr', N'Anadolu Üniversitesi', N'Web Tasarımı ve Kodlama, Ön Lisans', NULL),
       (3, 'en', N'Anadolu University', N'Associate Degree, Web Design and Coding', NULL);

-- Sertifikalar ---------------------------------------------------------------

INSERT INTO dbo.Certificate (CertificateId, IssuedOn, SortOrder)
VALUES (1, '2026-07-01', 1),
       (2, '2026-01-01', 2),
       (3, '2025-12-01', 3),
       (4, '2023-03-01', 4),
       (5, NULL,         5),
       (6, NULL,         6),
       (7, '2022-11-01', 7);

INSERT INTO dbo.CertificateText (CertificateId, LangCode, Name, Issuer)
SELECT v.CertificateId, t.LangCode, t.Name, t.Issuer
FROM (VALUES
    (1, N'Yapay Zekâ ve Makine Öğrenmesi',              N'Artificial Intelligence and Machine Learning',
        N'YÖK',                                          NULL),
    (2, N'Siber Güvenlik ve Kişisel Verilerin Korunması', N'Cyber Security and Personal Data Protection',
        N'İzmir Ticaret Borsası',                        N'İzmir Commodity Exchange'),
    (3, N'C# ile Algoritma ve Programlama',             N'Algorithms and Programming with C#',
        N'Turkcell Geleceği Yazanlar',                   NULL),
    (4, N'Logo Netsis 3 Enterprise',                    NULL,
        N'Logo Yazılım',                                 NULL),
    (5, N'Logo Netsis 3 Bordro',                        N'Logo Netsis 3 Payroll',
        N'Logo Yazılım',                                 NULL),
    (6, N'Logo Mind Insight Temel Seviye',              N'Logo Mind Insight Fundamentals',
        N'Logo Yazılım',                                 NULL),
    (7, N'SQL Veritabanı Geliştirme ve T-SQL ile Veri Sorgulama', N'SQL Database Development and Querying Data with T-SQL',
        N'Microsoft',                                    NULL)
) AS v (CertificateId, NameTr, NameEn, IssuerTr, IssuerEn)
CROSS APPLY (VALUES ('tr', v.NameTr, v.IssuerTr),
                    ('en', COALESCE(v.NameEn, v.NameTr), COALESCE(v.IssuerEn, v.IssuerTr))) AS t (LangCode, Name, Issuer);

COMMIT TRANSACTION;
GO
