# Retail Sales and Customer Strategy: findings checkpoint

Date: December 23, 2026. Evidence: SQL outputs shared from pgAdmin through script 28. The full local SQL repository and database have not been independently inspected in this session. Monetary amounts are GBP. Preserve full numeric precision in calculations and round only for presentation.

## Business question and current position

What explains merchandise performance, and which customer purchasing patterns deserve investigation or a measured business intervention?

The project has progressed from source validation to reconciled merchandise reporting and customer diagnostics. We can explain the arithmetic of the observed performance changes. We have not established their causes, completed a retention analysis, estimated intervention effects, or finished the Excel and presentation deliverables.

## Completed foundation

| Work | Evidence and result |
| --- | --- |
| Workbook import | 1,067,371 invoice lines across two source sheets; source metadata retained. |
| Sheet overlap | Equal copies of the December 1–9, 2010 overlap were identified. A documented date boundary retains 1,044,848 base lines. Within-sheet repeated lines remain in the baseline. |
| Line classification | Merchandise candidates, delivery, fees, discounts, manual entries, bad debt, vouchers, adjustments, samples, tests and unresolved codes remain separately traceable. |
| Classification reconciliation | Base versus classified row count, positive value, negative value and net value differences were all zero. This establishes preservation of totals, not the correctness of every classification. |
| Purchase invoice grain | 39,516 invoices contain positive merchandise lines. Checked invoices have no conflicting known customer IDs or countries. The 82 invoices with multiple timestamps stay within the same date, with at most nine minutes between positive lines. |
| Purchase population | 1,015,088 positive merchandise lines total 19,700,954.457; 36,594 invoices have customer IDs and 2,922 do not. |
| Cancellation context | 17,974 cancellation-marked merchandise lines total -719,692.94. Operational net recorded merchandise value is 18,981,261.517. Monthly totals reconcile to these line-level totals. |

## Comparable-period performance

Main comparison: January–November 2010 versus January–November 2011. The incomplete December 2011 is excluded. Values below describe recorded merchandise activity, not audited revenue, profit or cash collected.

| Metric | 2010 | 2011 | Change |
| --- | ---: | ---: | ---: |
| Positive merchandise value | 8,628,418.42 | 8,878,008.02 | +2.89% |
| Cancellation deduction magnitude | 221,407.48 | 286,989.56 | +29.62% |
| Net recorded merchandise value | 8,407,010.94 | 8,591,018.46 | +2.19% |
| Purchase invoices | 18,077 | 17,407 | -3.71% |
| Average positive merchandise value per purchase invoice | 477.31 | 510.03 | +6.85% |

The cancellation deduction change is not a return probability: cancellation records are assigned to their recorded month and have not been matched to original purchases.

## What explains the headline growth?

- Identified-customer positive value was essentially flat: 7,682,808.12 to 7,680,345.50, a baseline change of -2,462.62.
- Unidentified invoices increased from 945,610.30 to 1,197,662.52, a change of +252,052.22. This increase accounts arithmetically for the overall baseline growth. Missing customer IDs describe recording coverage, not a proven customer segment.
- Removing the largest 100 unidentified invoices in each year as a diagnostic leaves positive-value growth of 2.44%, versus the 2.89% baseline. This is a sensitivity, not a reason to remove legitimate invoices.
- A one-copy-per-exact-pattern sensitivity gives approximately 3.00% overall growth and 0.08% identified growth. Therefore, characterize identified value as essentially flat; its tiny baseline decline is not robust to this alternative treatment.
- Unidentified invoice median value rose from 118.50 to 402.03. The shift appears at several quantiles, not just the largest invoice.
- The UK accounts for 96.52% and 97.75% of unidentified positive value respectively. Within unidentified UK invoices, average units rose from 166.83 to 293.70 and average distinct products from 60.32 to 94.45, while value per recorded unit fell from 4.0952 to 3.5275. Larger recorded baskets are consistent with these figures; pricing, customer type and recording changes remain unproven explanations.

## What happened among identified customers?

