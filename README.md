# Telecom Customer Churn Analysis: SQL, Power BI and DAX Case Study in Retention and Revenue at Risk

*By Oluwamayowa Adekile · SQL, Power Query, DAX, Power BI*

![Overview dashboard](Screenshot%202026-12-28%20023736.png%201.png)

## Executive summary

A subscription telecom business was losing 1 in 4 customers. I analysed 1,478 synthetic customer records with SQL, Power Query, DAX and Power BI to find who leaves, what is linked to it and where to act first.

- **Customers lost:** 354 of 1,478, a churn rate of 24.0%
- **Monthly billing lost:** £17,470 of £70,818 (24.7%)
- **Month-to-month contracts:** £12,164 of the lost billing, about 70%
- **Active high-risk customers:** 207, billing £9,875 a month

**Main recommendation:** start retention work with month-to-month customers who report low satisfaction or hold a competitor offer.

**Next step:** test that outreach against a held-back group, to measure whether it reduces churn.

## The business problem

A fictional UK telecom provider wants to protect its monthly recurring revenue, and its retention team cannot contact everyone. I set out to answer:

1. How many customers, and how much monthly billing, has the business lost?
2. Which customer groups churn more than average?
3. Which active customers should be contacted first?

## The data

One row per customer, with 26 columns covering demographics, contract, billing, service experience and churn outcome. The analysis uses 1,478 unique customers, and dated churn records run from April to September 2026.

**Source:** a synthetic dataset generated with ChatGPT for portfolio practice.

## Methodology

- **Explore:** queried the data in SQL to check quality and get baseline figures
- **Clean:** handled missing values and data types in Power Query
- **Model:** wrote DAX measures so each metric is defined once
- **Segment:** compared churn rates across customer groups
- **Visualise:** built a three-page Power BI dashboard, from problem to action

## Skills used

- **SQL (MySQL):** CREATE TABLE LIKE, COUNT DISTINCT, CASE WHEN, GROUP BY, subqueries, COALESCE, NULLIF
- **Power Query:** replacing text markers with nulls, setting data types
- **DAX:** CALCULATE, DIVIDE, COUNTROWS, SUM, AVERAGE
- **Power BI:** KPI cards, slicers, visual filters, three-page layout
- **Analysis:** churn and retention, segmentation, revenue at risk, exploratory data analysis

## SQL highlight: who to contact first

```sql
SELECT COUNT(*) AS high_risk_customers,
       ROUND(SUM(Monthly_Charges_GBP), 2) AS monthly_revenue_at_risk
FROM customers_clean
WHERE Churned = 'No'
  AND Contract_Type = 'Month-to-month'
  AND (Satisfaction_Score <= 3 OR Competitor_Offer = 'Yes');
```

## Data cleaning

Missing values were left blank, not replaced with zero:

- Monthly charge: 102
- Satisfaction score: 78
- Support tickets: 48
- Join date: 41
- Total charges: 32
- Age: 26
- Data usage: 23

## DAX examples

```dax
Churn Rate = DIVIDE([Churned Customers], [Total Customers])

Monthly Revenue Lost =
CALCULATE(SUM('churn_customer'[Monthly_Charges_GBP]), 'churn_customer'[Churned] = "Yes")
```

## Results

### Page 1: Overview

![Overview page](Screenshot%202026-12-28%20023736.png%201.png)

- Churn stands at 24.0%, leaving 1,124 active customers and £53,348 in recorded monthly billing.
- Dated monthly churn rose from 39 in April to 76 in September, with dips in June and August. 26 churned customers have no churn date.
- South West (31.7%) and Small Business (27.9%) are above average, though both are modest groups.

### Page 2: Customer churn analysis

![Customer churn analysis page](Screenshot%202026-12-28%20023811.png2.png)

- Month-to-month churn is 31.9%, against 16.4% for one year and 14.8% for two year contracts.
- Price (76) and competitor offers (66) lead the cancellation reasons, about 40% of churned customers.
- Customers scoring 1 or 2 for satisfaction churned at 52.7%, against 18.0% for those scoring 5.
- Churn tends to rise with support tickets.
- Average resolution time was 7.6 hours for churned customers, against 5.9 for active ones.

### Page 3: Revenue at risk and retention

![Revenue at risk and retention page](Screenshot%202026-12-28%20023943.png3.png)

- Standard plans account for the most lost billing (£7,675), then Premium (£6,386) and Basic (£3,409).
- Retention is 78.4% with auto renewal and 71.5% without.
- Discounts show almost no difference (75.6% with, 76.2% without).
- 294 active customers hold a competitor offer.

## Business recommendations

1. **Contact the 207 high-risk active customers**, and compare their churn with a held-back group.
2. **Test an incentive to move month-to-month customers to annual contracts**, tracking take-up and six-month retention.
3. **Review pricing against competitors**, the focus of the two leading cancellation reasons.
4. **Follow up low satisfaction and repeat tickets quickly**, monitoring resolution time and churn.
5. **Trial auto renewal prompts**, tracking enrolment and retention.

## Next steps

- Build a churn risk model, such as a logistic regression, to rank active customers.
- Use SQL window functions to compare tenure groups and rank revenue at risk by region.
- Refresh the dashboard monthly.

## Limitations

- The data is synthetic, and the results show associations, not causes.
- Missing monthly charges mean billing figures are likely to be understated.
- Lost billing is a monthly figure. Over a year it would be about £209,600, as an illustration and not a forecast.
- Some churn dates do not line up with last activity and would need checking.

## Project files
- [SQL script](churn%20customer.sql)
- [Power BI file](churn_customer%20project.pbix) (download and open in Power BI Desktop)
- [Raw synthetic dataset](Customer_Churn_Messy_1500.xlsx) (Excel download)
- [Cleaned dataset](churn_customer%20project.csv)

