using System.Net;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Portfolio.Api.Data;
using Portfolio.Api.Tests.Fakes;

namespace Portfolio.Api.Tests;

public sealed class ResumeApiTests(ResumeApiTests.ApiFactory factory) : IClassFixture<ResumeApiTests.ApiFactory>
{
    private readonly HttpClient _client = factory.CreateClient();

    [Theory]
    [InlineData("/api/resume/tr")]
    [InlineData("/api/resume/tr.json")]
    public async Task Get_returns_resume_with_and_without_json_extension(string url)
    {
        var response = await _client.GetAsync(url);

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("application/json", response.Content.Headers.ContentType?.MediaType);

        using var json = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        Assert.Equal("tr", json.RootElement.GetProperty("language").GetString());
        Assert.Equal("Deneme Kişi", json.RootElement.GetProperty("profile").GetProperty("fullName").GetString());
    }

    [Theory]
    [InlineData("/api/resume/de")]
    [InlineData("/api/resume/de.json")]
    [InlineData("/api/resume/tr.xml")]
    public async Task Unknown_language_or_format_returns_404(string url)
    {
        var response = await _client.GetAsync(url);

        Assert.Equal(HttpStatusCode.NotFound, response.StatusCode);
    }

    [Fact]
    public async Task Turkish_characters_are_not_escaped_in_json()
    {
        var body = await _client.GetStringAsync("/api/resume/tr.json");

        // Kaçırılsaydı ham metinde İ harfi yerine u0130 kaçış dizisi görünürdü.
        Assert.Contains("\"location\":\"İzmir\"", body, StringComparison.Ordinal);
    }

    [Fact]
    public async Task Root_serves_the_frontend()
    {
        var response = await _client.GetAsync("/");

        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        Assert.Equal("text/html", response.Content.Headers.ContentType?.MediaType);
        Assert.Contains("id=\"resume\"", await response.Content.ReadAsStringAsync());
    }

    public sealed class ApiFactory : WebApplicationFactory<Program>
    {
        protected override void ConfigureWebHost(IWebHostBuilder builder)
        {
            builder.UseEnvironment("Testing");
            builder.ConfigureServices(services =>
            {
                services.RemoveAll<IResumeRepository>();
                services.AddSingleton<IResumeRepository, FakeResumeRepository>();
            });
        }
    }
}
