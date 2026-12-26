# Retail Sales and Customer Strategy

A PostgreSQL and Excel analysis of retail sales performance, customer purchasing patterns, and priorities for account investigation.

The project examines whether headline growth reflects stronger identified-customer activity and where the retailer should focus further review.

Reproduction instructions: [Database setup and reporting exports](docs/reproduction.md).

## Deliverables

- [Executive brief](docs/executive_brief.md)
- [Management presentation](presentations/Retail_Sales_and_Customer_Strategy_Management_Review.pptx)
- [Reproduction instructions](docs/reproduction.md)
- [Excel refresh and validation](docs/excel_refresh.md)

## Current status

Core SQL analysis, Excel reporting, the illustrative decision model,
executive brief, and management presentation are complete. All 25
workbook controls passed after refresh. Reporting exports 35–37 were
verified in the project PostgreSQL database. Reproduction instructions
are documented. An independent clean-database rebuild remains unverified.

## Data and tools

- Source: UCI Online Retail II, with 1,067,371 source transaction records across two worksheets.
- Main comparison: January–November 2011 versus January–November 2010.
- PostgreSQL: transaction classification, reconciliation, invoice validation, performance analysis, customer comparisons, and reporting outputs.
- Excel: imported reporting tables, PivotTables, charts, executive summary, and validation controls.
- Python: source workbook conversion and export auditing.

Dataset: https://archive.ics.uci.edu/dataset/502/online+retail+ii

## Key findings

| Measure | 2010 | 2011 | Change |
| --- | ---: | ---: | ---: |
| Net recorded merchandise value | £8,407,010.94 | £8,591,018.46 | +2.19% |
| Positive merchandise value | £8,628,418.42 | £8,878,008.02 | +2.89% |
| Purchase invoices | 18,077 | 17,407 | −3.71% |
| Average purchase invoice value | £477.31 | £510.03 | +6.85% |

### Headline growth requires a coverage check

Identified-customer positive merchandise value was essentially flat, declining by £2,462.62. Value recorded without customer IDs increased by £252,052.22.

Review customer-ID capture and recording practices before interpreting the overall increase as customer acquisition or growth in a distinct customer segment.

### Account reviews can be prioritized

Among 1,517 continuing customers whose positive merchandise value declined, the two frequency-related review categories contained 1,070 customers and accounted for 88.2% of summed historical declines.

These categories identify investigation priorities. They do not establish the causes of decline or the amount of recoverable sales.

### Selected cohorts recorded higher repeat activity

For April–August first-observed cohorts with complete follow-up, the 90-day repeat invoice rate increased from 41.32% to 47.09%.

The increase remained positive under a later-calendar-day invoice definition and after standardizing cohort-month mix. Unequal prior observation history limits comparability.

## Analytical approach

1. Preserve source records and audit the import.
2. Investigate worksheet overlap and classify transaction lines.
3. Validate invoice grain and reconcile analysis populations.
4. Compare equivalent periods and customer-ID coverage.
5. Examine large-invoice and repeated-line sensitivity.
6. Decompose identified-customer performance and review account declines.
7. Compare customer cohorts using complete follow-up windows.
8. Export reporting tables and validate Excel outputs.

## Project files

| Location | Contents |
| --- | --- |
| sql/ | 37 numbered analysis and reporting scripts |
| scripts/ | Source workbook export utility |
| docs/ | Source export audit and supporting documentation |
| business_findings_checkpoint_01.md | Earlier findings checkpoint |
| customer_review_action_framework.md | Account investigation and proposed evaluation framework |
| data/ | Local source data and generated exports; excluded from Git |
| excel/ | Local working workbook; excluded from Git |

## Interpretation and limitations

Recorded merchandise value does not establish payment, audited revenue, or profit. Missing customer IDs limit attribution.

First observed purchase does not necessarily mean customer acquisition. Inactivity does not establish churn, and cohort differences do not demonstrate a causal improvement in retention.

Historical account declines are not estimates of recoverable sales. Costs and margins are unavailable, and no campaign impact or realized ROI is claimed.

## Visual previews

Previews from the management presentation.

![Performance overview](images/performance_overview.png)

![Illustrative decision sensitivity](images/decision_sensitivity.png)

## Interview preparation

[Project walkthrough and interview questions](docs/interview_walkthrough.md)

## Attribution

Source: UCI Machine Learning Repository, Online Retail II.
DOI: 10.24432/C5CG6D.
