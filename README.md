# Olist E-Commerce Analytics — SQL Queries

This folder contains 5 production-quality SQL queries answering key business questions about the Brazilian E-Commerce Public Dataset by Olist.

Each query is saved as a separate file, fully commented, and runs against a PostgreSQL database with all 9 Olist tables loaded.

---

## Setup Requirements

- **Database:** PostgreSQL 17+ (queries use PostgreSQL-specific syntax)
- **Data:** Brazilian E-Commerce dataset from Kaggle loaded into 9 tables
- **Tools:** Any PostgreSQL client (DBeaver, pgAdmin, psql)

To run: open each `.sql` file in your client, connect to the `olist_analytics` database, highlight the query, and execute (Ctrl+Enter in DBeaver).

---

## The 5 Business Questions

### 1. Revenue Drivers (`01_revenue_drivers.sql`)
**Question:** Which product categories generate the most revenue?

**Top Finding:** `health_beauty`, `watches_gifts`, and `bed_bath_table` lead by revenue, but follow two distinct strategies: beauty is **volume-driven** (high frequency, mid-price), watches is **margin-driven** (lower volume, premium price). Different retention strategies should apply.

---

### 2. Geographic Performance (`02_geographic_performance.sql`)
**Question:** Which states drive the most revenue and customer value?

**Top Finding:** São Paulo has 3x more customers than #2 (Rio de Janeiro), but Rio customers spend **17% more per person** ($172 vs $147). SP is the volume market. RJ is the premium market. A blanket marketing strategy treating all of Brazil the same would miss this.

---

### 3. Customer Cohort Retention (`03_cohort_retention.sql`)
**Question:** What % of customers from each signup month come back?

**Top Finding:** Olist's repeat rate is **only ~3-5%** even for well-aged cohorts. The marketplace acquires customers but does not retain them. The November 2017 Black Friday cohort (7,060 customers) had only 3.16% repeat rate — marketing acquired volume, not loyalty.

**Methodology Note:** Recent cohorts appear to have lower repeat rates due to **right-censoring** (less time to make a 2nd purchase before dataset end). For fair comparison, use "rate at month N after signup" metrics instead of raw cohort rate.

---

### 4. Delivery vs Reviews (`04_delivery_vs_reviews.sql`)
**Question:** Does slow delivery hurt customer ratings? By how much?

**Top Finding (the headline insight):** The gap between fastest (0-3 day) and slowest (30+ day) delivery is **2.23 review stars** (4.48 → 2.25). The relationship is **non-linear** with a clear cliff around day 21:

| Delivery Time | Avg Review |
|---|---|
| 0–3 days | 4.48 ⭐⭐⭐⭐⭐ |
| 4–7 days | 4.40 |
| 8–14 days | 4.31 |
| 15–21 days | 4.14 |
| 22–30 days | 3.61 ⚠️ |
| 30+ days | **2.25** 💥 |

~4,455 orders fall in the worst bucket. This is the **single largest controllable driver of customer satisfaction** at Olist and the clearest ROI opportunity for operational investment.

---

### 5. Top Seller Profile (`05_top_sellers.sql`)
**Question:** Who are the top 10 sellers, and what do they have in common?

**Top Findings:**
- **90% of top sellers are in São Paulo** — structural ecosystem advantage
- **Two distinct archetypes:** specialists (~20-50 products, $300+ avg price) and generalists (200-400 products, $100 avg price). Both reach top revenue.
- **Quality is not required for high revenue** — two top-10 sellers have sub-4-star ratings. Olist's ranking algorithm doesn't sufficiently reward satisfaction.
- The best-balanced seller (#4 in results) combines premium pricing, diverse catalog, and high reviews — the template Olist should clone in seller acquisition.

---

## Technical Notes

### Data Type Workaround
The data was loaded via pandas, which stored date columns as TEXT. Queries that use `DATE_TRUNC` or date arithmetic apply explicit `::timestamp` casts:

```sql
DATE_TRUNC('month', o.order_purchase_timestamp::timestamp)
```

For production use, fix this at the load step by specifying `parse_dates=` in `pd.read_csv()`.

### Patterns Used
- **CTEs** (Common Table Expressions): Q3, Q4, Q5 — improves readability over nested subqueries
- **Aggregate functions** with conditional logic (CASE WHEN inside SUM): Q3
- **Multi-table joins** (up to 4 tables): Q5
- **EXTRACT / EPOCH** for interval-to-days conversion: Q4
- **Bucketing** with CASE WHEN for distribution analysis: Q4

---

## Project Status

This is part of an end-to-end portfolio project. See main project README for:
- Python analysis notebook (Phase 4)
- Power BI dashboard (Phase 5)
- Case study with business recommendations

**Author:** Sirisha Nallaguttahalli Byrareddy
**Last Updated:** May 2026
