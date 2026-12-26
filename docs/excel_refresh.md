# Excel Refresh and Validation

Last verified: December 26, 2026.

Workbook: excel/Retail_Sales_and_Customer_Strategy.xlsx

The workbook presents historical retail analysis and an illustrative customer-initiative decision model.

## Reporting sources

Paths are relative to the project root. Row counts exclude headers.

| CSV in data/processed/ | Destination worksheet | Expected rows |
| --- | --- | ---: |
| declining_customer_review.csv | Customer_Review_Data | 1,517 |
| monthly_performance_running_totals.csv | Monthly_Performance_Data | 22 |
| cohort_repeat_comparison.csv | Cohort_Comparison_Data | 6 |
| customer_coverage_comparison.csv | Customer_Coverage_Data | 4 |

invoice_lines_raw.csv is the source-line export used for PostgreSQL import. It is not a reporting-table input for Excel.

## Refresh procedure

1. Confirm the four reporting CSVs exist in data/processed.
2. If SQL logic or source data changed, regenerate the affected reporting exports before refreshing Excel.
3. Open excel/Retail_Sales_and_Customer_Strategy.xlsx.
4. Select Data > Refresh All and wait for the queries to finish.
5. Refresh the PivotTables after the reporting tables finish loading.
6. Open Controls and inspect all 25 checks.
7. Review the executive figures, charts, and linked decision-model paragraph.
8. Save the workbook.

Excel refresh reads the existing reporting exports. It does not execute PostgreSQL scripts or regenerate CSVs.

If the project folder moves, inspect the Power Query source paths and update them to the new CSV locations.

## Historical reporting benchmarks

Comparison: January–November 2011 versus January–November 2010.

| Check | Expected result |
| --- | ---: |
| Customer-review rows and unique customers | 1,517 |
| Summed historical positive-value decline | £1,817,718.31 |
| Monthly reporting rows | 22 |
| Cohort comparison rows | 6 |
| Coverage comparison rows | 4 |
| 2010 net recorded merchandise value | £8,407,010.94 |
| 2011 net recorded merchandise value | £8,591,018.46 |
| Net recorded merchandise value growth | 2.19% |
| Historical reporting controls | 20 PASS |

Monetary displays use two decimal places. Preserve source precision before aggregation.

## Decision-model baseline

All commercial inputs are hypothetical assumptions.

The Base scenario assumes:
- A 90-day evaluation window.
- 100 eligible accounts contacted.
- A 5-percentage-point incremental purchasing-account rate.
- One incremental order per additional purchasing account.
- £400 average incremental order value.
- 25% contribution margin before initiative costs.
- £5 variable initiative cost per contacted account.
- £250 fixed initiative cost.

Expected Base results:
- Total initiative cost: £750.
- Contribution after initiative costs: −£250.
- Break-even incremental purchasing-account rate: 7.5%.
- Whole additional purchasing accounts needed to cover costs: 8.

Changing assumptions intentionally changes these baseline results.

## Decision-model validation

Five additional checks appear in Controls!A24:D28:

| Check | Expected actual |
| --- | ---: |
| Numeric inputs | 24 |
| Valid scenario assumptions | 3 |
| Contribution reconciliation difference | 0 |
| Break-even reconciliation difference | 0 |
| Zero-response sensitivity reconciliation | 0 |

All five should show PASS. Monetary reconciliation checks allow differences smaller than £0.01.

Functional checks completed:
- Setting the Base incremental rate to 7.5% produced £0 contribution after costs.
- Setting the Base variable contact cost to £10 produced £1,250 total cost, −£750 contribution after costs, and a 12.5% break-even rate.
- Original assumptions were restored afterward.

## Availability and scope

The reporting CSVs and working workbook are local files excluded from Git. They are not included in a repository clone.

This document covers workbook refresh and validation. Complete database setup, SQL execution, and export instructions remain separate documentation work.

Passing controls establishes the specified arithmetic and reporting checks. It does not establish causal intervention effects or measured campaign profitability.
