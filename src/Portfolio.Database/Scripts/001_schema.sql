/*
    Portfolio veritabanı şeması.

    İçerik iki dilli (tr / en). Dilden bağımsız alanlar (tarih, sıra, link) ana tabloda,
    çevrilen alanlar *Text tablolarında durur. Liste halindeki metinler
    (deneyim maddeleri, yetkinlikler) her dil için ayrı satırdır.

    Script tekrar çalıştırılabilir: tabloları silip baştan kurar.
    İçeriğin asıl kaynağı 003_seed.sql olduğu için veri kaybı olmaz.
*/
SET NOCOUNT ON;
GO

DROP TABLE IF EXISTS dbo.Skill;
DROP TABLE IF EXISTS dbo.SkillGroupText;
DROP TABLE IF EXISTS dbo.SkillGroup;
DROP TABLE IF EXISTS dbo.CertificateText;
DROP TABLE IF EXISTS dbo.Certificate;
DROP TABLE IF EXISTS dbo.EducationText;
DROP TABLE IF EXISTS dbo.Education;
DROP TABLE IF EXISTS dbo.ProjectTag;
DROP TABLE IF EXISTS dbo.ProjectText;
DROP TABLE IF EXISTS dbo.Project;
DROP TABLE IF EXISTS dbo.ExperienceHighlight;
DROP TABLE IF EXISTS dbo.ExperienceText;
DROP TABLE IF EXISTS dbo.Experience;
DROP TABLE IF EXISTS dbo.ProfileText;
DROP TABLE IF EXISTS dbo.Profile;
DROP TABLE IF EXISTS dbo.Language;
GO

CREATE TABLE dbo.Language
(
    LangCode  CHAR(2)       NOT NULL,
    Name      NVARCHAR(30)  NOT NULL,
    CONSTRAINT PK_Language PRIMARY KEY (LangCode)
);

-- Profil ---------------------------------------------------------------------

CREATE TABLE dbo.Profile
(
    ProfileId    INT            NOT NULL,
    FullName     NVARCHAR(100)  NOT NULL,
    Email        VARCHAR(200)   NOT NULL,
    GitHubUrl    VARCHAR(300)   NULL,
    LinkedInUrl  VARCHAR(300)   NULL,
    CONSTRAINT PK_Profile PRIMARY KEY (ProfileId)
);

CREATE TABLE dbo.ProfileText
(
    ProfileId  INT            NOT NULL,
    LangCode   CHAR(2)        NOT NULL,
    Headline   NVARCHAR(200)  NOT NULL,
    Focus      NVARCHAR(200)  NOT NULL,  -- uzmanlık alanları, " · " ile ayrılır
    Location   NVARCHAR(100)  NOT NULL,
    Summary    NVARCHAR(MAX)  NOT NULL,  -- paragraflar boş satırla ayrılır
    CONSTRAINT PK_ProfileText PRIMARY KEY (ProfileId, LangCode),
    CONSTRAINT FK_ProfileText_Profile  FOREIGN KEY (ProfileId) REFERENCES dbo.Profile (ProfileId),
    CONSTRAINT FK_ProfileText_Language FOREIGN KEY (LangCode)  REFERENCES dbo.Language (LangCode)
);

-- Deneyim --------------------------------------------------------------------

CREATE TABLE dbo.Experience
(
    ExperienceId  INT      NOT NULL,
    StartDate     DATE     NOT NULL,
    EndDate       DATE     NULL,         -- NULL: halen devam ediyor
    SortOrder     TINYINT  NOT NULL,
    CONSTRAINT PK_Experience PRIMARY KEY (ExperienceId),
    CONSTRAINT CK_Experience_Dates CHECK (EndDate IS NULL OR EndDate >= StartDate)
);

CREATE TABLE dbo.ExperienceText
(
    ExperienceId  INT            NOT NULL,
    LangCode      CHAR(2)        NOT NULL,
    Company       NVARCHAR(150)  NOT NULL,
    Position      NVARCHAR(150)  NOT NULL,
    City          NVARCHAR(50)   NULL,
    CONSTRAINT PK_ExperienceText PRIMARY KEY (ExperienceId, LangCode),
    CONSTRAINT FK_ExperienceText_Experience FOREIGN KEY (ExperienceId) REFERENCES dbo.Experience (ExperienceId),
    CONSTRAINT FK_ExperienceText_Language   FOREIGN KEY (LangCode)     REFERENCES dbo.Language (LangCode)
);

-- Madde, ancak o dilde deneyim metni varsa eklenebilir.
CREATE TABLE dbo.ExperienceHighlight
(
    ExperienceId  INT            NOT NULL,
    LangCode      CHAR(2)        NOT NULL,
    SortOrder     TINYINT        NOT NULL,
    Body          NVARCHAR(600)  NOT NULL,
    CONSTRAINT PK_ExperienceHighlight PRIMARY KEY (ExperienceId, LangCode, SortOrder),
    CONSTRAINT FK_ExperienceHighlight_ExperienceText
        FOREIGN KEY (ExperienceId, LangCode) REFERENCES dbo.ExperienceText (ExperienceId, LangCode)
);

-- Projeler -------------------------------------------------------------------

