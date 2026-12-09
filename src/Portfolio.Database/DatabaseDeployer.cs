using System.Text.RegularExpressions;
using Microsoft.Data.SqlClient;

namespace Portfolio.Database;

/// <summary>
/// Scripts klasöründeki .sql dosyalarını isim sırasıyla çalıştırır, veritabanı yoksa önce oluşturur.
/// Scriptler tekrar çalıştırılabilir yazıldığı için her çalıştırmada şema ve içerik baştan kurulur.
/// </summary>
public sealed partial class DatabaseDeployer
{
    private const int MaxConnectAttempts = 30;

    private readonly string _connectionString;
    private readonly string _scriptsDirectory;
    private readonly Action<string> _log;

    public DatabaseDeployer(string connectionString, string? scriptsDirectory = null, Action<string>? log = null)
    {
        _connectionString = connectionString;
        _scriptsDirectory = scriptsDirectory ?? Path.Combine(AppContext.BaseDirectory, "Scripts");
        _log = log ?? (_ => { });
    }

    public async Task DeployAsync(CancellationToken cancellationToken = default)
    {
        var builder = new SqlConnectionStringBuilder(_connectionString);
        if (string.IsNullOrWhiteSpace(builder.InitialCatalog))
        {
            throw new InvalidOperationException("Bağlantı cümlesinde Database belirtilmeli.");
        }

        await CreateDatabaseIfMissingAsync(builder, cancellationToken);

        await using var connection = new SqlConnection(_connectionString);
        await connection.OpenAsync(cancellationToken);

        foreach (var file in Directory.GetFiles(_scriptsDirectory, "*.sql").Order(StringComparer.Ordinal))
        {
            _log($"  {Path.GetFileName(file)}");
            var script = await File.ReadAllTextAsync(file, cancellationToken);

            foreach (var batch in SplitBatches(script))
            {
                await using var command = new SqlCommand(batch, connection) { CommandTimeout = 120 };
                await command.ExecuteNonQueryAsync(cancellationToken);
            }
        }
    }

    /// <summary>SSMS ve sqlcmd'deki gibi, tek başına satırda duran GO ile batch'lere böler.</summary>
    public static IReadOnlyList<string> SplitBatches(string script) =>
        GoSeparator()
            .Split(script)
            .Where(batch => !string.IsNullOrWhiteSpace(batch))
            .ToList();

    private async Task CreateDatabaseIfMissingAsync(SqlConnectionStringBuilder builder, CancellationToken cancellationToken)
    {
        var master = new SqlConnectionStringBuilder(builder.ConnectionString) { InitialCatalog = "master" };
        await using var connection = await OpenWithRetryAsync(master.ConnectionString, cancellationToken);

        // CREATE DATABASE parametre kabul etmediği için adı sunucu tarafında QUOTENAME ile kaçırıyoruz.
        const string sql = """
            IF DB_ID(@name) IS NULL
            BEGIN
                DECLARE @statement NVARCHAR(300) = N'CREATE DATABASE ' + QUOTENAME(@name);
                EXEC (@statement);
            END
            """;

        await using var command = new SqlCommand(sql, connection);
        command.Parameters.Add(new SqlParameter("@name", System.Data.SqlDbType.NVarChar, 128) { Value = builder.InitialCatalog });
        await command.ExecuteNonQueryAsync(cancellationToken);
    }

    // CI'da SQL Server container'ı açılırken ilk birkaç saniye bağlantıyı reddediyor.
    private async Task<SqlConnection> OpenWithRetryAsync(string connectionString, CancellationToken cancellationToken)
    {
        for (var attempt = 1; ; attempt++)
        {
            var connection = new SqlConnection(connectionString);
            try
            {
                await connection.OpenAsync(cancellationToken);
                return connection;
            }
            catch (SqlException) when (attempt < MaxConnectAttempts)
            {
                await connection.DisposeAsync();
                _log($"SQL Server'a bağlanılamadı, tekrar denenecek ({attempt}/{MaxConnectAttempts})");
                await Task.Delay(TimeSpan.FromSeconds(2), cancellationToken);
            }
        }
    }

    [GeneratedRegex(@"^[ \t]*GO[ \t]*\r?$", RegexOptions.Multiline | RegexOptions.IgnoreCase)]
    private static partial Regex GoSeparator();
}
