using System.Data.Common;
using Microsoft.Data.SqlClient;

namespace Portfolio.Api.Data;

public interface IDbConnectionFactory
{
    DbConnection Create();
}

public sealed class SqlConnectionFactory(string connectionString) : IDbConnectionFactory
{
    public DbConnection Create() => new SqlConnection(connectionString);
}
