-- ============================================================
--  JOB MARKET ANALYTICS PROJECT
--  Database : SQLite (MySQL / PostgreSQL compatible)
--  Tables   : job_listings, companies, locations,
--             salaries, skills, ml_predictions
--  Views    : v_job_full, v_salary_by_title,
--             v_market_by_location, v_industry_analysis
--  Queries  : 12 EDA + 1 Power BI Summary
-- ============================================================


-- ─────────────────────────────────────────────────────────────
--  SECTION 1: SCHEMA CREATION
-- ─────────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS job_listings (
    JobID             TEXT    PRIMARY KEY,
    JobTitle          TEXT    NOT NULL,
    JobType           TEXT    CHECK(JobType IN ('Full-Time','Contract','Part-Time','Internship')),
    ExperienceLevel   TEXT,
    EducationRequired TEXT,
    Openings          INTEGER CHECK(Openings > 0),
    Applicants        INTEGER CHECK(Applicants >= 0),
    DaysOpen          INTEGER CHECK(DaysOpen >= 0),
    PostDate          TEXT,
    DemandScore       REAL    CHECK(DemandScore BETWEEN 1 AND 10),
    DemandCategory    TEXT    CHECK(DemandCategory IN ('Low Demand','Medium Demand','High Demand'))
);

CREATE TABLE IF NOT EXISTS companies (
    JobID         TEXT  PRIMARY KEY,
    Company       TEXT  NOT NULL,
    Industry      TEXT,
    CompanyRating REAL  CHECK(CompanyRating BETWEEN 1.0 AND 5.0),
    FOREIGN KEY (JobID) REFERENCES job_listings(JobID)
);

CREATE TABLE IF NOT EXISTS locations (
    JobID           TEXT    PRIMARY KEY,
    Location        TEXT    NOT NULL,
    RemoteWorkScore INTEGER CHECK(RemoteWorkScore BETWEEN 1 AND 5),
    FOREIGN KEY (JobID) REFERENCES job_listings(JobID)
);

CREATE TABLE IF NOT EXISTS salaries (
    JobID            TEXT    PRIMARY KEY,
    Salary_INR       INTEGER CHECK(Salary_INR > 0),
    SalaryLakh       REAL    CHECK(SalaryLakh > 0),
    SalaryBand       TEXT    CHECK(SalaryBand IN ('<5L','5-10L','10-15L','15-25L','25-50L','50L+')),
    YearsExpRequired INTEGER CHECK(YearsExpRequired >= 0),
    FOREIGN KEY (JobID) REFERENCES job_listings(JobID)
);

CREATE TABLE IF NOT EXISTS skills (
    JobID            TEXT PRIMARY KEY,
    SkillsRequired   TEXT NOT NULL,
    CompetitionRatio REAL CHECK(CompetitionRatio >= 0),
    FOREIGN KEY (JobID) REFERENCES job_listings(JobID)
);

CREATE TABLE IF NOT EXISTS ml_predictions (
    JobID            TEXT  PRIMARY KEY,
    PredictedSalary  REAL  CHECK(PredictedSalary > 0),
    SalaryAccuracy   REAL  CHECK(SalaryAccuracy BETWEEN 0 AND 1),
    ModelUsed        TEXT,
    FOREIGN KEY (JobID) REFERENCES job_listings(JobID)
);


-- ─────────────────────────────────────────────────────────────
--  SECTION 2: VIEWS
-- ─────────────────────────────────────────────────────────────

-- View 1: Full Job 360 (5-table JOIN)
CREATE VIEW IF NOT EXISTS v_job_full AS
SELECT
    j.JobID, j.JobTitle, j.JobType,
    j.ExperienceLevel, j.EducationRequired,
    j.Openings, j.Applicants, j.DaysOpen,
    j.PostDate, j.DemandScore, j.DemandCategory,
    c.Company, c.Industry, c.CompanyRating,
    l.Location, l.RemoteWorkScore,
    s.Salary_INR, s.SalaryLakh, s.SalaryBand,
    s.YearsExpRequired,
    sk.SkillsRequired, sk.CompetitionRatio,
    p.PredictedSalary, p.SalaryAccuracy
FROM job_listings j
JOIN companies     c  ON j.JobID = c.JobID
JOIN locations     l  ON j.JobID = l.JobID
JOIN salaries      s  ON j.JobID = s.JobID
JOIN skills        sk ON j.JobID = sk.JobID
LEFT JOIN ml_predictions p ON j.JobID = p.JobID;


