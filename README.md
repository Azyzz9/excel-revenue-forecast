# Project 5 — Driver-Based Revenue Forecast (Online Retail II)

A 12-month revenue forecast (Dec 2011 – Nov 2012) for a UK online gift retailer, built in Excel from customer-level drivers pulled with SQL. Same business as Project 3 (cohort retention).

---

## 1. Business question

Revenue at this UK online gift retailer is slowing, and new-customer numbers are falling fast. This forecast estimates revenue for the next 12 months (Dec 2011 – Nov 2012) and tests three scenarios, to help management and shareholders decide **where to invest: in keeping existing customers (e.g. a loyalty program) or in attracting new ones.**

---

## 2. Data

- **Source:** Online Retail II (UCI), 1,067,371 rows, Dec 2009 – Dec 2011
- **Cleaning:**
  - Removed rows with no `customer_id` (243,007 rows)
  - Removed cancellations (invoices starting with `C`)
  - Cut December 2011 (see below)
- **Last actual month:** Nov 2011

Active customers fell from **885 in December 2010 to 615 in December 2011**, a drop of about 30%. That looks like a huge decline for one year, but the December 2011 data only covers **9 days** (the dataset ends on 9 December). Comparing it with a full 31-day month would be misleading, and starting the forecast from it would carry that false drop into all 12 forecast months. For this reason, **November 2011 is used as the last actual month.**

---

## 3. Method

**Revenue = Active Customers × Orders per Customer × AOV**

**Active Customers = New + (Last month's active × Retention) + Reactivated**

| Customer type | Definition |
|---|---|
| New | First ever order is this month |
| Retained | Also bought last month |
| Reactivated | Bought before, but skipped at least one month |

**Why reactivated customers were added:** the first version of the model only had new + retained customers. Tested against Nov 2011, it predicted **814** active customers. The real number was **1,665**: 851 customers were missing. They were old customers coming back after a gap.

Forcing the retention rate to fit would have required a retention rate of 108%, which is impossible to explain. A separate "reactivated" column is honest and easy to explain.

Customer types were labelled in SQL with CTEs, `LAG()` and `CASE WHEN`, then checked against hand calculations for Nov 2011 (192 new / 622 retained / 851 reactivated).

---

## 4. Assumptions

Every input for a forecast month uses **the same month last year**. New customers are also adjusted for the year-over-year trend: Nov 2011 had 192 new customers vs 325 in Nov 2010, so the business is getting **59%** of last year's new customers.

**Why same month last year, not an average:** An average of all months would hide the seasonality in this business. Retention averages about 38%, but it drops to 32.6% every December, and active customers fall by almost half from November to December. Using the average would overestimate December by roughly 90 customers, and that error would carry into every month after it. So each forecast month uses **the same month last year**, which keeps the seasonal pattern.

---

## 5. Results

| Scenario | Assumption | 12-month revenue | vs last year |
|---|---|---|---|
| Downside | New-customer trend cut from 59% to ~50% | £7,908,886 | −9.15% |
| **Base** | Same month last year, new customers at 59% | **£8,057,208** | **−7.44%** |
| Upside | +3 pts retention (loyalty program) | £8,451,019 | −2.92% |
| *Last year actual* | *Dec 2010 – Nov 2011* | *£8,705,093* | |

**Base case:** the forecast follows last year's seasonal pattern (Nov → Dec active customers drop 48%, vs 45% last year), adjusted for the decline in new customers.

**Upside:** company history shows retention topping out around 45%. A +3 point increase keeps the best month just under 49%: realistic if a loyalty program works, without assuming a miracle.

**Downside:** returning customers already trust the product and keep buying. New customers are the ones who hesitate, so bad reviews or rising prices hit them first. The downside cuts the new-customer trend from 59% to about 50% of last year.

**Why revenue falls only 7.4% when new customers fall 41%:** The business depends on returning customers. In November 2011, only 11.5% of active customers were new and 88.5% were returning. A 41% drop in a small slice cuts total customers by only about 5%, plus a little more as fewer new customers means fewer to retain the following month.

**Key finding:** even in the Upside, revenue still falls 2.9%. Better retention alone cannot make up for the decline in new customers.

---

## 6. Recommendation

**Focus on retention first.** Returning customers make up 88.5% of active customers, and the Upside scenario shows that just 3 more points of retention adds about **£394k** in revenue. Attracting new customers still matters, but it is secondary: even with better retention, revenue is still forecast to fall 2.9%, so the new-customer decline also needs fixing.

**Next step:** find out *why* new customers are falling (quality, pricing or delivery) with a customer survey.

---

## 7. Limitations

- **Short history:** the data covers only two years, so each month's assumptions are based on a single previous year. One unusual month last year flows straight into the forecast.
- **The model shows what, not why:** it shows that new customers are falling, but not the cause. A customer survey is the recommended next step.
- **Left truncation:** the data starts in December 2009, so every customer that month is labelled "new", and early-2010 new-customer counts are inflated.
- **Reactivated customers are not trended:** comebacks rose from 625 (Nov 2010) to 851 (Nov 2011), but the forecast copies last year's numbers flat. If the rise continues, the forecast is **conservative** on this driver. Part of the rise is likely left truncation, though, so the 36% increase can't be trusted either.

---

## 8. How to reproduce

1. `sql/01_create_and_load.sql`: create the table and load `online_retail_II.csv` (put the CSV in `C:/temp/` on Windows).
2. `sql/02_monthly_history.sql`: active customers, orders and revenue per month (24 rows).
3. `sql/03_customer_types.sql`: new / retained / reactivated customers per month (CTEs + `LAG()` + `CASE WHEN`).
4. `sql/04_nov_2011_checks.sql`: hand checks for Nov 2011 that verify step 3 with a second method (192 / 622 / 851).
5. Paste the outputs of steps 2 and 3 into the `History` sheet.
6. `Base`, `Upside` and `Downside` pull their inputs from `History` with formulas; `Summary` compares the three.

**Tools:** PostgreSQL 18, pgAdmin 4, Excel
