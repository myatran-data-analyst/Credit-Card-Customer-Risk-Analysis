# Credit Card Customer Risk Analysis

End-to-end data analysis project identifying customer credit risk segments using Python, MySQL, and Power BI.

## Project Overview

This project analyzes customer application records and monthly credit history data to identify customer segments associated with higher credit risk. The goal is to support credit card approval review by understanding how customer profile characteristics relate to bad customer rate.

Although the source dataset is named **Credit Card Approval Prediction**, it does not contain actual approval or rejection outcomes. Therefore, this project focuses on **credit risk analysis** rather than direct approval prediction.

## Business Question

Which customer segments show higher credit risk and should receive closer attention during the credit card approval review process?

## Dataset

Source: [Credit Card Approval Prediction - Kaggle](https://www.kaggle.com/datasets/rikdifos/credit-card-approval-prediction/data)

| File | Description | Usage |
|---|---|---|
| `application_record.csv` | Customer application information such as gender, income, education, employment, occupation, housing type, car ownership, property ownership, number of children, and family size. | Used to create customer profile segments. |
| `credit_record.csv` | Monthly credit status records for each customer. | Used to create the customer-level credit risk label, `bad_flag`. |

## Tools Used

| Tool | Purpose |
|---|---|
| Python | Data cleaning and feature engineering |
| Pandas | Data transformation, grouping, merging, and export |
| MySQL | SQL-based exploratory data analysis and customer segmentation |
| SQLAlchemy | Importing the final analytical dataset into MySQL |
| Power BI | Dashboard visualization |
| Jupyter Notebook | Documenting the data preparation workflow |

## Project Workflow

1. Cleaned customer application records.
2. Created customer-level credit risk labels from monthly credit records.
3. Merged application profiles with credit risk labels.
4. Imported the final analytical dataset into MySQL.
5. Performed SQL exploratory data analysis.
6. Built an interactive Power BI dashboard.
7. Summarized findings and recommendations in a final report.

## Data Preparation Summary

Key preparation steps included:

- Removed duplicated customer IDs with conflicting application information.
- Filled missing `occupation_type` values as `Unknown`.
- Converted `days_birth` into customer age and age groups.
- Converted `days_employed` into employment years and employment groups.
- Treated non-negative `days_employed` values as no valid employment record.
- Grouped income, children count, and family size into interpretable segments.
- Created `bad_flag` from credit status values `2`, `3`, `4`, and `5`.
- Aggregated monthly credit records to one customer-level risk label.
- Merged application records with customer-level credit risk labels using `id`.

The final analytical dataset contains **36,119 customers**, including **613 bad customers**, with an overall bad rate of **1.70%**.

## Dashboard Preview

### Overview

![Dashboard Overview](dashboard/Image-Dashboard_Overview.png)

### Risk Analysis

![Risk Analysis Dashboard](dashboard/Image-Risk_Analysis_Dashboard.png)

### Segment Explorer

![Segment Explorer Dashboard](dashboard/Image-Segment_Explorer_Dashboard.png)

## Key Findings

### 1. Age alone is not a strong risk indicator

Bad rates across age groups are relatively close, ranging from **1.56% to 1.89%**. This suggests that age alone does not strongly differentiate credit risk.

### 2. Employment stability is associated with credit risk

Customers with **0-2 years of employment** show the highest employment-group risk rate at **2.18%**, while customers with **10+ years of employment** show the lowest risk rate at **1.30%**.

### 3. Property ownership is associated with lower risk

Customers who own both a car and property have the lowest asset-ownership risk rate at **1.36%**. Customers who own only a car or own neither asset show higher risk rates of about **2.11%-2.12%**.

### 4. Occupation and housing patterns require sample-size caution

Some occupation and housing groups show high risk rates, but smaller groups may have unstable results. For example, `Low-skill Laborers` and `Office apartment` customers show higher risk rates, but their customer counts are relatively small.

### 5. Multi-variable segmentation reveals stronger risk patterns

The highest-risk stable segment is customers aged **30-39** with **very high income** and only **0-2 years of employment**, with a risk rate of **5.65%**. This is more than three times the overall bad rate of **1.70%**.

This suggests that high income alone does not guarantee low credit risk when employment history is short.

## Business Recommendations

| Segment / Pattern | Recommendation |
|---|---|
| Short employment history | Give closer review to applicants with limited employment history, especially when combined with other risk factors. |
| No valid employment record | Review separately because this group may include pensioners or placeholder employment values. |
| Property ownership | Consider property ownership as a useful risk segmentation factor, but not as a standalone approval rule. |
| Small-sample high-risk groups | Interpret cautiously and avoid strong conclusions without enough customer and bad-customer counts. |
| Multi-variable high-risk segments | Use combined customer profiles for closer review and credit limit assessment. |

## Limitations

- The dataset does not contain actual approval or rejection outcomes.
- The analysis identifies associations, not causal relationships.
- The target is highly imbalanced, with an overall bad rate of only **1.70%**.
- Small customer segments may produce unstable risk rates.
- More detailed financial behavior data, such as debt ratio, repayment amount, spending, and credit limit, would improve the analysis.

## Project Structure

```text
creditcard-approval-analysis/
├── dashboard/
│   ├── Credit-card-Customer-Risk-Analysis-Dashboard.pbix
│   ├── Image-Dashboard_Overview.png
│   ├── Image-Risk_Analysis_Dashboard.png
│   └── Image-Segment_Explorer_Dashboard.png
├── data/
│   ├── cleaned/
│   └── raw/
├── notebooks/
│   ├── application_record_cleaning.ipynb
│   └── credit_record_cleaning.ipynb
├── reports/
│   ├── Credit Card Customer Risk Analysis - Report.pdf
│   └── Credit-Card-Customer-Risk-Analysis- Presentation.pptx
├── sql/
│   └── Credit_card_Customer_Risk_Analysis_EDA.sql
├── .gitignore
└── README.md
```

## Project Files

- [Application Record Cleaning Notebook](notebooks/application_record_cleaning.ipynb)
- [Credit Record Cleaning Notebook](notebooks/credit_record_cleaning.ipynb)
- [SQL EDA Queries](sql/Credit_card_Customer_Risk_Analysis_EDA.sql)
- [Power BI Dashboard](dashboard/Credit-card-Customer-Risk-Analysis-Dashboard.pbix)
- [Final Report](reports/Credit%20Card%20Customer%20Risk%20Analysis%20-%20Report.pdf)
- [Presentation Deck](reports/Credit-Card-Customer-Risk-Analysis-%20Presentation.pptx)

