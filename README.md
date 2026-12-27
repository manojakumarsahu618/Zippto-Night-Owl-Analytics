# Zippto Night Owl – Night Delivery Business Performance Analysis

**End-to-End Data Analytics Project | Python | MySQL | Power BI**

## Project Overview

This project analyzes the business performance of Zippto's night-delivery operations using order-level data collected over 16 weeks.

The objective is to evaluate night-delivery demand, revenue, contribution margin, delivery performance, customer retention, refunds, city-level profitability, and the impact of a free-delivery experiment.

The analysis follows an end-to-end data analytics workflow, starting with raw data inspection and cleaning in Python, followed by SQL-based business analysis and an interactive Power BI dashboard.

## Business Problem

Zippto launched its night-delivery service on **28 September 2026**. Management needs to understand whether this service is generating sustainable business value.

The key business challenges include:

- Measuring night-delivery demand compared with daytime operations.
- Identifying cities with high demand but poor profitability.
- Understanding the impact of rider, packaging, and night store operating costs.
- Monitoring on-time delivery performance and customer refunds.
- Measuring repeat night-order customer behavior.
- Evaluating whether free delivery increases night-order frequency.

## Project Objectives

1. Clean and transform raw operational datasets using Python and Pandas.
2. Analyze business performance using MySQL.
3. Calculate business KPIs, profitability, and operational metrics.
4. Build an interactive Power BI dashboard.
5. Identify business problems and recommend data-driven solutions.

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Python | Data cleaning and transformation |
| Pandas | Data manipulation and preprocessing |
| NumPy | Numerical operations |
| Jupyter Notebook / Google Colab | Data analysis environment |
| MySQL | Data storage and business analysis |
| SQL | Joins, CTEs, aggregations, window functions |
| Power BI | Interactive dashboard and visualization |
| DAX | KPI and business metric calculations |
| Git & GitHub | Version control and project documentation |

## Dataset Description

