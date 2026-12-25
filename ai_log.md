## 21st Dec 

- Understood the problem statement with the help of claude 
- checked -read the M1-M7 requirements myself and matched them with the plan 
- Wrote the status query myself, missed a comma.
- pgAdmin showed a syntax error; AI pointed out the missing comma. Fixed it and the query ran.
  
## 22nd Dec

- City spellings: AI suggested `TRIM + INITCAP`, which missed aliases (Bombay, BLR, Gurgaon, Hyd). Mapped 13 spellings via `CASE` into 4 cities (total: 340,249 rows).
- Refunds: AI assumed refund `order_id`s match `DELIVERED` rows; query showed 0 matches. Kept refunds as standalone negative-GMV rows and removed 123 exact duplicates, leaving 10,005.
- Cleaning counts: AI estimated ~335,630 rows (10,128 refunds); actual verified output was 335,647 rows (10,005 refunds). Confirmed 0 `gmv`/IST-time differences in duplicate pairs before dropping.
- Store-nights: Distinct dates showed 57 nights, but 23 Nov had only 30 `REFUNDED` rows. Used 56 active nights (28 Sep–22 Nov): 16 stores × 56 × 2,300 = ₹2,060,800.
- Ownership: Wrote status, city, `is_test`, duplicate, and NULL checks myself. AI drafted `CASE` mapping, UTC→IST conversion, `orders_clean` CTE, margin, and experiment queries—I ran and verified every count.
  
## 23rd Dec

- Randomisation: checked two ways, city mix (49.5% to 50.5% free_delivery in every city) and pre-launch orders per user (3.41 vs 3.41). No imbalance.
- Tests: I ran the SQL queries. AI explained the z-test and t-test steps and did the calculations (conversion z about 0.88, orders per user t about 6.4, margin t about -14.6).
- AI was incomplete: AI said the margin fall was partly due to high night rider cost. My fee check query showed fee 0.00 for free_delivery vs 25.00 for control, so the waived fee was the main reason.
- Selection: AI pointed out that comparing only converted users is not fair, so the main measure is night orders per assigned user (42,000 users).
  
## 24th Dec

* Dashboard build: Created the interactive Looker Studio (Data Studio) report using `dash_summary` with 5 KPI scorecards, 4 filter controls, city-level bar chart, weekly trend line chart, and city summary table.
* Formatting & fixes: Adjusted alignment, chart sorting, and verified calculated fields so blended metrics (`GMV ~97M`, `Orders ~173k`, `AOV ~558`, `On-time ~68.9%`, `Pre-store margin ~89`) match PostgreSQL outputs.

## 25th Dec

* Repeat rate query: Identified actual table (`orders_clean`) and timestamp column (`created_ist`) after schema check; derived `day` vs `night` (`0–4 AM`) dynamically using `EXTRACT(HOUR FROM created_ist)`.
* Retention finding: Verified night retention (`~70–72%`) is roughly 20 percentage points lower than day retention (`~92%`) across all 4 cities (highest night: Gurugram `72.41%`, lowest: Hyderabad `70.38%`).
* Dashboard polish: Uploaded `repeat_rate.csv` as a separate dataset to avoid schema conflict with `dash_summary`, added the Customer Repeat Rate table, added chart/table titles and margin disclaimer (`-21.52` post-store cost night margin from Q6), reset filters, and verified the **Unlisted** live link in an Incognito window.
* CFO Memo: Used AI to help structure and draft the 1-page CFO Decision Memo; independently verified all numbers against SQL outputs before finalizing.
