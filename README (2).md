# 💼 Job Market Analytics — End-to-End Data Science Project

![Python](https://img.shields.io/badge/Python-3.12-blue?style=flat-square&logo=python)
![SQL](https://img.shields.io/badge/SQL-SQLite-orange?style=flat-square&logo=sqlite)
![ML](https://img.shields.io/badge/ML-XGBoost%20%7C%20RF%20%7C%20GBM%20%7C%20Ridge-purple?style=flat-square)
![Excel](https://img.shields.io/badge/Dashboard-Excel%205%20Sheets-green?style=flat-square)
![PowerBI](https://img.shields.io/badge/PowerBI-Guide%20Included-yellow?style=flat-square&logo=powerbi)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen?style=flat-square)

> India ke Data Roles job market ka **complete end-to-end analytics project** — SQL database design se lekar Python ML salary prediction, Excel dashboards, aur interactive HTML dashboard tak.

---

## 📁 Project Structure

```
Job-Market-Analytics/
│
├── 📊 Job_Market_Analytics_Dashboard.xlsx   # Excel dashboard (5 sheets)
├── 🗄️  job_market_analysis.sql              # Full SQL schema + views + 12 queries
├── 🌐 job_market_dashboard.html             # Interactive HTML dashboard (6 pages)
├── 📄 job_market_raw.csv                    # 8,000 raw job listings
├── 📄 job_market_scored.csv                 # Scored with ML predictions
├── 📄 job_ml_results.csv                    # 5 ML model comparison
├── 📄 job_feature_importance.csv            # XGBoost feature scores
└── 📝 README.md                             # You are here
```

---

## 🔄 End-to-End Pipeline

```
Step 1          Step 2           Step 3          Step 4          Step 5          Step 6
──────────    ────────────    ────────────    ────────────    ────────────    ──────────
Generate   →  Load into    →  Run SQL EDA  →  ML Models   →  Excel       →  HTML
8,000 Jobs    SQL Database    12 Queries      5 Algorithms    Dashboard       Dashboard
(Python)      6 Tables        4 Views         Predictions     5 Sheets        6 Pages
              FOREIGN KEYS    GROUP BY        written back    Charts          Interactive
                              JOINs           to SQL DB       Power BI        Filters
```

---

## 🗄️ SQL Database Design

### 6 Normalized Tables

```sql
job_listings   — Core data (JobTitle, ExperienceLevel, DemandScore, Openings)
companies      — Company info (Company, Industry, CompanyRating)
locations      — Geography (Location, RemoteWorkScore)
salaries       — Compensation (Salary_INR, SalaryLakh, SalaryBand)
skills         — Requirements (SkillsRequired, CompetitionRatio)
ml_predictions — ML output (PredictedSalary, SalaryAccuracy) ← Python writes here
```

### 4 SQL Views
```sql
v_job_full           — Full 5-table JOIN (8,000 rows)
v_salary_by_title    — Avg/Min/Max salary per job title
v_market_by_location — Jobs + salary + remote score per city
v_industry_analysis  — Industry-wise demand + competition
```

### 12 EDA Queries
| # | Query | Key Finding |
|---|-------|-------------|
| Q1 | Overall KPIs | 8K jobs, ₹13.9L avg, 42x competition |
| Q2 | Salary by Title | AI Engineer ₹21L, Data Analyst ₹9L |
| Q3 | Market by Location | Bangalore highest avg ₹16.2L |
| Q4 | Industry Analysis | Tech pays most ₹16.9L avg |
| Q5 | Experience vs Salary | Lead 8+ yrs earns ₹27.8L avg |
| Q6 | Top Companies | Google, Amazon, Microsoft lead |
| Q7 | Remote Work | Remote roles avg ₹12.9L |
| Q8 | Salary Band Dist | 5-10L most common band (34%) |
| Q9 | Demand by Title | AI Engineer highest demand score |
| Q10 | Monthly Trend | Consistent growth 2023-2024 |
| Q11 | Education vs Salary | PhD earns 22% more than Bachelor's |
| Q12 | Top 20 Jobs | Sr. Data Scientist @ Google ₹54.7L |

---

## 🤖 ML Models — Salary Prediction

**Task:** Predict SalaryLakh (Regression) from 21 features  
**Data:** Loaded directly from SQL via 5-table JOIN query

| Model | MAE (₹L) | RMSE | R² Score | Status |
|-------|----------|------|----------|--------|
| Linear Regression | 3.49 | 4.52 | 0.563 | Baseline |
| Ridge Regression | 3.49 | 4.52 | 0.563 | Baseline |
| Random Forest | 1.47 | 2.01 | 0.913 | Good |
| Gradient Boosting | 1.21 | 1.64 | 0.943 | Better |
| **XGBoost ⭐** | **1.18** | **1.59** | **0.946** | **Best** |

> ⭐ **XGBoost wins** — R²=0.946 means model explains 94.6% salary variance

### Top Features (XGBoost)
```
Years Experience Required  ████████████████████  31.2%
Job Title                  ████████████          19.8%
Has SQL Skill              ████████              14.2%
Experience Level           ██████                10.8%
Is Top City (BLR/MUM/DEL)  ████                   7.8%
Demand Score               ███                    5.2%
```

---

## 📊 Excel Dashboard — 5 Sheets

| Sheet | Contents |
|-------|----------|
| **Executive Summary** | KPI cards + salary by title + location + industry tables + charts |
| **ML Model Performance** | 5 model comparison + confusion matrix + feature importance chart |
| **Trend Analysis** | Monthly job trend + salary movement + experience vs salary |
| **Top Paying Jobs** | Top 300 highest salary roles with all details |
| **Power BI Guide** | 8-step setup with DAX measures + visual recommendations |

---

## 🌐 HTML Dashboard — 6 Pages

| Page | Contents |
|------|----------|
| **Overview** | 8 KPI cards + salary chart + industry donut + trend line |
| **Salary Analysis** | Salary band dist + remote score + full salary table |
| **Market Trends** | Monthly trend + industry table + location breakdown |
| **SQL Queries** | Schema + live query results with syntax highlighting |
| **ML Models** | 5 model cards + R² chart + feature importance + pipeline |
| **Top Jobs** | Top 20 highest paying jobs with all details |

---

## 📘 Power BI Quick Start

**Import:**
```
Power BI Desktop → Get Data → CSV → job_market_scored.csv
OR: ODBC → SQLite → job_market.db → Load v_job_full view
```

**Key DAX Measures:**
```dax
Avg Salary = AVERAGE(job_market[SalaryLakh])
Total Openings = SUM(job_market[Openings])
Avg Demand Score = AVERAGE(job_market[DemandScore])
Competition Index = AVERAGE(job_market[CompetitionRatio])
Salary Gap = [Avg Salary] - AVERAGE(job_market[PredictedSalary])
```

---

## 🔑 Key Business Insights

1. **AI Engineer & ML Engineer** are highest paying — ₹21L+ avg vs ₹9L for Data Analyst
2. **Bangalore dominates** — 22% of all jobs, highest avg salary ₹16.2L
3. **Technology sector** pays 57% more than Education sector
4. **Lead-level (8+ yrs)** earns 3x more than Entry level (₹27.8L vs ₹9.7L)
5. **Competition is intense** — avg 42 applicants per opening
6. **Remote roles pay less** — ₹12.9L avg vs ₹16.2L for Bangalore office
7. **SQL + Python combo** is single biggest salary predictor after experience

---

## 🚀 Run This Project

```bash
pip install pandas numpy scikit-learn xgboost openpyxl

python3 job_step1_data.py        # Generate 8,000 job listings
python3 job_step2_sql.py         # Load into SQLite (6 tables + 4 views)
python3 job_step3_sql_queries.py # Run 12 EDA queries
python3 job_step4_ml.py          # Train 5 models, write back to DB
python3 job_step5_excel.py       # Build Excel dashboard
```

Open `job_market_dashboard.html` in any browser — no server needed.

---

## 🛠️ Tech Stack

| Tool | Usage |
|------|-------|
| **Python 3.12** | Data generation, ML pipeline, Excel builder |
| **SQLite / SQL** | 6-table normalized DB, 4 views, 12 queries |
| **Pandas / NumPy** | Data manipulation, feature engineering |
| **Scikit-learn** | Linear Reg, Ridge, Random Forest, Gradient Boosting |
| **XGBoost** | Best model — R²=0.946, feature importance |
| **OpenPyXL** | 5-sheet styled Excel dashboard |
| **Chart.js** | Interactive HTML dashboard (6 pages) |
| **Power BI** | Business dashboard guide + DAX included |

---

⭐ **Star this repo** if you found it useful!

> Complete end-to-end Data Analytics Portfolio Project — Resume Ready 🚀
