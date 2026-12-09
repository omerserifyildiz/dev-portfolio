namespace Portfolio.Api.Data;

// dbo.usp_Resume_GetByLanguage'ın döndürdüğü satırlar.
// Dapper kolonları isimle eşlediği için property adları SELECT listesindekilerle aynı olmalı.

public sealed class ProfileRow
{
    public string FullName { get; init; } = "";
    public string Email { get; init; } = "";
    public string? GitHubUrl { get; init; }
    public string? LinkedInUrl { get; init; }
    public string Headline { get; init; } = "";
    public string Focus { get; init; } = "";
    public string Location { get; init; } = "";
    public string Summary { get; init; } = "";
}

public sealed class ExperienceRow
{
    public int ExperienceId { get; init; }
    public string Company { get; init; } = "";
    public string Position { get; init; } = "";
    public string? City { get; init; }
    public DateTime StartDate { get; init; }
    public DateTime? EndDate { get; init; }
}

public sealed class HighlightRow
{
    public int ExperienceId { get; init; }
    public string Body { get; init; } = "";
}

public sealed class ProjectRow
{
    public int ProjectId { get; init; }
    public string Name { get; init; } = "";
    public string Context { get; init; } = "";
    public string Summary { get; init; } = "";
    public string? Url { get; init; }
    public DateTime? StartDate { get; init; }
    public DateTime? EndDate { get; init; }
}

public sealed class ProjectTagRow
{
    public int ProjectId { get; init; }
    public string Tag { get; init; } = "";
}

public sealed class SkillGroupRow
{
    public int SkillGroupId { get; init; }
    public string Name { get; init; } = "";
    public string? Note { get; init; }
}

public sealed class SkillRow
{
    public int SkillGroupId { get; init; }
    public string Name { get; init; } = "";
}

public sealed class EducationRow
{
    public string School { get; init; } = "";
    public string Degree { get; init; } = "";
    public string? Note { get; init; }
    public short? StartYear { get; init; }
    public short EndYear { get; init; }
}

public sealed class CertificateRow
{
    public string Name { get; init; } = "";
    public string Issuer { get; init; } = "";
    public DateTime? IssuedOn { get; init; }
}

/// <summary>Bir dil için saklı yordamdan okunan ham içeriğin tamamı.</summary>
public sealed record ResumeData(
    ProfileRow Profile,
    IReadOnlyList<ExperienceRow> Experiences,
    IReadOnlyList<HighlightRow> Highlights,
    IReadOnlyList<ProjectRow> Projects,
    IReadOnlyList<ProjectTagRow> ProjectTags,
    IReadOnlyList<SkillGroupRow> SkillGroups,
    IReadOnlyList<SkillRow> Skills,
    IReadOnlyList<EducationRow> Education,
    IReadOnlyList<CertificateRow> Certificates);
