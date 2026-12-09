using Portfolio.Api.Data;
using Portfolio.Api.Services;
using Portfolio.Database;

namespace Portfolio.Api.Tests.Database;

/// <summary>Scriptleri test veritabanına kurar; ortam değişkeni yoksa hiçbir şey yapmaz.</summary>
public sealed class SqlServerFixture : IAsyncLifetime
{
    public async Task InitializeAsync()
    {
        if (SqlServerFactAttribute.ConnectionString is { Length: > 0 } connectionString)
        {
            await new DatabaseDeployer(connectionString).DeployAsync();
        }
    }

    public Task DisposeAsync() => Task.CompletedTask;
}

public sealed class ResumeRepositoryTests : IClassFixture<SqlServerFixture>
{
    private static ResumeRepository CreateRepository() =>
        new(new SqlConnectionFactory(SqlServerFactAttribute.ConnectionString!));

    [SqlServerFact]
    public async Task Stored_procedure_returns_all_sections()
    {
        var data = await CreateRepository().GetAsync("tr");

        Assert.NotNull(data);
        Assert.Equal("Ömer Şerif Yıldız", data.Profile.FullName);
        Assert.NotEmpty(data.Profile.Focus);
        Assert.NotEmpty(data.Experiences);
        Assert.NotEmpty(data.Highlights);
        Assert.NotEmpty(data.Projects);
        Assert.NotEmpty(data.ProjectTags);
        Assert.NotEmpty(data.SkillGroups);
        Assert.NotEmpty(data.Skills);
        Assert.NotEmpty(data.Education);
        Assert.NotEmpty(data.Certificates);
    }

    [SqlServerFact]
    public async Task Unknown_language_returns_null()
    {
        Assert.Null(await CreateRepository().GetAsync("de"));
    }

    // Saklı yordam metinleri dile göre INNER JOIN ile aldığı için çevirisi unutulan bir kayıt
    // o dilde sessizce kaybolur. Bu test seed'deki eksik çeviriyi yakalıyor.
    [SqlServerFact]
    public async Task Every_item_exists_in_both_languages()
    {
        var repository = CreateRepository();
        var tr = await repository.GetAsync("tr");
        var en = await repository.GetAsync("en");

        Assert.NotNull(tr);
        Assert.NotNull(en);
        Assert.Equal(tr.Experiences.Select(e => e.ExperienceId), en.Experiences.Select(e => e.ExperienceId));
        Assert.Equal(CountBy(tr.Highlights, h => h.ExperienceId), CountBy(en.Highlights, h => h.ExperienceId));
        Assert.Equal(tr.Projects.Select(p => p.ProjectId), en.Projects.Select(p => p.ProjectId));
        Assert.Equal(tr.SkillGroups.Select(g => g.SkillGroupId), en.SkillGroups.Select(g => g.SkillGroupId));
        Assert.Equal(tr.SkillGroups.Select(g => g.Note is null), en.SkillGroups.Select(g => g.Note is null));
        Assert.Equal(CountBy(tr.Skills, s => s.SkillGroupId), CountBy(en.Skills, s => s.SkillGroupId));
        Assert.Equal(tr.Education.Count, en.Education.Count);
        Assert.Equal(tr.Certificates.Count, en.Certificates.Count);
    }

    [SqlServerFact]
    public async Task Service_formats_real_content()
    {
        var service = new ResumeService(CreateRepository());

        var resume = await service.GetAsync("tr");

        Assert.NotNull(resume);
        Assert.Equal("Bambi Yatak", resume.Experience[0].Company);
        Assert.Equal("Ağu 2024 – Devam ediyor", resume.Experience[0].Period);
        Assert.Equal(2, resume.Profile.Summary.Count);
    }

    private static Dictionary<int, int> CountBy<T>(IEnumerable<T> items, Func<T, int> key) =>
        items.GroupBy(key).ToDictionary(g => g.Key, g => g.Count());
}
