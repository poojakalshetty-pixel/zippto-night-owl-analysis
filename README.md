# Zippto Night Owl — Unit Economics, Retention & Experiment Analysis

**India AI Open (Data Analyst — Build Level, Round 2 Submission)**  
**Author:** Pooja Kalshetty  
**Submission Date:** December 25, 2026  
**Live Dashboard:** [Looker Studio — Zippto Night Owl Dashboard](https://datastudio.google.com/reporting/a805a8f2-08c8-4cf0-bf5e-01028d57aa65)  

---

## Executive Summary
This project evaluates the **Zippto Night Owl** initiative (12:00 AM – 4:00 AM IST, launched 28 Sep 2026) across Bengaluru, Mumbai, Hyderabad, and Gurugram using cleaned PostgreSQL data (`340,249` raw rows → `335,647` clean rows)[cite: 7, 8]. While blended platform performance shows healthy pre-store-cost margins (**₹88.99/order**), night-specific orders turn **cash-flow negative at -₹21.52/order once fixed store costs are allocated** (16 stores × 56 active nights × ₹2,300 = ₹2,060,800). Additionally, night customer retention trails daytime retention by **~20 percentage points** across every city (**~71%** night vs. **~92%** day).

**Recommendation:** **Do not scale Night Owl across new zones.** Pause expansion, implement a night-only Minimum Order Value (MOV) / convenience fee, consolidate night fulfillment into anchor hubs, and run a 4-week profitability pilot in **Gurugram**.

---

## Key Findings

### 1. Platform Baseline (Blended, Before Store Cost)
* **Orders:** 173,726
* **GMV:** ₹97.00M
* **AOV:** ₹558.37
* **On-Time %:** 68.90%
* **Margin per Order (Before Store Cost):** ₹88.99 *(overall day + night; excludes overnight store overhead)*

### 2. Night Owl Unit Economics (After Store Cost)
* **Night Margin (After Store Cost):** **-₹21.52/order** *(net loss-making on every night order)*

### 3. Customer Retention by City & Hour Band
| City | Day Customers | Day Repeat Rate | Night Customers | Night Repeat Rate | Retention Gap |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **Bengaluru** | 13,658 | 91.98% | 3,893 | 71.15% | -20.83 pp |
| **Mumbai** | 12,021 | 92.51% | 3,406 | 71.76% | -20.75 pp |
| **Gurugram** | 7,190 | 92.29% | 1,979 | 72.41% | -19.88 pp |
| **Hyderabad** | 7,126 | 92.03% | 1,955 | 70.38% | -21.65 pp |

### 4. M4: Free-Delivery Experiment Readout (`sql/05_experiment.sql`)
* **Design:** Free delivery vs. Control across **42,000 assigned users** (all assigned users used as denominator to avoid selection bias)[cite: 9].
* **Randomisation Checks:** Balanced across city mix (**49.5%–50.5%** `free_delivery` share in every city)[cite: 9] and pre-launch orders/user (`3.41` vs. `3.41`).
* **Statistical Test Highlights:** Conversion `z ≈ 0.88`, orders/user `t ≈ 6.4`, margin `t ≈ -14.6` (margin drop driven primarily by waived ₹25 delivery fee: ₹0.00 vs. ₹25.00).

### 5. Bonus: Do Night Users Order More During the Day? (`sql/06_bonus_day_night.sql`)
**No, slightly less during the day — but more overall.**
| User Group | Total Customers | Avg Day Orders | Avg Night Orders | Avg Total Orders |
| :--- | :---: | :---: | :---: | :---: |
| **Day-Only Users** | 31,366 | 7.20 | 0.00 | 7.20 |
| **Night Users** | 8,968 | 6.89 | 3.27 | 10.17 |

* Night users average **6.89 day orders** vs. **7.20** for day-only users (`-0.31` orders / `-4.3%`).
* Adding **3.27 night orders** lifts total volume to **10.17 orders/customer** (`+41.3%` higher than day-only users).

---

## Core 12 Questions & Data Cleaning
All **12 mandatory business questions** (`Q1–Q12`, starting with `Q1: 316,981 delivered orders after cleaning`) are answered and commented in [`sql/04_answers.sql`](sql/04_answers.sql)[cite: 8].

### Data Cleaning Summary (`sql/03_orders_clean.sql`)
Raw data (`340,249` rows) was cleaned in PostgreSQL to produce `orders_clean` (`335,647` rows: 316,981 delivered, 8,661 cancelled, 10,005 refunded)[cite: 7]:
* **City spellings:** Standardized 13 spellings via `CASE` mapping into 4 canonical cities (`Bengaluru`, `Mumbai`, `Gurugram`, `Hyderabad`)[cite: 7].
* **Test orders:** Removed `917` test rows (`is_test = 'False'`)[cite: 7].
* **Timestamps:** Converted `102,224` UTC (`legacy_pos`) rows to IST (`UTC + 5h30m`).
* **Duplicates:** Removed `3,685` exact duplicate rows (keeping 1 per `order_id` + `status` after verifying 0 differences in `gmv`, `discount`, `delivery_fee`, and IST time)[cite: 7].
* **Refunds:** Retained `10,005` standalone negative-GMV refund rows after removing `123` exact duplicates[cite: 7].
* **Store-nights:** Verified `56` active store-nights (28 Sep – 22 Nov), excluding 23 Nov (only 30 `REFUNDED` rows).

Full details are documented in [`Report/cleaning_log.txt`](Report/cleaning_log.txt).

---

## Repository Structure
```text
zippto-night-owl-analysis/
├── README.md                                  # Project overview, findings & dashboard link
├── ai_log.md                                  # AI usage, verification checks & corrections log
├── Report/
│   ├── cleaning_log.txt                       # Step-by-step data cleaning log
│   └── Zippto_Night_Owl_CFO_Decision_Memo.docx # 1-page executive CFO memo (PDF/DOCX)
└── sql/
    ├── 03_orders_clean.sql                    # Data cleaning & standardization query
    ├── 04_answers.sql                         # Answers to all 12 core business questions
    ├── 05_experiment.sql                      # M4 free-delivery A/B experiment analysis
    └── 06_bonus_day_night.sql                 # Bonus query: day vs. night order frequency
```

---

## Tools & AI Verification
* **Tools:** PostgreSQL (pgAdmin), Looker Studio, GitHub
* **AI Judgment:** AI (Gemini) assisted with query drafting, Looker Studio troubleshooting, and documentation. All SQL outputs, row counts, and assumptions were independently verified against raw database tables (including catching AI errors on city spelling normalization, refund `order_id` matching, and margin drop drivers — logged in [`ai_log.md`](ai_log.md)).
