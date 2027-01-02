# Pharma Sales Analysis: Where Is Apotex Losing Profit?

**Ihor Symoni** · SQL, R, SQLite, ggplot2

An analysis of 8,399 prescription sales lines (March 2012 to February 2016) covering market share, profit, discounts and distribution costs.

> Developed from a team project by Ihor Symoni, Mencha Tembong and Navid Armanfar in the Business Analysis program at George Brown College. The [team version](https://public.tableau.com/views/assignmentfinalpowerBI/ApotexSalesStory-Group1) was built in Tableau; this repository is a separate SQL and R version. The data is a teaching case and does not describe Apotex's real results.

**My role in the team project:** prepared and joined the data, built Tableau charts and dashboards, analysed the results, and worked on the findings and recommendations.

## Main findings

| Question | Finding |
|---|---|
| How strong is Apotex? | 57.5% of all sales. Share fell from 59.0% to 54.7% in FY2014, then recovered to 58.6% in FY2016. |
| Which region has room to grow? | The South is the largest market. Apotex has its lowest share there (54.2%) but its best margin (12.7%). |
| Where is profit lost? | Spray sells $1.1M but loses $33K. Injectable, aerosol and lotion also lose money. |
| Which segment is weakest? | Human Rx brings in $2.9M at a 2.7% margin, against about 14% in the other two segments. |
| Do discounts matter? | Margin is 13.6% on discounts of 0–3%, and 8–9% on larger ones. |
| Do bigger orders cost more to ship? | Generally yes (Spearman correlation 0.70 per order). |

![Market share by fiscal year](charts/market_share.png)

![Apotex profit by dosage form](charts/profit_by_dosage_form.png)

## Recommendations

1. **Review spray and injectable pricing and costs.** Together they lose about $42K on $1.6M of sales.
2. **Investigate the Human Rx margin.** It is the second-largest segment and earns very little.
3. **Focus growth on the South**, where the market is largest and Apotex's margin is highest.
4. **Test a 3% discount limit** on some accounts before changing policy. The data shows a link between discounts and margin, not a cause.

## A data trap worth knowing

Sales and distribution both hold several rows per order. Joining them directly repeats sales rows and **inflates revenue from $14.9M to $27.5M**. The distribution table is reduced to one row per order first, and [`02_join_check.sql`](sql/02_join_check.sql) confirms the totals still match.

## Files

- [`sql/`](sql): one query per business question
- [`R/run_analysis.R`](R/run_analysis.R): loads the workbook into SQLite, runs the queries, saves the charts
- [`data/`](data): where to put the workbook, which is not published

## Run it

```r
install.packages(c("readxl", "DBI", "RSQLite", "dplyr", "ggplot2"))
```

```bash
Rscript R/run_analysis.R
```