-- View 2: Salary by Job Title
CREATE VIEW IF NOT EXISTS v_salary_by_title AS
SELECT
    j.JobTitle,
    COUNT(*)                      AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)   AS avg_salary_lakh,
    ROUND(MIN(s.SalaryLakh), 2)   AS min_salary,
    ROUND(MAX(s.SalaryLakh), 2)   AS max_salary,
    ROUND(AVG(j.DemandScore), 2)  AS avg_demand_score,
    SUM(j.Openings)               AS total_openings
FROM job_listings j
JOIN salaries s ON j.JobID = s.JobID
GROUP BY j.JobTitle
ORDER BY avg_salary_lakh DESC;


-- View 3: Market by Location
CREATE VIEW IF NOT EXISTS v_market_by_location AS
SELECT
    l.Location,
    COUNT(*)                         AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)      AS avg_salary_lakh,
    SUM(j.Openings)                  AS total_openings,
    ROUND(AVG(l.RemoteWorkScore), 2) AS avg_remote_score,
    ROUND(AVG(c.CompanyRating), 2)   AS avg_company_rating
FROM job_listings j
JOIN locations l ON j.JobID = l.JobID
JOIN salaries  s ON j.JobID = s.JobID
JOIN companies c ON j.JobID = c.JobID
GROUP BY l.Location
ORDER BY avg_salary_lakh DESC;


-- View 4: Industry Analysis
CREATE VIEW IF NOT EXISTS v_industry_analysis AS
SELECT
    c.Industry,
    COUNT(*)                          AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)       AS avg_salary_lakh,
    ROUND(AVG(j.DemandScore), 2)      AS avg_demand,
    SUM(j.Openings)                   AS total_openings,
    ROUND(AVG(sk.CompetitionRatio),1) AS avg_competition
FROM job_listings j
JOIN companies c  ON j.JobID = c.JobID
JOIN salaries  s  ON j.JobID = s.JobID
JOIN skills    sk ON j.JobID = sk.JobID
GROUP BY c.Industry
ORDER BY avg_salary_lakh DESC;


-- ─────────────────────────────────────────────────────────────
--  SECTION 3: 12 EDA QUERIES
-- ─────────────────────────────────────────────────────────────

-- Q1: Overall Market KPIs
SELECT
    COUNT(*)                           AS total_jobs,
    SUM(j.Openings)                    AS total_openings,
    ROUND(AVG(s.SalaryLakh), 2)        AS avg_salary_lakh,
    ROUND(MAX(s.SalaryLakh), 2)        AS max_salary,
    ROUND(AVG(j.DemandScore), 2)       AS avg_demand_score,
    COUNT(DISTINCT c.Company)          AS total_companies,
    COUNT(DISTINCT l.Location)         AS total_locations,
    ROUND(AVG(sk.CompetitionRatio), 1) AS avg_competition_ratio
FROM job_listings j
JOIN salaries  s  ON j.JobID = s.JobID
JOIN companies c  ON j.JobID = c.JobID
JOIN locations l  ON j.JobID = l.JobID
JOIN skills    sk ON j.JobID = sk.JobID;


-- Q2: Salary by Job Title
SELECT * FROM v_salary_by_title;


-- Q3: Market by Location
SELECT * FROM v_market_by_location;


-- Q4: Industry Analysis
SELECT * FROM v_industry_analysis;


-- Q5: Experience Level vs Salary
SELECT
    j.ExperienceLevel,
    COUNT(*)                      AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)   AS avg_salary,
    ROUND(MIN(s.SalaryLakh), 2)   AS min_salary,
    ROUND(MAX(s.SalaryLakh), 2)   AS max_salary,
    ROUND(AVG(j.DemandScore), 2)  AS avg_demand
FROM job_listings j
JOIN salaries s ON j.JobID = s.JobID
GROUP BY j.ExperienceLevel
ORDER BY avg_salary DESC;


-- Q6: Top 15 Companies by Job Count
SELECT
    c.Company,
    COUNT(*)                       AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)    AS avg_salary,
    SUM(j.Openings)                AS total_openings,
    ROUND(AVG(c.CompanyRating), 2) AS avg_rating,
    ROUND(AVG(j.DemandScore), 2)   AS avg_demand
FROM job_listings j
JOIN companies c ON j.JobID = c.JobID
JOIN salaries  s ON j.JobID = s.JobID
GROUP BY c.Company
ORDER BY total_jobs DESC
LIMIT 15;


-- Q7: Remote Work Score vs Salary
SELECT
    l.RemoteWorkScore,
    COUNT(*)                           AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)        AS avg_salary,
    ROUND(AVG(j.DemandScore), 2)       AS avg_demand,
    ROUND(AVG(sk.CompetitionRatio), 1) AS avg_competition
