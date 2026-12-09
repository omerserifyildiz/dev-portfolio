using System.Data;
using Dapper;

namespace Portfolio.Api.Data;

public interface IResumeRepository
{
    /// <summary>Verilen dildeki içeriği döner; o dilde profil yoksa null.</summary>
    Task<ResumeData?> GetAsync(string langCode, CancellationToken cancellationToken = default);
}

public sealed class ResumeRepository(IDbConnectionFactory connectionFactory) : IResumeRepository
{
    public async Task<ResumeData?> GetAsync(string langCode, CancellationToken cancellationToken = default)
    {
        // Kolon CHAR(2) olduğu için parametreyi de sabit uzunluklu ANSI gönderiyoruz;
        // NVARCHAR gitse SQL Server her satırda örtük dönüşüm yapardı.
        var parameters = new DynamicParameters();
        parameters.Add("@LangCode", new DbString { Value = langCode, IsAnsi = true, IsFixedLength = true, Length = 2 });

        var command = new CommandDefinition(
            "dbo.usp_Resume_GetByLanguage",
            parameters,
            commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);

        await using var connection = connectionFactory.Create();
        await connection.OpenAsync(cancellationToken);

        // Result set sırası saklı yordamdaki sırayla aynı.
        await using var results = await connection.QueryMultipleAsync(command);

        var profile = await results.ReadSingleOrDefaultAsync<ProfileRow>();
        if (profile is null)
        {
            return null;
        }

        var experiences = (await results.ReadAsync<ExperienceRow>()).AsList();
        var highlights = (await results.ReadAsync<HighlightRow>()).AsList();
        var projects = (await results.ReadAsync<ProjectRow>()).AsList();
        var projectTags = (await results.ReadAsync<ProjectTagRow>()).AsList();
        var skillGroups = (await results.ReadAsync<SkillGroupRow>()).AsList();
        var skills = (await results.ReadAsync<SkillRow>()).AsList();
        var education = (await results.ReadAsync<EducationRow>()).AsList();
        var certificates = (await results.ReadAsync<CertificateRow>()).AsList();

        return new ResumeData(profile, experiences, highlights, projects, projectTags,
            skillGroups, skills, education, certificates);
    }
}
