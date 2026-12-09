using Portfolio.Api.Data;
using Portfolio.Api.Services;
using Portfolio.Api.Tests.Fakes;

namespace Portfolio.Api.Tests;

public sealed class ResumeServiceTests
{
    private readonly FakeResumeRepository _repository = new();
    private readonly ResumeService _service;

    public ResumeServiceTests() => _service = new ResumeService(_repository);

    [Theory]
    [InlineData("de")]
    [InlineData("")]
    [InlineData("tre")]
    public async Task Unsupported_language_returns_null_without_querying_database(string language)
    {
        var result = await _service.GetAsync(language);

        Assert.Null(result);
        Assert.Empty(_repository.RequestedLanguages);
    }

    [Fact]
    public async Task Language_is_normalized_before_querying()
    {
        var result = await _service.GetAsync(" TR ");

        Assert.NotNull(result);
        Assert.Equal("tr", result.Language);
        Assert.Equal(["tr"], _repository.RequestedLanguages);
    }

    [Fact]
    public async Task Returns_null_when_repository_has_no_content()
    {
        var service = new ResumeService(new EmptyRepository());

        Assert.Null(await service.GetAsync("tr"));
    }

    [Theory]
    [InlineData("tr", "Ağu 2024 – Devam ediyor", "Oca 2022 – Ağu 2024")]
    [InlineData("en", "Aug 2024 – Present", "Jan 2022 – Aug 2024")]
    public async Task Experience_periods_are_formatted_per_language(string language, string ongoing, string closed)
    {
        var result = await _service.GetAsync(language);

        Assert.Equal([ongoing, closed], result!.Experience.Select(e => e.Period));
    }

    [Fact]
    public async Task Focus_is_split_into_items()
    {
        var result = await _service.GetAsync("tr");

        Assert.Equal([".NET", "MS SQL", "ERP"], result!.Profile.Focus);
    }

    [Fact]
    public async Task Highlights_are_grouped_under_their_experience_in_order()
    {
        var result = await _service.GetAsync("tr");

        Assert.Equal(["a1", "a2"], result!.Experience[0].Highlights);
        Assert.Equal(["b1"], result.Experience[1].Highlights);
    }

    [Fact]
    public async Task Summary_is_split_into_paragraphs()
    {
        var result = await _service.GetAsync("tr");

        Assert.Equal(["Birinci paragraf.", "İkinci paragraf."], result!.Profile.Summary);
    }

    [Fact]
    public async Task Projects_get_tags_and_period_only_when_dated()
    {
        var result = await _service.GetAsync("tr");

        var dated = result!.Projects[0];
        Assert.Equal("Tem 2026 – Devam ediyor", dated.Period);
        Assert.Equal(["C#", "MS SQL Server"], dated.Tags);

        var undated = result.Projects[1];
        Assert.Null(undated.Period);
        Assert.Empty(undated.Tags);
    }

    [Fact]
    public async Task Project_summary_is_split_into_paragraphs()
    {
        var result = await _service.GetAsync("tr");

        Assert.Equal(["Birinci paragraf.", "İkinci paragraf."], result!.Projects[0].Summary);
        Assert.Equal(["Özet"], result.Projects[1].Summary);
    }

    [Fact]
    public async Task Skills_are_grouped()
    {
        var result = await _service.GetAsync("en");

        var group = Assert.Single(result!.Skills);
        Assert.Equal("Backend", group.Name);
        Assert.Equal(["C#", ".NET"], group.Items);
        Assert.Equal("Not", group.Note);
    }

    [Fact]
    public async Task Education_shows_year_range_or_single_year()
    {
        var result = await _service.GetAsync("tr");

        Assert.Equal(["2022 – 2026", "2021"], result!.Education.Select(e => e.Period));
    }

    [Fact]
    public async Task Certificate_date_is_optional()
    {
        var result = await _service.GetAsync("tr");

        Assert.Equal(["Ara 2025", null], result!.Certificates.Select(c => c.Issued));
    }

    private sealed class EmptyRepository : IResumeRepository
    {
        public Task<ResumeData?> GetAsync(string langCode, CancellationToken cancellationToken = default) =>
            Task.FromResult<ResumeData?>(null);
    }
}