The project uses the following datasets:
**Raw Datasets:** [Zippto raw files](https://drive.google.com/drive/u/0/folders/13PRfkT4kJXJHzVnLXKbPHndFltiyu22F).

| Dataset | Description |
|---|---|
| orders.csv | Order transactions, GMV, discounts, delivery fees, delivery times and status |
| customers.csv | Customer information and signup details |
| stores.csv | Store information and night-enabled status |
| riders.csv | Rider information |
| experiment_assignment.csv | Customer assignment to free-delivery and control groups |
| cost_sheet.json | Business revenue and operating cost assumptions |
| cost_rider_by_hour.csv | Rider cost per order by hour |
| questions.md | Official business questions |

The raw order dataset contains approximately 340,000 rows covering 16 weeks of operations.

## Business Definitions

The following definitions are used consistently throughout the analysis:

- **Night:** Orders placed between 00:00 and 04:00 IST (00:00 inclusive, 04:00 exclusive).
- **Day:** All orders outside the night period.
- **Since Launch:** Orders placed on or after 28 September 2026, 00:00 IST.
- **Delivered Orders:** Only successfully delivered orders are included in the order-performance analysis.
- **Refunds:** Refunds are recorded as separate negative transactions and linked to the original order using order_id.
- **Net GMV:** GMV minus refunded GMV.
- **On-time Delivery:** Delivered within or equal to the promised delivery time.

## Data Cleaning and Transformation – Python

Performed data preprocessing using Python and Pandas.

Key activities:

- Imported and inspected all raw CSV and JSON datasets.
- Standardized column names and text values.
- Removed exact duplicate rows without incorrectly removing valid refund transactions.
- Standardized inconsistent city names.
- Excluded test orders from business analysis.
- Converted timestamps from UTC to IST using source-system timezone rules.
- Created date, hour, week, and night/day classification columns.
- Identified orders placed since the night-delivery launch.
- Separated delivered orders and refund transactions.
- Aggregated refunds by order_id and linked them to delivered orders.
- Calculated net GMV, revenue, delivery performance, and hourly rider costs.
- Prepared store-night cost data, including eligible store-nights with zero orders.
- Exported cleaned datasets for SQL and Power BI analysis.

 **Cleaned datasets:** [Zippto Cleaned files](https://drive.google.com/drive/u/0/folders/1rFccBRdfwv4uWkqRbJENO8lr9GhKNssv).

## SQL Business Analysis – 12 Business Questions

Used MySQL to answer the following business questions:

| No. | Business Question | Analysis |
|---|---|---|
| 1 | How many delivered orders are there after cleaning across all 16 weeks? | Total delivered orders |
| 2 | What is the net GMV by city since launch, and how do cities rank? | City-wise net GMV and ranking |
| 3 | What percentage of orders since launch are night orders? | Night order share |
| 4 | What is the average GMV order value for night and day orders? | Night vs day AOV |
| 5 | What is the on-time delivery percentage for night and day orders? | Delivery performance |
| 6 | What is the contribution margin per order for night and day operations? | Contribution profitability |
| 7 | Which city has the most negative contribution per night order? | City-level night profitability |
| 8 | What percentage of night customers placed two or more night orders? | Night repeat rate |
| 9 | What is the refund rate for night and day orders? | Refund analysis |
| 10 | How many exact duplicate order rows were removed? | Data quality audit |
| 11 | How many raw rows had timestamps stamped in UTC? | Timestamp audit |
| 12 | How many night orders per assigned user did free-delivery and control groups place, and what was the percentage lift? | Experiment analysis |

### SQL Concepts Used

- SELECT, WHERE, GROUP BY, ORDER BY
- INNER JOIN and LEFT JOIN
- Aggregate functions: SUM, COUNT, AVG
- CASE WHEN conditional logic
- Common Table Expressions (CTEs)
- Window functions: DENSE_RANK, ROW_NUMBER
- Subqueries and customer-level aggregations
- Data quality validation

## Business Results – SQL Answers

The following table records the final results produced by the SQL queries. Populate it with actual values after executing the analysis.

| No. | Result / KPI | Actual Result |
|---|---|---|
| 1 | Total delivered orders (16 weeks) | [317K orders] |
| 2 | City-wise net GMV and rank | [Bengaluru ranks 1st with 60.68M, Mumbai ranks 2nd with 54.56M, Gurugram ranks 3rd with 32.27M, Hyderabad ranks 4th with 31.72M] |
| 3 | Night order share (%) | [24% displayed] |
| 4 | Night AOV vs Day AOV | [Night: ₹562.99 ; Day: ₹567.86] |
| 5 | Night vs Day on-time delivery (%) | [Night: 68% ; Day: 68%] |
| 6 | Night vs Day contribution per order | [Night: ₹43.29 ; Day: ₹94.21] |
| 7 | City with lowest night contribution per order | [City is Hyderabad with ₹31.53] |
| 8 | Night repeat rate (%) | [66% displayed] |
| 9 | Night vs Day refund rate (%) | [Dashboard displays 0.00 overall; separate night/day result also displays 0.00] |
| 10 | Exact duplicate rows removed | [1133 rows] |
| 11 | Raw UTC-stamped timestamp rows | [102044 rows] |
| 12 | Free-delivery vs control night orders per assigned user and lift (%) | [3% vs 101%] |

Detailed SQL queries and their outputs are documented in the `sql/` and `reports/` folders.

## Power BI Dashboard

Developed a three-page interactive Power BI report to monitor business performance and support management decisions.

### Page 1 – Executive Business Overview

**KPIs**
- Total Delivered Orders
- Net GMV
- Net Revenue
- Total Contribution
- Night Order Share
- Refund Rate

**Visualizations**
- Daily orders trend
- Night vs day order volume
- City-wise net GMV
- Night vs day order distribution
- City-wise contribution

![Executive Overview](1Capture.PNG)
### Page 2 – Night vs Day Operations

**KPIs**
- Night Orders
- Day Orders
- Night AOV
- Day AOV
- Night On-time Delivery %
- Day On-time Delivery %
- Night Contribution per Order
- Day Contribution per Order

**Visualizations**
- Orders by hour
- Night vs day on-time delivery comparison
- Average delivery time trend
- Night vs day contribution per order
- City-wise operational performance matrix

![Night vs Day Operations](2Capture.PNG)

### Page 3 – City, Store and Profitability Analysis

**KPIs**
- Total Night Store Cost
- Night Contribution
- Night Contribution per Order
- Night Customers
- Night Repeat Customers
- Night Repeat Rate

**Visualizations**
- City-wise night contribution
- Night store operating cost by city
- Night orders vs contribution scatter chart
- Store-wise profitability matrix
- City-wise refund rate
- Weekly night order trend

![Profitability Analysis](3Capture.PNG)

### Interactive Filters

- Order Date
- City
- Store
- Night / Day
- Order Source
- Night-enabled Store
- Experiment Group


## Key Business Insights and Recommendations

The analysis is intended to identify:

- Whether night delivery generates positive contribution per order.
- Which cities have the highest and lowest night profitability.
- Whether night delivery delays are higher than daytime delays.
- Whether refund rates differ between night and day.
- Whether night customers demonstrate repeat purchasing behavior.
- Whether free delivery improves night-order frequency.
- Whether the increase in demand justifies the additional operating cost.

Final findings and recommendations should be updated using the actual SQL outputs and Power BI results.

## Project Workflow

Raw Datasets → Python Data Cleaning → Cleaned CSV Files → MySQL Database → SQL Business Analysis → Power BI Dashboard → Business Insights → Recommendations

## Repository Structure

```text
Zippto-Night-Owl-Analytics/
│
├── README.md
├── data/
├── notebooks/
├── sql/
├── powerbi/
│   └── screenshots/
├── reports/
└── requirements.txt
```

## How to Run the Project

1. Obtain the source datasets from the authorized dataset provider.
2. Install the required Python libraries.
3. Run the notebooks in sequence.
4. Export the cleaned CSV datasets.
5. Import the cleaned datasets into MySQL.
6. Execute the SQL scripts to reproduce the 12 business analyses.
7. Open the Power BI report and refresh the data sources.
8. Review the dashboard and document the findings.

### Python Requirements

Install the required packages:

```bash
pip install pandas numpy matplotlib seaborn jupyter
```

## Skills Demonstrated

- Data Cleaning and Transformation
- Exploratory Data Analysis
- SQL Querying and Business Analysis
- Data Modeling
- DAX Measures and KPI Development
- Power BI Dashboard Development
- Business Problem Solving
- Operational and Financial Analysis
- Data Quality Validation
- Business Recommendations

## Disclaimer

This repository is intended for educational and portfolio demonstration purposes. Dataset usage and redistribution must follow the original dataset provider's terms.

---

**Project Category:** Data Analytics | Business Intelligence | E-commerce Operations

**Tools:** Python | Pandas | MySQL | Power BI | DAX | GitHub
