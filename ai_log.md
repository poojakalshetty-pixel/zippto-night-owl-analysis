## 21st Dec 
- Understood the problem statement with the help of claude 
- checked -read the M1-M7 requirements myself and matched them with the plan 
- Wrote the status query myself, missed a comma.
- pgAdmin showed a syntax error; AI pointed out the missing comma. Fixed it and the query ran.
  
## 22nd Dec
- City spellings: AI first said TRIM + INITCAP would be enough. It was wrong, because names like Bombay, BLR, Bangalore, Gurgaon and Hyd are different names, not just case or space issues. I found 13 spellings, fixed them with a CASE mapping, and checked that I got 4 cities and the total was 340,249.
- Refunds: AI assumed a refund row's order_id would match a DELIVERED row. I checked with a query and got 0 matches, so the assumption was wrong. I kept refunds as standalone negative-GMV rows. I only removed 123 refund rows that were exact duplicate copies (same order_id, status, gmv and IST time), leaving 10,005.
- Cleaning counts: AI expected about 335,630 rows and 10,128 refunds to remain after cleaning. My query gave 335,647 rows and 10,005 refunds. Before removing duplicates I checked that gmv and IST time were the same in every duplicate pair (query returned 0 differences), so removing the copies was safe.
- Nights: I assumed 56 nights for the store cost (28 Sep to 22 Nov). My distinct-date query showed 57. I checked the dates and found that 23 Nov had only 30 REFUNDED rows, with no delivered or cancelled orders, so it was not a real store-night. 56 was correct, and the store cost is 16 stores x 56 nights x 2300 = 2,060,800.
- Queries I wrote myself: status counts, city counts, is_test counts, duplicate counts (COUNT vs COUNT DISTINCT) and the NULL check. AI wrote the first version of the city CASE mapping, the UTC to IST conversion, the orders_clean query (CTE + ROW_NUMBER), the margin queries and the experiment query. I ran each one, checked the counts, and verified the results against the totals.
- 
## 23rd Dec
- Randomisation: checked two ways, city mix (49.5% to 50.5% free_delivery in every city) and pre-launch orders per user (3.41 vs 3.41). No imbalance.
- Tests: I ran the SQL queries. AI explained the z-test and t-test steps and did the calculations (conversion z about 0.88, orders per user t about 6.4, margin t about -14.6).
- AI was incomplete: AI said the margin fall was partly due to high night rider cost. My fee check query showed fee 0.00 for free_delivery vs 25.00 for control, so the waived fee was the main reason.
- Selection: AI pointed out that comparing only converted users is not fair, so the main measure is night orders per assigned user (42,000 users).
