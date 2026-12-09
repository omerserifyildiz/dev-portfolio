namespace Portfolio.Api.Contracts;

// GET /api/resume/{lang} cevabı. Ön yüz (wwwroot/js/render.js) bu yapıyı okur.

public sealed record ResumeResponse(
    string Language,
    ProfileDto Profile,
    IReadOnlyList<ExperienceDto> Experience,
    IReadOnlyList<ProjectDto> Projects,
    IReadOnlyList<SkillGroupDto> Skills,
    IReadOnlyList<EducationDto> Education,
    IReadOnlyList<CertificateDto> Certificates);

public sealed record ProfileDto(
    string FullName,
    string Headline,
    IReadOnlyList<string> Focus,
    string Location,
    IReadOnlyList<string> Summary,
    string Email,
    string? GitHubUrl,
    string? LinkedInUrl);

public sealed record ExperienceDto(
    string Company,
    string Position,
    string? City,
    string Period,
    IReadOnlyList<string> Highlights);

public sealed record ProjectDto(
    string Name,
    string Context,
    IReadOnlyList<string> Summary,
    string? Url,
    string? Period,
    IReadOnlyList<string> Tags);

public sealed record SkillGroupDto(string Name, IReadOnlyList<string> Items, string? Note);

public sealed record EducationDto(string School, string Degree, string? Note, string Period);

public sealed record CertificateDto(string Name, string Issuer, string? Issued);
