# E-Commerce Payment Drop, Retention & RFM Analytics

> **Simulated data** generated with Python, with patterns planted on purpose. Not real company data. Period: 1 Dec 2025 to 30 Nov 2026.

## Executive summary
**Business problem:** traffic is growing, but payments and repeat orders are weakening.

| Finding | Value |
|---|---|
| Android checkout to payment, before vs since 1 August | 83.3% to 56.4% |
| iOS, same periods | 80.7% to 81.8% |
| Month-1 retention, cohorts before vs since June | 20.9% to 11.9% |
| At-Risk segment share of revenue | 27.0% |

**Where the problem is:** Android with E-Wallet, down from 83.9% to 25.5%. Other Android methods are fairly stable. The technical cause still needs checking in payment gateway logs.

**Estimated lost revenue (August to November):** about **Rp648.6 million** from roughly 1,680 orders. Assumption: the payment rate would have stayed at its pre-August level, and lost orders are worth the segment's AOV.

**A/B test (simulated):** 331 users per group needed (MDE 10 points, alpha 0.05, power 80%), about 6 weeks. With the assumed effect, lift was 12.0 points (95% CI 5.5 to 18.4; p < 0.001). AOV guardrail: -10.6%, not significant (p = 0.30), still worth monitoring. This demonstrates the method; it is not proof that a fix works.

## Recommendations, in priority order
1. Audit and fix Android E-Wallet payments (gateway error logs, app version).
2. A/B test the fix, then roll out gradually.
3. Run a win-back campaign for the At-Risk segment.
4. Test a second-order programme for new customers in their first 30 days.

## Pipeline
Python, PostgreSQL (DBeaver), validation, KPI and root cause in SQL, EDA and A/B test, Power BI.

Model: facts `fact_sessions`, `fact_orders`; dimensions `dim_user`, `dim_product`, `dim_date`.

## Dashboard
Five pages in a dark theme: **Overview**, **Funnel**, **Root Cause**, **Retention**, and **RFM**.

- `powerbi/EcommerceAnalytics.pbix`: standalone Power BI Desktop file with embedded data (summarised from the SQL views), ready to open without a local database connection.


<img width="7870" height="4564" alt="EcommerceAnalytics-images-0" src="https://github.com/user-attachments/assets/db9d428c-9338-4fdc-bb99-785c5d3edcab" />
<img width="7870" height="4564" alt="EcommerceAnalytics-images-1" src="https://github.com/user-attachments/assets/33b34eed-3c01-4139-a012-207d3db6290e" />
<img width="7870" height="4564" alt="EcommerceAnalytics-images-2" src="https://github.com/user-attachments/assets/190c7596-0b5a-4e44-9123-ac1e9ef26488" />
<img width="7880" height="4564" alt="EcommerceAnalytics-images-4" src="https://github.com/user-attachments/assets/99c9587f-ab29-41cd-82ba-381feaf5d99f" />
<img width="7880" height="4564" alt="EcommerceAnalytics-images-3" src="https://github.com/user-attachments/assets/537ed8b7-993b-4d50-a4b0-d0dca5e2a6e7" />


## How to run
1. `pip install -r requirements.txt`
2. Generate the simulated CSVs: `python scripts/generate_data.py`
3. In DBeaver, connect to a PostgreSQL database.
4. Run `sql/01_create_tables.sql` as a script. It drops and recreates the `ecommerce` schema.
5. Import the CSVs in this order: users, products, orders, order_items, events.
6. Run `sql/02` to `07` in order.
7. Open the notebooks.
8. Open `powerbi/EcommerceAnalytics.pbix` in Power BI Desktop.

## Validation
720 duplicate event rows are found and removed in `vw_events_clean`. Other checks: 0 issues.

Totals: 16,342 orders, Rp6.38 billion revenue.

## Limitations
- The funnel is per session, with one viewed product per session.
- RFM scores use NTILE, so equal values can fall into different scores.
