# Retail Analytics: Customer Purchase Behaviour

Capstone project for the **Professional Certificate Program in Data Analytics & Generative AI**
(E&ICT Academy, IIT Guwahati, with Simplilearn).

**Tools:** Excel · MySQL · Python (Pandas, Matplotlib, Seaborn, SciPy) · Tableau

---

## Business problem
A retail analytics firm wants to understand its customers' demographics, spending and responses to
marketing campaigns. The goal is to find out **which customers respond to campaigns** so promotions can be
targeted better and earn a higher return on investment (ROI).

## Dataset
`data/marketing_campaign.csv`: **2,240 customers, 30 columns**

| Group | Columns |
|---|---|
| Demographics | Year_Birth / Age, Education, Marital_Status, Income, Kidhome, Teenhome |
| Relationship | Dt_Customer (enrolment date, Jul 2012 – Jun 2014), Recency (days since last purchase), Complain |
| Spending (2 years) | MntWines, MntFruits, MntMeatProducts, MntFishProducts, MntSweetProducts, MntGoldProds |
| Purchase channels | NumDealsPurchases, NumWebPurchases, NumCatalogPurchases, NumStorePurchases, NumWebVisitsMonth |
| Campaigns | AcceptedCmp1–5, **Response** (accepted the last campaign: target variable) |

## Project structure
```
├── data/marketing_campaign.csv        raw dataset
├── excel/retail_excel_tasks.xlsx      Excel tasks: summary stats, enrolment trend, crosstabs, boxplot, age histogram
├── sql/retail_analysis.sql            MySQL: schema, data loading, preprocessing and analysis queries
├── notebooks/retail_eda.ipynb         Python EDA: cleaning, univariate & bivariate analysis, chi-square tests
└── images/                            charts used below
```

## Key findings
| # | Finding |
|---|---|
| 1 | Only **14.9%** of customers (334 of 2,240) accepted the last campaign, so most promotion spend reaches people who don't respond. |
| 2 | Customers who accepted **any earlier campaign** responded at **40.7%**, compared with **8.2%** for those who never did (about **5×**). |
| 3 | Responders spend **1.8× more** (avg 987 vs 539) and make more catalog purchases. |
| 4 | Responders bought **more recently** (avg recency 35 vs 52 days). |
| 5 | Households **without children** spend **2.7× more** and respond at **26.5%**, compared with **10.3%** for households with children. |
| 6 | **Wine (50%) and meat (28%)** make up **78%** of all spending. |
| 7 | **Income and total spend** are strongly correlated (**0.79** after removing outliers). |
| 8 | Education, marital status, children and past acceptance all have a statistically significant link with response (chi-square p < 0.001). PhD holders (21%) and single/divorced/widowed customers (21–25%) respond most. |

**Data quality issues fixed:** 24 missing incomes (filled with the median), one impossible income (666,666),
3 customers born before 1901, and junk marital-status values (*Absurd*, *YOLO*, *Alone*).

## Recommendations
1. **Target past campaign acceptors first.** They are 5× more likely to respond.
2. Focus on **recent, high-income customers without children**, the highest-spending and most responsive group.
3. Build promotions around **wine and meat**, which drive most revenue.
4. Reduce spend on customers who have never responded, to improve campaign ROI.

## Charts
![Response rate by category](images/response_by_category.png)
![Correlation matrix](images/correlation.png)
![Income vs total spend](images/income_vs_spend.png)
![Share of spend by product](images/spend_share.png)

## How to run
- **Excel:** open `excel/retail_excel_tasks.xlsx` (one sheet per task, all built with formulas on the `Data` sheet).
- **SQL:** run `sql/retail_analysis.sql` in MySQL 8 from the folder that contains `marketing_campaign.csv`.
- **Python:** `pip install pandas matplotlib seaborn scipy jupyter`, then open `notebooks/retail_eda.ipynb`.

---
**Author:** Akshit Jakhar · [LinkedIn](https://linkedin.com/in/akshitjakhar)
