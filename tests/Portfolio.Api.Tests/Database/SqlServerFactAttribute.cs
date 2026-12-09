namespace Portfolio.Api.Tests.Database;

/// <summary>
/// Gerçek SQL Server isteyen testler. PORTFOLIO_TEST_DB ortam değişkeni yoksa atlanır;
/// CI'da SQL Server container'ına, lokalde LocalDB'ye yönlendirilebilir.
/// </summary>
public sealed class SqlServerFactAttribute : FactAttribute
{
    public const string EnvironmentVariable = "PORTFOLIO_TEST_DB";

    public static string? ConnectionString => Environment.GetEnvironmentVariable(EnvironmentVariable);

    public SqlServerFactAttribute()
    {
        if (string.IsNullOrWhiteSpace(ConnectionString))
        {
            Skip = $"{EnvironmentVariable} tanımlı değil, SQL Server testi atlandı.";
        }
    }
}
