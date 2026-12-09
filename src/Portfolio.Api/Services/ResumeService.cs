using System.Globalization;
using Portfolio.Api.Contracts;
using Portfolio.Api.Data;

namespace Portfolio.Api.Services;

public interface IResumeService
{
    /// <summary>Desteklenmeyen dilde ya da içerik yoksa null döner.</summary>
    Task<ResumeResponse?> GetAsync(string language, CancellationToken cancellationToken = default);
}

public sealed class ResumeService(IResumeRepository repository) : IResumeService
{
    private static readonly Dictionary<string, PeriodFormatter> Formatters = new()
    {
        ["tr"] = new PeriodFormatter(CultureInfo.GetCultureInfo("tr-TR"), "Devam ediyor"),
        ["en"] = new PeriodFormatter(CultureInfo.GetCultureInfo("en-US"), "Present"),
    };

    public static IReadOnlyCollection<string> SupportedLanguages => Formatters.Keys;

    public async Task<ResumeResponse?> GetAsync(string language, CancellationToken cancellationToken = default)
    {
        var lang = language.Trim().ToLowerInvariant();
        if (!Formatters.TryGetValue(lang, out var period))
        {
            return null;
        }

        var data = await repository.GetAsync(lang, cancellationToken);
        if (data is null)
        {
            return null;
        }

        var highlights = data.Highlights.ToLookup(h => h.ExperienceId, h => h.Body);
        var tags = data.ProjectTags.ToLookup(t => t.ProjectId, t => t.Tag);
        var skills = data.Skills.ToLookup(s => s.SkillGroupId, s => s.Name);

        return new ResumeResponse(
            lang,
            MapProfile(data.Profile),
            data.Experiences
                .Select(e => new ExperienceDto(
                    e.Company,
                    e.Position,
                    e.City,
                    period.Range(ToDate(e.StartDate), ToDate(e.EndDate)),
                    highlights[e.ExperienceId].ToList()))
                .ToList(),
            data.Projects
                .Select(p => new ProjectDto(
                    p.Name,
                    p.Context,
                    SplitParagraphs(p.Summary),
                    p.Url,
                    p.StartDate is { } start ? period.Range(ToDate(start), ToDate(p.EndDate)) : null,
                    tags[p.ProjectId].ToList()))
                .ToList(),
            data.SkillGroups
                .Select(g => new SkillGroupDto(g.Name, skills[g.SkillGroupId].ToList(), g.Note))
                .ToList(),
            data.Education
                .Select(e => new EducationDto(e.School, e.Degree, e.Note, period.Years(e.StartYear, e.EndYear)))
                .ToList(),
            data.Certificates
                .Select(c => new CertificateDto(c.Name, c.Issuer, c.IssuedOn is { } issued ? period.Month(ToDate(issued)) : null))
                .ToList());
    }

    private static ProfileDto MapProfile(ProfileRow profile) => new(
        profile.FullName,
        profile.Headline,
        profile.Focus.Split('·', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries),
        profile.Location,
        SplitParagraphs(profile.Summary),
        profile.Email,
        profile.GitHubUrl,
        profile.LinkedInUrl);

    // Profil özeti ve proje açıklaması veritabanında tek alan; paragraflar arasında boş satır var.
    private static IReadOnlyList<string> SplitParagraphs(string text) =>
        text.ReplaceLineEndings("\n")
            .Split("\n\n", StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .ToList();

    private static DateOnly ToDate(DateTime value) => DateOnly.FromDateTime(value);

    private static DateOnly? ToDate(DateTime? value) => value is { } v ? DateOnly.FromDateTime(v) : null;
}
