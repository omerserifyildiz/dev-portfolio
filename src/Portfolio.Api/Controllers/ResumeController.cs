using Microsoft.AspNetCore.Mvc;
using Portfolio.Api.Contracts;
using Portfolio.Api.Services;

namespace Portfolio.Api.Controllers;

[ApiController]
[Route("api/resume")]
public sealed class ResumeController(IResumeService resumeService) : ControllerBase
{
    /// <summary>Özgeçmiş içeriğini istenen dilde döner (tr, en).</summary>
    /// <remarks>
    /// Adres .json uzantısıyla da çağrılabilir: /api/resume/tr.json.
    /// GitHub Pages'teki statik kopya aynı yolda durduğu için ön yüz her iki ortamda da bu adresi kullanıyor.
    /// </remarks>
    [HttpGet("{lang}.{format?}")]
    [FormatFilter]
    [ProducesResponseType<ResumeResponse>(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ResumeResponse>> Get(string lang, CancellationToken cancellationToken)
    {
        var resume = await resumeService.GetAsync(lang, cancellationToken);
        return resume is null ? NotFound() : Ok(resume);
    }
}
