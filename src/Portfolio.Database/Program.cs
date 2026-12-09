using Portfolio.Database;

// Kullanım:
//   dotnet run --project src/Portfolio.Database                       -> LocalDB'de Portfolio veritabanı
//   dotnet run --project src/Portfolio.Database -- "<bağlantı cümlesi>"
const string localDb = @"Server=(localdb)\MSSQLLocalDB;Database=Portfolio;Trusted_Connection=True;TrustServerCertificate=True";

var connectionString = args.FirstOrDefault() ?? localDb;
var deployer = new DatabaseDeployer(connectionString, log: Console.WriteLine);

try
{
    Console.WriteLine("Scriptler çalıştırılıyor:");
    await deployer.DeployAsync();
    Console.WriteLine("Veritabanı hazır.");
    return 0;
}
catch (Exception ex)
{
    Console.Error.WriteLine($"Kurulum başarısız: {ex.Message}");
    return 1;
}
