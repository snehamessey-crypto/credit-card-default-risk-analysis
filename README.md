# Credit Card Default Risk: Early-Warning Scorecard

> **Questions:** Which credit card customers are most likely to miss their next payment, and who should the collections team call first?

**Tools:** MySQL · Python(Pandas) · Power BI · Tableau
**Data:** [Default of Credit Card Clients](https://www.kaggle.com/datasets/uciml/default-of-credit-card-clients-dataset) (Kaggle): 30,000 customers, 6 months of payment history, and whether each one defaulted the next month.

## Result

![Overview dashboard](powerbi/screenshots/Page1_Credit_Overview.png)
![Why Customers default and who to call first](powerbi/screenshots/Page2_Why&Who.png)

## Tableau dashboard
A one-page Tableau view of the same results: default rate by risk band, risk score and months late.

[View on Tableau Public](https://public.tableau.com/views/CreditCardRiskAnalysis_17987288269390/CreditRiskDashboard?:language=en-US&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)

![Tableau dashboard](tableau/screenshots/tableau_dashboard.png)

I turned four warning signs into a risk score from 0 to 8 and sorted customers into High, Medium and Low risk. **The High group is 12% of customers but holds 36% of all defaulters.**

| Risk band | Customers | Default rate | Compared with average | Share of all defaulters | Suggested action |
|---|---|---|---|---|---|
| High | 3,547 | 67% | 3.0x riskier | 36% | Call early, offer a repayment plan, no limit increases |
| Medium | 5,349 | 30% | 1.4x riskier | 24% | Send a reminder, review monthly |
| Low | 21,104 | 13% | 0.6x (safer) | 40% | Routine monitoring |

*The overall default rate is 22% (6,636 of 30,000 customers).*

## What I found
1. **Late payment is the biggest warning sign.** Customers two months late defaulted **69%** of the time, against **13%** for customers paying the minimum on time.
2. **More late months means more risk.** The default rate rises from **12%** (never late) to **70%** (late in all six months).
3. **Using most of the credit limit and paying very little of the bill both raise risk,** but less than late payment does.
4. **Lower credit limits are riskier.** The default rate falls from **36%** (limit under 50K) to **12%** (limit 400K+).
5. **Age matters little.** Default rates only range from 20% to 27%.

## Recommendations
For the collections team:

1. **Call High-risk customers first.** The 3,547 customers in the High band (12% of all customers) default 67% of the time and hold 36% of all defaulters. They owe about NT$236 million in latest bills. Offer a repayment plan and do not raise their credit limits.
2. **Watch customers who slip after paying on time.** 3,925 customers were on time in months 4 to 6 but late in the latest month. They defaulted 40% of the time, against 22% overall. A reminder at the first late payment may stop them reaching two months late, where the default rate is 69%.
3. **Send reminders to Medium-risk customers.** The 5,349 customers in this band default 30% of the time. An SMS or email and a monthly review cost little.
4. **Don't rely on the score alone.** 40% of defaulters are in the Low band, so keep monitoring everyone and review the missed defaulters to find warning signs the score doesn't catch.
5. **Test before using it for real.** The scorecard should be checked on a later month of data first, because I built and tested it on the same customers.

## How the risk score works
Each warning sign earns points. More points means higher risk.

| Warning sign | Points |
|---|---|
| Latest payment 2+ months late | 3 |
| Latest payment 1 month late | 1 |
| Late in 3 or more of the last 6 months | 3 |
| Late in 1 or 2 of the last 6 months | 2 |
| Using 50% or more of the credit limit | 1 |
| Paying under 10% of the bill | 1 |

**Low = 0-2 points, Medium = 3-5, High = 6-8.** I chose a points scorecard instead of machine learning because a collections team needs to see *why* a customer is flagged, and the points show that.

## What I did
1. **Python:** explored the data, cleaned it and saved a clean file.
2. **MySQL:** answered 6 business questions (including a CTE and a window function) and built the scorecard.
3. **Python:** built the warning-sign columns, the scorecard and the risk bands, and checked them against what really happened.
4. **Power BI:** built a 2-page dashboard. Page 1 is the overview. Page 2 shows why customers default and lists High-risk accounts to call first.

## Checking my work
I built the scorecard in both SQL and Python and compared them. They now match for all 30,000 customers.

| Check | Python | SQL |
|---|---|---|
| Customers: Low / Medium / High | 21,104 / 5,349 / 3,547 | 21,104 / 5,349 / 3,547 |
| Defaulters: Low / Medium / High | 2,644 / 1,612 / 2,380 | 2,644 / 1,612 / 2,380 |
| Average months late | 0.8342 | 0.8342 |

The comparison found four mistakes, which I fixed:
- **Wrong education group.** 51 customers were put in "High School" instead of "Others". SQL's counts were off by exactly 51.
- **Typo in a column name.** I found it by printing the column list.
- **Wrong columns in MySQL.** The import fills columns by position, so values landed in the wrong ones. I reloaded with the columns listed in order.
- **Typos in my Python column lists.** One column was repeated and another was missing. SQL and Python disagreed for 1,835 customers. I now build the lists with code and check them.

**Lesson:** doing the same calculation in two tools catches mistakes that look fine in one.

## Data cleaning
- `EDUCATION` codes 0, 5 and 6 and `MARRIAGE` code 0 are not explained in the dataset. I grouped them as "Others" instead of deleting customers.
- I renamed `PAY_0` to `PAY_1`, so months run 1 to 6.
- There were no missing values and no duplicate customers.

## Limitations
- The data is from Taiwan in 2005, so results may differ for today's customers.
- I designed the scorecard using the same data I tested it on, so the results look better than they would on new customers.
- The scorecard misses some defaulters: 40% of them are in the Low band.
- It shows patterns, not causes. I haven't used statistical tests.

## Files
```
README.md
notebooks/   Credit_default_analysis
sql/         MySQL queries
powerbi/     dashboard and screenshots
tableau/     screenshot
outputs/     Customers_scored
```

