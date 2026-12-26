# Retail Sales and Customer Strategy: Interview Walkthrough

Independent retrospective portfolio case study using PostgreSQL and Excel. The main comparison is January–November 2011 versus January–November 2010. Proposed actions and initiative economics are hypothetical.

## A 90-second explanation

I built a PostgreSQL and Excel case study to examine retail performance and decide where management should investigate next. I started with 1.07 million source transaction records, preserved the raw data, reviewed worksheet overlap and transaction exceptions, and built invoice-level reporting.

Net recorded merchandise value increased 2.19%, but identified-customer positive merchandise value was essentially flat. The positive-value increase occurred among invoices without customer IDs. That led me to prioritize checking recording practices before interpreting the result as customer growth.

I also built a review list for 1,517 continuing customers with lower positive merchandise value. Two frequency-related categories contained 1,070 customers and 88.2% of historical declines within that selected population. Those categories guide investigation rather than proving why customers purchased less.

I then tested illustrative initiative economics. Under the Base assumptions, the proposal would lose £250 and require a 7.5-percentage-point incremental purchasing response to break even. I documented 25 workbook controls, reporting exports, and the proposed evaluation design. My recommendation was to validate customer identification and account circumstances, then confirm real costs and margins before deciding whether to pilot an intervention.

## A three-minute evidence walkthrough

Use the management presentation already saved in presentations/.

| Slides | What to explain | Approximate time |
| --- | --- | ---: |
| 2–3 | Explain the difference between headline growth and identified-customer activity. Keep net and positive merchandise value distinct. | 40 seconds |
| 5 | Define the selected declining-account population and the denominator behind 88.2%. | 30 seconds |
| 6 | Explain the repeat-invoice definitions, cohort eligibility, and unequal prior observation history. | 30 seconds |
| 7–8 | Show the assumed costs and margin, Base loss, break-even response, and sensitivity to other assumptions. | 40 seconds |
| 9 | Explain the investigation gates and the proposed randomized pilot, without claiming an implemented result. | 30 seconds |

Use the remaining time for questions. Choose the exhibits relevant to the role rather than trying to explain every SQL script.

## Numbers to know and their scope

| Measure | Value and denominator |
| --- | --- |
| Raw source records | 1,067,371 across two worksheets, before the cross-sheet overlap treatment. |
| Reporting periods | January–November in both 2010 and 2011. |
| Net recorded merchandise value | £8,407,010.94 in 2010 and £8,591,018.46 in 2011, a 2.19% increase. |
| Positive merchandise value | £8,628,418.42 and £8,878,008.02, a 2.89% increase. |
| Identified-customer positive-value change | −£2,462.62. |
| Unidentified positive-value change | +£252,052.22. Unidentified is an ID-coverage category. |
| Declining continuing-customer review | 1,517 identified customers purchasing in both comparison windows with lower positive merchandise value in 2011. |
| Two frequency-related review categories | 1,070 customers and 88.2% of summed historical declines within that review population. |
| Selected first-observed cohorts | April–August, 1,164 eligible customers in 2010 and 533 in 2011, with complete 90-day follow-up. |
| Primary 90-day repeat rate | 481/1,164 = 41.32% and 251/533 = 47.09%. Difference +5.77 percentage points. |
| Model Base scenario | 100 hypothetical contacts, 5 pp incremental purchasing response, 1 incremental order per additional purchasing account, £400/order, 25% margin, £5/contact and £250 fixed. |
| Model result | £750 total initiative cost, −£250 contribution after costs. Break-even is 7.5 pp, or 8 whole additional purchasing accounts under the discrete-count illustration. |
| Validation | 20 historical reporting controls plus 5 decision-model controls passed after the user's local refresh. Export scripts 35–37 also ran in the project PostgreSQL database. A separate independent clean-database rebuild remains unverified. |

## Questions to prepare for

### How did you define an order?

A qualifying purchase invoice is one validated invoice containing eligible positive merchandise lines. The purchase-order view groups those lines by invoice key. Customer, country and timestamp checks support that aggregation. Order count is an invoice count, rather than a count of transaction lines.

### Did you remove duplicate records?

I preserved raw source records and their worksheet/row references. The baseline resolves verified cross-sheet overlap using the dated source split. It retains repeated lines within a sheet. A separate sensitivity query examines the effect of keeping one copy per repeated pattern.

### Why exclude December from the main comparison?

The final source month is incomplete. Using January–November in both years gives equivalent complete reporting windows. December history can still contribute to other explicitly defined historical analysis, such as first-observed customer history before the cohort cutoff.

### Why keep invoices without customer IDs?

They remain part of eligible business totals. I exclude them only from analysis that requires customer identity. I compare coverage separately because missing IDs limit customer attribution. The data does not establish whether unidentified invoices belong to a distinct customer segment.

### Did customer retention improve?

Selected first-observed cohorts recorded higher repeat-invoice activity under the defined windows. The analysis compares descriptive rates. Longer prior observation history in 2011 and other selection differences limit interpretation. First observed does not establish acquisition, and an invoice does not establish a paid or completed purchase.

### What does the 88.2% finding mean?

It is the combined share of summed historical positive-value declines in two frequency-related review categories, among the 1,517 selected declining continuing customers. It is not a share of retailer-wide sales or an estimate of recoverable sales. The labels identify investigation routes.

### Why did you include cancellation context?

Positive merchandise value can fall while net recorded merchandise value rises because cancellation activity differs across periods. The review framework prioritizes cancellation context for those cases. Cancellations use their recorded period and are not matched to an original purchase invoice.

### Is the decision model a profitability forecast?

It is an illustrative scenario and break-even calculation. The source lacks verified margins, intervention costs and campaign response. I keep those assumptions separate from observed reporting and show how the conclusion changes across response and margin combinations.

### How did you check the model?

I reconciled contribution directly to the assumptions and tested the break-even calculation. Setting the Base response to 7.5% produced zero contribution after costs. Raising contact cost from £5 to £10 produced a £1,250 total cost and 12.5% break-even response. I restored the original assumptions afterward. The sensitivity table ties the economics to response and margin.

### What would you do with better business access?

I would inspect the customer-ID recording process and review prioritized accounts with business context. Then I would obtain real costs and margins, establish intervention eligibility, and decide whether a pilot is justified. A pilot would randomize accounts against usual practice, measure all assigned accounts over a predefined window, and monitor net value and cancellations alongside positive merchandise value. Sample-size planning requires baseline variability and a meaningful minimum effect.

## SQL to open if asked for implementation evidence

| File | What it demonstrates |
| --- | --- |
| sql/09_classify_invoice_lines.sql | Traceable classification and reconciliation. |
| sql/11_validate_purchase_invoices.sql | Invoice-grain validation before aggregation. |
| sql/23_identified_driver_decomposition.sql | Symmetric allocation of interactions and reconciliation to observed change. |
| sql/29_customer_cohort_setup.sql | Frozen first-observed definitions and repeat-event sequencing. |
| sql/31_customer_cohort_comparison.sql | Pooled counts and cohort-month standardization. |
| sql/32_declining_customer_review.sql | Rule-based investigation priorities and a fixed historical snapshot. |
| sql/34_monthly_performance_running_totals.sql | January-reset windows and weighted YTD average invoice value. |
| sql/35_export_monthly_performance.sql through sql/37_export_customer_coverage.sql | Explicit workbook export columns and percentage units. |

The existing workbook and data do not need to be rebuilt to use this walkthrough.
