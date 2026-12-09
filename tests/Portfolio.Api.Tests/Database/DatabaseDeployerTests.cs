using Portfolio.Database;

namespace Portfolio.Api.Tests.Database;

public sealed class DatabaseDeployerTests
{
    [Fact]
    public void Splits_on_go_lines_only()
    {
        const string script = "CREATE TABLE A (Id INT);\r\nGO\r\n-- GOTO ve going gibi kelimeler bölmemeli\r\nSELECT 'GO' AS Word;\n  go  \nSELECT 2;";

        var batches = DatabaseDeployer.SplitBatches(script);

        Assert.Equal(3, batches.Count);
        Assert.Contains("CREATE TABLE A", batches[0]);
        Assert.Contains("SELECT 'GO' AS Word;", batches[1]);
        Assert.Contains("SELECT 2;", batches[2]);
    }

    [Fact]
    public void Ignores_empty_batches()
    {
        var batches = DatabaseDeployer.SplitBatches("GO\nGO\nSELECT 1;\nGO\n");

        Assert.Equal(["SELECT 1;"], batches.Select(b => b.Trim()));
    }

    [Fact]
    public void Scripts_are_copied_next_to_the_assembly()
    {
        var scripts = Directory.GetFiles(Path.Combine(AppContext.BaseDirectory, "Scripts"), "*.sql")
            .Select(Path.GetFileName)
            .Order();

        Assert.Equal(["001_schema.sql", "002_procedures.sql", "003_seed.sql"], scripts);
    }
}
