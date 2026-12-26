# Bookshop sales analysis

**Why did the shop earn less in December despite selling more?** In this simulated Bangladesh bookshop, net sales rose 4.9% from November to December, but gross profit fell 29.6%. Fiction accounted for almost two thirds of the decline.

[**Explore the dashboard**](https://slayer-xd-git.github.io/bookshop-sales-analysis/) &nbsp; · &nbsp; [Download the Excel workbook](https://github.com/Slayer-xD-GIT/bookshop-sales-analysis/raw/main/Bookshop.xlsx) &nbsp; · &nbsp; [Read the PostgreSQL queries](sql/02_analysis.sql)

[![Interactive dashboard comparing December and November sales, gross profit and category performance](images/dashboard.png)](https://slayer-xd-git.github.io/bookshop-sales-analysis/)

## What changed

The dataset covers 720 valid orders across four cities, eight titles and four categories in 2025. All amounts are in Bangladeshi taka (BDT). The figures are synthetic and contain no customer information.

| Metric | November | December | Change |
| --- | ---: | ---: | ---: |
| Orders | 77 | 84 | +7 |
| Net sales | 78,505 | 82,340 | +3,835 |
| Gross profit | 25,385 | 17,870 | −7,515 |
| Gross margin | 32.34% | 21.70% | −10.63 percentage points |
| Effective discount | 5.76% | 15.72% | +9.97 percentage points |

Changes use unrounded values. Gross margin is total gross profit divided by net sales. The effective discount divides the total discount by the value of all copies at list price.

### Where the profit went

| Category | November profit | December profit | Change |
| --- | ---: | ---: | ---: |
| Fiction | 10,335 | 5,395 | −4,940 |
| Technology | 5,800 | 3,570 | −2,230 |
| Academic | 3,310 | 2,740 | −570 |
| Children | 5,940 | 6,165 | +225 |

Fiction sales fell from 65 to 46 copies. For one title, *River Stories*, gross profit per copy also fell from BDT 143.18 to BDT 105.63. The sample generator deliberately assigns deeper discounts in December. Product mix and volume also changed, so the comparison cannot isolate the effect of discounting.

**Recommendation.** Before repeating the December promotion, compare the same titles at different discounts and check whether stock shortages affected sales. The order data alone cannot establish whether a book was out of stock.

## Explore the results

1. Choose **All cities** and **December**. Select **Sort by change** to see the biggest movements in gross profit.
2. Expand the title comparison below the recommendations. Compare copies sold and profit per copy for *River Stories*.
3. Select another city or click a different month on the chart. January serves as the baseline for February. **Reset** restores the original view.

The browser shows the selected month. Excel keeps annual figures at the top and compares consecutive months below. In both, the recommendation follows the category with the largest profit movement in the direction of the total change. The browser also checks individual titles. These are rule-based prompts for further investigation.

<details>
<summary><strong>View the Excel dashboard</strong></summary>

![Excel dashboard showing the city and review month filters, annual totals, charts and recommendations](images/excel.png)

Choose a city in **Dashboard C5** and a review month in **F5**. The **Breakdown** sheet shows monthly and category calculations using SUMIFS and COUNTIFS. **Orders** contains the cleaned records and row-level formulas.

</details>

## Reproduce the analysis

| Step | Files | Purpose |
| --- | --- | --- |
| Inspect | [Raw orders](data/raw_orders.csv) and [clean orders](data/clean_orders.csv) | Compare the input with the expected 720 valid records. |
| Clean | [PostgreSQL setup](sql/01_setup.sql) | Remove exact duplicates, flag invalid rows and calculate net sales and gross profit. |
| Analyze | [Sales queries](sql/02_analysis.sql) and [profit comparison](sql/03_profit_change.sql) | Check totals, group orders by city and category, and compare consecutive months. |
| Explore | [Excel workbook](Bookshop.xlsx) and [browser dashboard](index.html) | Inspect formulas or download the HTML file and open it offline. |

Run the commands below from the repository root with PostgreSQL running. Use a fresh database and replace `postgres` with your own role if necessary.

```sh
createdb -h localhost -U postgres bookshop_lab
psql -h localhost -U postgres -d bookshop_lab -f sql/load.psql
psql -h localhost -U postgres -d bookshop_lab -f sql/03_profit_change.sql
```

The loader creates the schema and imports the CSV once. In pgAdmin, run the setup script instead, import the raw CSV into `shop.raw_orders` with the header enabled, then run the two analysis scripts. Use only one import method.

### Data checks

- From 728 input rows, the review view removes five additional exact copies. BS0721 has zero quantity, BS0722 lacks a city and BS0723 has an invalid discount. No conflicting order IDs remain.
- Each order contains one title, sometimes with multiple copies. Order count and copy count therefore differ. Net sales equal quantity × list price × (1 − discount percentage / 100). Gross profit subtracts quantity × unit cost and excludes operating expenses.
- Annual totals are **BDT 831,140 in net sales**, **BDT 236,230 in gross profit** and **28.42% gross margin**. The Excel and browser results matched PostgreSQL sales and profit across 55 city and month combinations.
- [The optional generator](data/generate.py) uses Python's standard library with seed 2026. It overwrites both sample CSVs. The workbook and browser dashboard contain fixed snapshots and do not refresh when the CSVs change.
