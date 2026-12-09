/*
    Sayfanın ihtiyaç duyduğu tüm içerik tek çağrıda, sırayla dokuz result set olarak döner.
    API tarafında ResumeRepository bunları Dapper QueryMultiple ile aynı sırada okur;
    buradaki sıra değişirse repository de değişmeli.

    Bilinmeyen bir dil kodu gelirse tüm result set'ler boş döner.
*/
CREATE OR ALTER PROCEDURE dbo.usp_Resume_GetByLanguage
    @LangCode CHAR(2)
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Profil
    SELECT p.FullName,
           p.Email,
           p.GitHubUrl,
           p.LinkedInUrl,
           t.Headline,
           t.Focus,
           t.Location,
           t.Summary
    FROM dbo.Profile AS p
    JOIN dbo.ProfileText AS t ON t.ProfileId = p.ProfileId
    WHERE t.LangCode = @LangCode;

    -- 2. Deneyimler
    SELECT e.ExperienceId,
           t.Company,
           t.Position,
           t.City,
           e.StartDate,
           e.EndDate
    FROM dbo.Experience AS e
    JOIN dbo.ExperienceText AS t ON t.ExperienceId = e.ExperienceId
    WHERE t.LangCode = @LangCode
    ORDER BY e.SortOrder;

    -- 3. Deneyim maddeleri
    SELECT h.ExperienceId,
           h.Body
    FROM dbo.ExperienceHighlight AS h
    WHERE h.LangCode = @LangCode
    ORDER BY h.ExperienceId, h.SortOrder;

    -- 4. Projeler
    SELECT pr.ProjectId,
           t.Name,
           t.Context,
           t.Summary,
           pr.Url,
           pr.StartDate,
           pr.EndDate
    FROM dbo.Project AS pr
    JOIN dbo.ProjectText AS t ON t.ProjectId = pr.ProjectId
    WHERE t.LangCode = @LangCode
    ORDER BY pr.SortOrder;

    -- 5. Proje etiketleri (yalnızca bu dilde metni olan projeler)
    SELECT tg.ProjectId,
           tg.Tag
    FROM dbo.ProjectTag AS tg
    WHERE EXISTS (SELECT 1
                  FROM dbo.ProjectText AS t
                  WHERE t.ProjectId = tg.ProjectId
                    AND t.LangCode = @LangCode)
    ORDER BY tg.ProjectId, tg.SortOrder;

    -- 6. Yetkinlik grupları
    SELECT g.SkillGroupId,
           t.Name,
           t.Note
    FROM dbo.SkillGroup AS g
    JOIN dbo.SkillGroupText AS t ON t.SkillGroupId = g.SkillGroupId
    WHERE t.LangCode = @LangCode
    ORDER BY g.SortOrder;

    -- 7. Yetkinlikler
    SELECT s.SkillGroupId,
           s.Name
    FROM dbo.Skill AS s
    WHERE s.LangCode = @LangCode
    ORDER BY s.SkillGroupId, s.SortOrder;

    -- 8. Eğitim
    SELECT t.School,
           t.Degree,
           t.Note,
           e.StartYear,
           e.EndYear
    FROM dbo.Education AS e
    JOIN dbo.EducationText AS t ON t.EducationId = e.EducationId
    WHERE t.LangCode = @LangCode
    ORDER BY e.SortOrder;

    -- 9. Sertifikalar
    SELECT t.Name,
           t.Issuer,
           c.IssuedOn
    FROM dbo.Certificate AS c
    JOIN dbo.CertificateText AS t ON t.CertificateId = c.CertificateId
    WHERE t.LangCode = @LangCode
    ORDER BY c.SortOrder;
END
GO
