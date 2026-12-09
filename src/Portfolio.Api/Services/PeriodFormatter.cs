using System.Globalization;

namespace Portfolio.Api.Services;

/// <summary>Tarih aralıklarını sayfada görünecek metne çevirir: "Ağu 2024 – Devam ediyor", "Jan 2022 – Aug 2024".</summary>
public sealed class PeriodFormatter(CultureInfo culture, string presentLabel)
{
    private const string Dash = " – ";

    public string Month(DateOnly date) => date.ToString("MMM yyyy", culture);

    public string Range(DateOnly start, DateOnly? end) =>
        Month(start) + Dash + (end is { } endDate ? Month(endDate) : presentLabel);

    public string Years(int? startYear, int endYear) =>
        startYear is { } start && start != endYear
            ? start + Dash + endYear
            : endYear.ToString(CultureInfo.InvariantCulture);
}