FROM job_listings j
JOIN locations l  ON j.JobID = l.JobID
JOIN salaries  s  ON j.JobID = s.JobID
JOIN skills    sk ON j.JobID = sk.JobID
GROUP BY l.RemoteWorkScore
ORDER BY l.RemoteWorkScore;


-- Q8: Salary Band Distribution
SELECT
    s.SalaryBand,
    COUNT(*)                           AS total_jobs,
    ROUND(AVG(j.DemandScore), 2)       AS avg_demand,
    ROUND(AVG(sk.CompetitionRatio), 1) AS avg_competition,
    SUM(j.Openings)                    AS total_openings
FROM job_listings j
JOIN salaries s  ON j.JobID = s.JobID
JOIN skills   sk ON j.JobID = sk.JobID
GROUP BY s.SalaryBand
ORDER BY s.SalaryBand;


-- Q9: Demand Category by Title
SELECT
    j.JobTitle,
    j.DemandCategory,
    COUNT(*)                           AS jobs,
    ROUND(AVG(s.SalaryLakh), 2)        AS avg_salary,
    ROUND(AVG(sk.CompetitionRatio), 1) AS avg_competition
FROM job_listings j
JOIN salaries s  ON j.JobID = s.JobID
JOIN skills   sk ON j.JobID = sk.JobID
GROUP BY j.JobTitle, j.DemandCategory
ORDER BY avg_salary DESC;


-- Q10: Monthly Trend (2023-2024)
SELECT
    SUBSTR(j.PostDate, 1, 7)       AS month,
    COUNT(*)                       AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)    AS avg_salary,
    SUM(j.Openings)                AS total_openings,
    ROUND(AVG(j.DemandScore), 2)   AS avg_demand
FROM job_listings j
JOIN salaries s ON j.JobID = s.JobID
GROUP BY month
ORDER BY month;


-- Q11: Education Requirement vs Salary
SELECT
    j.EducationRequired,
    COUNT(*)                      AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)   AS avg_salary,
    ROUND(AVG(j.DemandScore), 2)  AS avg_demand,
    SUM(j.Openings)               AS total_openings
FROM job_listings j
JOIN salaries s ON j.JobID = s.JobID
GROUP BY j.EducationRequired
ORDER BY avg_salary DESC;


-- Q12: Top 20 Highest Paying Jobs
SELECT
    j.JobTitle,
    c.Company,
    l.Location,
    s.SalaryLakh,
    j.ExperienceLevel,
    j.DemandScore,
    sk.CompetitionRatio,
    c.CompanyRating,
    p.PredictedSalary,
    ROUND(p.SalaryAccuracy * 100, 1) AS prediction_accuracy_pct
FROM job_listings j
JOIN companies       c  ON j.JobID = c.JobID
JOIN locations       l  ON j.JobID = l.JobID
JOIN salaries        s  ON j.JobID = s.JobID
JOIN skills          sk ON j.JobID = sk.JobID
LEFT JOIN ml_predictions p ON j.JobID = p.JobID
ORDER BY s.SalaryLakh DESC
LIMIT 20;


-- ─────────────────────────────────────────────────────────────
--  SECTION 4: POWER BI SUMMARY QUERY
-- ─────────────────────────────────────────────────────────────

SELECT
    j.JobTitle,
    c.Industry,
    l.Location,
    j.ExperienceLevel,
    s.SalaryBand,
    j.DemandCategory,
    COUNT(*)                           AS total_jobs,
    ROUND(AVG(s.SalaryLakh), 2)        AS avg_salary,
    ROUND(AVG(j.DemandScore), 2)       AS avg_demand,
    ROUND(AVG(sk.CompetitionRatio), 1) AS avg_competition,
    SUM(j.Openings)                    AS total_openings,
    ROUND(AVG(p.PredictedSalary), 2)   AS avg_predicted_salary,
    ROUND(AVG(c.CompanyRating), 2)     AS avg_company_rating
FROM job_listings j
JOIN companies       c  ON j.JobID = c.JobID
JOIN locations       l  ON j.JobID = l.JobID
JOIN salaries        s  ON j.JobID = s.JobID
JOIN skills          sk ON j.JobID = sk.JobID
LEFT JOIN ml_predictions p ON j.JobID = p.JobID
GROUP BY
    j.JobTitle, c.Industry, l.Location,
    j.ExperienceLevel, s.SalaryBand, j.DemandCategory
ORDER BY avg_salary DESC;
