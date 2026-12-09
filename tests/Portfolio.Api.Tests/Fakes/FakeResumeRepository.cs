using Portfolio.Api.Data;

namespace Portfolio.Api.Tests.Fakes;

/// <summary>Veritabanı olmadan servis ve API testleri için sabit içerik döner.</summary>
public sealed class FakeResumeRepository : IResumeRepository
{
    public List<string> RequestedLanguages { get; } = [];

    public Task<ResumeData?> GetAsync(string langCode, CancellationToken cancellationToken = default)
    {
        RequestedLanguages.Add(langCode);
        return Task.FromResult(langCode is "tr" or "en" ? Sample(langCode) : null);
    }

    public static ResumeData Sample(string langCode) => new(
        new ProfileRow
        {
            FullName = "Deneme Kişi",
            Email = "deneme@example.com",
            GitHubUrl = "https://github.com/deneme",
            Headline = langCode == "tr" ? "Yazılım Geliştirici" : "Software Developer",
            Focus = ".NET · MS SQL ·  ERP ",
            Location = "İzmir",
            Summary = "Birinci paragraf.\r\n\r\nİkinci paragraf.",
        },
        [
            new ExperienceRow { ExperienceId = 1, Company = "Şirket A", Position = "Geliştirici", City = "İzmir", StartDate = new(2024, 8, 1) },
            new ExperienceRow { ExperienceId = 2, Company = "Şirket B", Position = "Destek Uzmanı", StartDate = new(2022, 1, 1), EndDate = new(2024, 8, 1) },
        ],
        [
            new HighlightRow { ExperienceId = 1, Body = "a1" },
            new HighlightRow { ExperienceId = 1, Body = "a2" },
            new HighlightRow { ExperienceId = 2, Body = "b1" },
        ],
        [
            new ProjectRow { ProjectId = 10, Name = "Kişisel Proje", Context = "Kişisel", Summary = "Birinci paragraf.\n\nİkinci paragraf.", Url = "https://example.com", StartDate = new(2026, 7, 1) },
            new ProjectRow { ProjectId = 20, Name = "İç Proje", Context = "Şirket A", Summary = "Özet" },
        ],
        [
            new ProjectTagRow { ProjectId = 10, Tag = "C#" },
            new ProjectTagRow { ProjectId = 10, Tag = "MS SQL Server" },
        ],
        [new SkillGroupRow { SkillGroupId = 1, Name = "Backend", Note = "Not" }],
        [
            new SkillRow { SkillGroupId = 1, Name = "C#" },
            new SkillRow { SkillGroupId = 1, Name = ".NET" },
        ],
        [
            new EducationRow { School = "Üniversite", Degree = "Ön Lisans", StartYear = 2022, EndYear = 2026 },
            new EducationRow { School = "Açıköğretim", Degree = "Ön Lisans", EndYear = 2021 },
        ],
        [
            new CertificateRow { Name = "C# ile Programlama", Issuer = "Kurum", IssuedOn = new(2025, 12, 1) },
            new CertificateRow { Name = "Tarihsiz Sertifika", Issuer = "Kurum" },
        ]);
}