CREATE TABLE dbo.Project
(
    ProjectId  INT           NOT NULL,
    Url        VARCHAR(300)  NULL,
    StartDate  DATE          NULL,       -- NULL: dönem gösterilmez
    EndDate    DATE          NULL,
    SortOrder  TINYINT       NOT NULL,
    CONSTRAINT PK_Project PRIMARY KEY (ProjectId),
    CONSTRAINT CK_Project_Dates CHECK (EndDate IS NULL OR (StartDate IS NOT NULL AND EndDate >= StartDate))
);

CREATE TABLE dbo.ProjectText
(
    ProjectId  INT             NOT NULL,
    LangCode   CHAR(2)         NOT NULL,
    Name       NVARCHAR(150)   NOT NULL,
    Context    NVARCHAR(150)   NOT NULL,  -- "Kişisel proje", "Bambi Yatak" gibi
    Summary    NVARCHAR(1000)  NOT NULL,
    CONSTRAINT PK_ProjectText PRIMARY KEY (ProjectId, LangCode),
    CONSTRAINT FK_ProjectText_Project  FOREIGN KEY (ProjectId) REFERENCES dbo.Project (ProjectId),
    CONSTRAINT FK_ProjectText_Language FOREIGN KEY (LangCode)  REFERENCES dbo.Language (LangCode)
);

-- Teknoloji adları çevrilmediği için dilden bağımsız.
CREATE TABLE dbo.ProjectTag
(
    ProjectId  INT           NOT NULL,
    SortOrder  TINYINT       NOT NULL,
    Tag        NVARCHAR(50)  NOT NULL,
    CONSTRAINT PK_ProjectTag PRIMARY KEY (ProjectId, SortOrder),
    CONSTRAINT FK_ProjectTag_Project FOREIGN KEY (ProjectId) REFERENCES dbo.Project (ProjectId)
);

-- Eğitim ---------------------------------------------------------------------

CREATE TABLE dbo.Education
(
    EducationId  INT       NOT NULL,
    StartYear    SMALLINT  NULL,
    EndYear      SMALLINT  NOT NULL,
    SortOrder    TINYINT   NOT NULL,
    CONSTRAINT PK_Education PRIMARY KEY (EducationId),
    CONSTRAINT CK_Education_Years CHECK (StartYear IS NULL OR StartYear <= EndYear)
);

CREATE TABLE dbo.EducationText
(
    EducationId  INT            NOT NULL,
    LangCode     CHAR(2)        NOT NULL,
    School       NVARCHAR(150)  NOT NULL,
    Degree       NVARCHAR(150)  NOT NULL,
    Note         NVARCHAR(200)  NULL,
    CONSTRAINT PK_EducationText PRIMARY KEY (EducationId, LangCode),
    CONSTRAINT FK_EducationText_Education FOREIGN KEY (EducationId) REFERENCES dbo.Education (EducationId),
    CONSTRAINT FK_EducationText_Language  FOREIGN KEY (LangCode)    REFERENCES dbo.Language (LangCode)
);

-- Sertifikalar ---------------------------------------------------------------

CREATE TABLE dbo.Certificate
(
    CertificateId  INT      NOT NULL,
    IssuedOn       DATE     NULL,        -- ay hassasiyetinde, gün her zaman 1
    SortOrder      TINYINT  NOT NULL,
    CONSTRAINT PK_Certificate PRIMARY KEY (CertificateId)
);

CREATE TABLE dbo.CertificateText
(
    CertificateId  INT            NOT NULL,
    LangCode       CHAR(2)        NOT NULL,
    Name           NVARCHAR(200)  NOT NULL,
    Issuer         NVARCHAR(150)  NOT NULL,
    CONSTRAINT PK_CertificateText PRIMARY KEY (CertificateId, LangCode),
    CONSTRAINT FK_CertificateText_Certificate FOREIGN KEY (CertificateId) REFERENCES dbo.Certificate (CertificateId),
    CONSTRAINT FK_CertificateText_Language    FOREIGN KEY (LangCode)      REFERENCES dbo.Language (LangCode)
);

-- Yetkinlikler ---------------------------------------------------------------

CREATE TABLE dbo.SkillGroup
(
    SkillGroupId  INT      NOT NULL,
    SortOrder     TINYINT  NOT NULL,
    CONSTRAINT PK_SkillGroup PRIMARY KEY (SkillGroupId)
);

CREATE TABLE dbo.SkillGroupText
(
    SkillGroupId  INT            NOT NULL,
    LangCode      CHAR(2)        NOT NULL,
    Name          NVARCHAR(100)  NOT NULL,
    Note          NVARCHAR(300)  NULL,      -- grubun altında gösterilen kısa açıklama
    CONSTRAINT PK_SkillGroupText PRIMARY KEY (SkillGroupId, LangCode),
    CONSTRAINT FK_SkillGroupText_SkillGroup FOREIGN KEY (SkillGroupId) REFERENCES dbo.SkillGroup (SkillGroupId),
    CONSTRAINT FK_SkillGroupText_Language   FOREIGN KEY (LangCode)     REFERENCES dbo.Language (LangCode)
);

CREATE TABLE dbo.Skill
(
    SkillGroupId  INT            NOT NULL,
    LangCode      CHAR(2)        NOT NULL,
    SortOrder     TINYINT        NOT NULL,
    Name          NVARCHAR(100)  NOT NULL,
    CONSTRAINT PK_Skill PRIMARY KEY (SkillGroupId, LangCode, SortOrder),
    CONSTRAINT FK_Skill_SkillGroupText
        FOREIGN KEY (SkillGroupId, LangCode) REFERENCES dbo.SkillGroupText (SkillGroupId, LangCode)
);
GO
