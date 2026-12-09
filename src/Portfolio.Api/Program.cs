using System.Text.Encodings.Web;
using System.Text.Unicode;
using Portfolio.Api.Data;
using Portfolio.Api.Services;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddSingleton<IDbConnectionFactory>(sp =>
{
    var connectionString = sp.GetRequiredService<IConfiguration>().GetConnectionString("Portfolio")
        ?? throw new InvalidOperationException("ConnectionStrings:Portfolio tanımlı değil.");
    return new SqlConnectionFactory(connectionString);
});
builder.Services.AddScoped<IResumeRepository, ResumeRepository>();
builder.Services.AddScoped<IResumeService, ResumeService>();

builder.Services
    .AddControllers()
    // Varsayılan encoder ASCII dışındaki her karakteri kaçış dizisine çeviriyor; Türkçe harfler olduğu gibi kalsın.
    // HTML'e duyarlı karakterler (<, >, &, ') yine kaçırılıyor.
    .AddJsonOptions(options => options.JsonSerializerOptions.Encoder = JavaScriptEncoder.Create(UnicodeRanges.All));

builder.Services.AddOpenApi();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
    app.UseSwaggerUI(options => options.SwaggerEndpoint("/openapi/v1.json", "Portfolio API"));
}

app.UseHttpsRedirection();

// Ön yüz wwwroot altında: index.html, css/, js/
app.UseDefaultFiles();
app.UseStaticFiles();

app.MapControllers();

app.Run();
