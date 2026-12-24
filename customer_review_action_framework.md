# Customer review and action framework

Project: Retail Sales and Customer Strategy. Checkpoint date: December 23, 2026. Historical review date: November 30, 2011. Comparison windows: January-November 2010 and January-November 2011.

## Purpose and population

Use the reconciled account table to investigate lower recorded purchasing activity and design a testable response. This is a retrospective portfolio exercise, not a deployed campaign or a prediction of future churn.

The table contains identified customers with positive merchandise purchase invoices in both comparison windows and lower positive merchandise value in 2011. It excludes customers seen in only one window, unidentified invoices, and continuing customers with unchanged or higher positive value. It is one part of the wider customer strategy, not a complete customer segmentation.

The rank orders historical positive-value declines, with customer key breaking ties. It is not an estimate of recoverable sales, profit, future customer value, or response to an intervention.

## Verified controls

The user ran the reconciliation query in pgAdmin and shared the output. These controls describe the database review view; the CSV and Excel import must still be checked separately.

| Control | Verified result |
| --- | ---: |
| Declining continuing customers | 1,517 |
| Summed positive merchandise value decline, GBP | 1,817,718.31 |
| Also lower on net recorded merchandise value | 1,496 |
| Higher on net recorded merchandise value | 21 |
| Missing last-purchase dates or negative recency | 0 |
| Share of summed decline represented by top 20 | 24.18% |

Net recorded merchandise value adds signed cancellation-marked merchandise amounts to positive merchandise value. It excludes fees, delivery, standalone discounts and other nonmerchandise adjustments. Cancellation records are assigned to their recorded period, not matched to an original invoice. Neither positive nor net recorded value is proof of payment, profit or audited revenue.

## Review routes

These are investigation prompts. The database label does not automatically authorize an offer, contact, or campaign.

| Database review focus | What the rule establishes | First investigation | Possible response only after review |
| --- | --- | --- | --- |
| Review cancellation context first | Positive value is lower, but net recorded merchandise value has not fallen. This rule takes precedence over invoice-pattern labels. | Examine cancellation timing and large adjustments in both windows. | Correct or explain records before deciding whether commercial action is warranted. |
| Review frequency and invoice value | Net recorded value fell, invoice count fell, and average positive value per invoice fell. | Inspect ordering cadence, product mix, quantities and the timing of the change. | Test an appropriate service or account intervention if review finds a plausible, addressable issue. |
| Review lower purchase frequency | Net recorded value and invoice count fell, while average invoice value was unchanged or higher. | Compare invoice dates and gaps with the account's own earlier purchasing pattern. | Consider a cadence-based account review or replenishment reminder, subject to confirmed eligibility. |
| Review lower average invoice value | Net recorded value fell; invoice count did not fall, so lower positive value is associated with smaller average invoices. | Inspect basket composition and quantities, with cancellation context alongside them. | Test a relevant assortment or service response; do not assume a price increase or blanket discount is appropriate. |

The data cannot establish stock availability, competitors, customer satisfaction, marketing exposure, product margins or actual customer type. Those may be hypotheses to investigate, not reported findings.

## Add recency context without declaring churn

Days since last positive purchase are measured at November 30, 2011, not today. Do not replace the fixed snapshot with the current date.

| Observed account examples | Evidence from the top-20 output | Interpretation for review |
| --- | --- | --- |
| 18102 and 14156 | Invoice counts 76 to 53 and 83 to 53; last positive purchase 2 and 0 days before the snapshot. | Recent purchases coexist with lower frequency. A generic claim that these accounts stopped purchasing would be incorrect. |
| 13093 and 15808 | Invoice counts 44 to 5 and 15 to 2; gaps of 266 and 297 days. | Inspect the long gaps against historical cadence and account circumstances. The gap alone is not a verified churn label. |
| 17940 | Invoice count increased from 4 to 9 while positive value fell by GBP 19,618.82. | Investigate average invoice value and basket composition rather than attributing this account's decline to fewer invoices. |

Do not impose an unexplained universal inactivity threshold. If a working threshold is required later, define it using business cadence, show sensitivity, and label it as a review rule rather than proven churn.

## Excel deliverable

Use script 33 to export all 1,517 rows and 21 columns. Keep the source CSV in data/processed. Keep the eventual workbook in excel. The export query preserves numeric precision and the full review population; the top 20 are only a display subset.

| Proposed worksheet | Contents and purpose |
| --- | --- |
| Controls | Source filename, snapshot date, comparison windows, row count, unique customer count, monetary totals, net-direction counts and recency checks. |
| Customer_Review_Data | Imported SQL output as a filterable Excel table. Preserve customer_key as text. Keep imported numeric fields and dates correctly typed. |
| Review_Notes | Separate editable table keyed by customer_key and review_as_of_date: review status, reviewer, evidence, working hypothesis, proposed response, eligibility decision and review date. This keeps annotations from being overwritten when the source is refreshed. |
| Review_Summary | PivotTables for customer counts, summed historical decline and net recorded value change by review focus. Provide access to account detail and show that scope excludes window-only and unidentified customers. |

Use currency formatting to display two decimal places while retaining source precision. Calculate the rounded grand total from the underlying values; do not round every imported account amount before summing.

The cumulative_decline_share_pct field is already on a 0-100 scale. A value of 24.18 means 24.18 percent. Use a number format with a literal percent sign, or divide by 100 in a separate display column before applying Excel's standard percentage format. Do not sum cumulative shares or average invoice values to create a portfolio metric. A combined average invoice value requires summed positive value divided by summed invoice count.

Before interpreting the workbook, check: 1,517 data rows and unique customer keys; ranks 1 through 1,517; rounded summed decline GBP 1,817,718.31; net-direction counts 1,496 lower and 21 higher; zero recency issues; snapshot date November 30, 2011. The last ranked account should reach a cumulative decline share of 100 percent. These are import checks, not additional business discoveries.

## Proposed intervention evaluation

No intervention has been run. The following is an evaluation design to discuss, not an achieved result.

1. Review records and commercial circumstances before defining eligible accounts. Do not automatically include all 1,517, and do not treat the 21 net-value increasers as equivalent to confirmed net decliners.
2. Freeze an eligibility date, the proposed response, assignment rules, outcome definitions and follow-up duration before observing test outcomes. Eligibility and ranking must use information available at that date.
3. Randomly assign eligible accounts to the proposed response or usual practice, balancing important baseline differences where appropriate. Keep assignment at customer level to avoid mixing multiple invoices from one account across groups.
4. A provisional 90-day evaluation window aligns with the cohort diagnostics, but final duration and sample size require account cadence, baseline variability, intervention cost and a meaningful minimum effect. Decide these before launch.
5. A proposed primary outcome is positive merchandise value per assigned eligible account over the fixed follow-up window. Secondary outcomes include later-day repeat invoice activity and invoice count per assigned account. Report cancellation deductions and net recorded merchandise value alongside the primary measure so extra positive invoices cannot conceal adverse cancellation activity.
6. Analyze customers as assigned, including those who do not respond or purchase. Compare treatment with control, report uncertainty and review guardrails. A simple before/after increase or an analysis limited to responders does not establish incremental impact.
7. Evaluate profit or ROI only if reliable margin and intervention-cost data become available. Historical decline is not a forecast of recovery, and this source does not supply the required profitability inputs.

The completed project should distinguish three things clearly: observed findings, explanations still requiring evidence, and proposed actions that require evaluation.