An exact symmetric decomposition of the essentially flat identified positive value gives: purchasing customer count +75,951.31; invoices per customer -292,034.51; average invoice value +213,620.57. Unrounded contributions reconcile to -2,462.62. Rounded contributions can differ by a penny. These are accounting contributions, not causal effects or recoverable losses.

| Customer presence in the two January–November windows | Customers | Positive value change |
| --- | ---: | ---: |
| Both windows | 2,596 | -288,950.43 |
| 2010 window only | 1,531 | -1,151,173.65 |
| 2011 window only | 1,572 | +1,437,661.46 |

Window-only customers are not automatically newly acquired or churned. The continuing panel is selected using both periods, so it is retrospective rather than a prospective retention cohort.

Within the continuing panel, 1,517 customers had lower positive value, 1,077 had higher value, and two were unchanged. Summed declines of 1,817,718.31 were partly offset by increases of 1,528,767.88.

The 100 largest declines account for 45.20% of summed decreases, leaving 54.80% across the other 1,417 declining customers. Of the 1,517 positive-value decliners, 1,496 also declined on net recorded merchandise value; 21 increased on that measure.

## Latest result: purchasing patterns among the 1,517 decliners

| Invoice count direction | Average invoice value direction | Customers | Summed positive-value decline | Share of summed declines |
| --- | --- | ---: | ---: | ---: |
| Fewer | Lower | 593 | 1,034,738.20 | 56.93% |
| Fewer | Higher | 483 | 578,678.90 | 31.84% |
| More | Lower | 133 | 103,617.11 | 5.70% |
| Same | Lower | 307 | 100,547.59 | 5.53% |
| Fewer | Same | 1 | 136.50 | 0.01% |

Fewer-invoice groups contain 1,077 customers and approximately 88.8% of summed decreases. This is a concentration statement, not a claim that frequency alone caused 88.8% of the decline. Some accounts also have lower invoice values. Group shares use the 1,817,718.31 gross decline denominator, not the continuing panel's 288,950.43 net change. Separately rounded rows sum one penny below the full total; rounded shares sum to 100.01%.

## Next analysis: first-observed customer cohorts

Freeze these definitions before calculating repeat-activity rates:

1. Use identified positive merchandise purchase invoices. These are recorded invoices, not confirmed completed or paid purchases.
2. Find each customer's first observed purchase invoice using all available purchase history before December 1, 2011.
3. Compare monthly first-observed cohorts April–August 2010 and April–August 2011. April 2010 allows four calendar months of initial observed history; August endpoints allow full 90-day follow-up before the fixed cutoff.
4. Measure a subsequent distinct invoice within 30, 60 and 90 elapsed days of the first invoice. Include same-day subsequent invoices in the primary definition. Order tied timestamps by invoice key for deterministic sequencing.
5. Separately measure repeat activity on a later calendar day as a sensitivity. Find the first later-day invoice directly, so a same-day second invoice cannot hide a later third invoice.
6. Require the complete follow-up horizon to end before the December 1 cutoff. Show cohort sizes and eligibility before rates.

Equal follow-up does not eliminate unequal prehistory: 2011 customers have more prior observed history in which to have appeared. First observed does not prove acquisition. Missing IDs, data coverage and later cancellations also limit interpretation. Do not label differences causal or call these true new-customer retention rates.

## What remains for a finished decision-oriented project

- Complete the cohort comparison and its same-day sensitivity; interpret month-level results alongside sample sizes and available history.
- Finish the customer action framework: prioritize accounts for investigation, propose interventions, and specify a holdout-based evaluation and success metrics. Do not present historical declines as guaranteed recoverable value.
- Add useful cumulative reporting: year-to-date values and invoice counts, plus deduplicated cumulative unique-customer counts where needed. Never sum monthly distinct customers into annual customers.
- Finalize the metric dictionary, exception decisions, SQL execution order and reproducibility checks against the actual saved repository.
- Build and validate Excel outputs, then prepare the executive brief, presentation and focused Tableau dashboard. Use a consistent narrative supported by reconciled numbers and explicit limitations.

The standard for completion is defensible definitions, reproducibility and clear decisions. Additional queries should resolve a business uncertainty or a material validation gap.
