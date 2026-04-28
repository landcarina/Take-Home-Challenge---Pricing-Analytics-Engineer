# Pricing Strategy & Market Analysis Write-Up

## Executive Summary

The pricing strategy combines **cost-plus methodology** with **competitive market positioning**. Margins are set at fixed €/month and ct/kWh levels (not percentages) to maintain stability through cost fluctuations. Signup bonuses are used as a lever for better market positioning (target: 75th percentile of copetitor prices) while being capped at 15% of annual price as well as 50% of customer lifetime value.

**Result**: Electricity pricing is highly competitive, but Gas pricing is underperforming due to higher unit rate premiums which could not be recovered by signup bonus only. Gas and electricity use identical margin parameters, yet electricity dominates while gas fails. This suggests gas procurement costs or base regulatory fees are structurally less competitive and it is not a pure margin/bonus problem. It can however be solved by energy type specific margins, margin rebalancing and/or a more consumption aware pricing strategy.

---

## Pricing Strategy

### Core Formula

$$\text{Final Price} = \text{Procurement Costs} + \text{Base Costs} + \text{Lead Cost (amortized)} + \text{Margins} + \text{19\% VAT}$$

### Key Parameters
- **Unit Rate Margin**: 1.0 ct/kWh (revenue per unit consumed)
- **Standing Charge Margin**: 2.0 €/month (fixed monthly profit)
- **Signup Bonus Caps**: 
  - Max 15% of annual price (challenge requirement)
  - Max 50% of customer lifetime value
  - Adjusted to match 75th percentile of competitor pricing per postcode within each consumption band

### Design Decisions:
- Absolute margins: Percentage margins inflate prices during high-cost periods when customers are most price-sensitive. Fixed €/kWh margins keep prices stable and market-aligned while maintaining predictable profitability.
- Bake lead cost into standing charge: lead cost is consumption-independent, making it structurally identical to a standing charge; amortising it there means it is recovered gradually over the customer lifetime. Caveat: if a customer churns early, the unrecovered portion is a loss.
- Take procuement costs as fixed input, assuming they are pre-modelled to account for high volatility and pricing risk (guaranteeing a price for a specified period)


### Implementation
1. **Data**: cleaned data, merged procurement and base costs by energy type, postcode & consumption band
2. **Cost-Plus Pricing**: Added unit rate margin (1 ct/kWh) and standing margin (2 €/month) to baseline costs
3. **Competitive Validation**: Benchmarked against competitors using 75th percentile of their pricing to set signup bonuses
4. **CLV Protection**: Ensured signup bonuses never exceed 50% of customer lifetime value to maintain sustainable economics. (alternatively define minimum payback period i.e. at which time a customer should be profitable)

### Improvements:
- margins were set rather arbitrarily. I assumed that floor values or ranges would given by business s.t. the company stays profitable. 
- the data does not give insights on the consumption distribution, assumed uniform distribution for defining the annual price cap for the signup bonus. Using a weighted average based on actual consumption distribution or similar would yield to more accurate results. For deriving the competitive signup-bonus for each consumption band the consumption levels on price comparison websites were used with equal weighting. 
- can make pricing strategy more granular to be competitive in more areas (e.g. by energy type specific margins, margin rebalancing (use higher standing charge to offer lower unit rates or the other way around) and/or consumption aware pricing strategy)
---

## Tools & Implementation

**Tech Stack**: dbt (SQL transformations), Python (prototyping & analysis), DuckDB (database), Plotly (visualization)

**Process**:
1. EDA and Prototyping of pricing logic in Python Jupyter notebooks (`analyses/eda.ipynb`)
2. Scaled using dbt models (folder `pricing_challenge`, staging → intermediate → mart layer): making it more modular. slight overkill for this purpose. could have used more of dbts functionality like automated tests.
3. Exported final price lists to CSV via `price_list_export.py` script for PCW submission, see folder `data/output`
4. Market Analysis Notebook (`analyses/market_analyses.ipynb`)

---

## Market Analysis & Findings
only compare to tariffs with same contract length and price guarantee for simplicity 

### Market Overview
- **Competitors**: ~90 active providers
- **Geographic coverage**: 10 German towns, 160 gas slots (10 towns × 16 consumption levels), 100 electricity slots (10 towns × 10 levels)
- **Ranking metric**: Within each postcode × consumption level, we rank our price against all competitor prices (lower rank = cheaper)

| energy_type | slots | avg_n_competitors | median_rank | median_percentile | pct_top_quartile | pct_bottom_quartile |
|-------------|-------|-------------------|-------------|-------------------|------------------|----------------------|
| ELECTRICITY | 100   | 32.6              | 7.5         | 80.3              | 58.0             | 0.0                  |
| GAS         | 160   | 29.6              | 21.0        | 34.4              | 27.5             | 45.6                 |

- **Slots** = number of market slots (postcode × consumption level combinations)
- **Median Rank** = middle rank position across all slots (lower = better)
- **Median Percentile** = what fraction of competitors we're cheaper than (higher = better)
- **% Top Quartile** = fraction of slots where we're in top 25% (higher = better)
- **% Bottom Quartile** = fraction of slots where we're in bottom 25% (lower = better)

#### Gas
Octopus Energy has multiple consumption bands per post code which also vary by post code

![Overall Monthly Cost Distribution](analyses/plots/g_boxplot_price.png)
*Shows the spread of market vs. our pricing across all consumption levels and postcodes. Total monthly prices track market closely due to high signup bonuses compensating for unit rate premium.*

![Price Component Breakdown](analyses/plots/g_boxplot_price_components.png)
*Our unit rates are above market median, offset by higher signup bonuses and competitive standing charges. Reveals the trade-off strategy masking uncompetitive procurement costs.*

![Rank Distribution Histogram](analyses/plots/g_histogram_rank_dist.png)
*We rank 22nd out of ~30 competitors on average. Distribution shows many slots in bottom quartile (45.6%), indicating weak market positioning despite bonus strategy.*

![Percentile Heatmap - Town x Consumption Level](analyses/plots/g_heatmap_consumption_by_town.png)
*Green = competitive, red = expensive. High consumption levels are particularly weak across all towns, suggesting structural cost disadvantage in this segment.*

![Top Competitor Comparison](analyses/plots/g_top_competitors.png)
*Vattenfall Sales beats us in 300+ market slots, dominating the gas market. Suggests they have significantly better procurement costs or cost structure.*

#### Electricity
Octopus Energy only offers a single consumption band, thus unit rate, standing charge and signup bonus are independent of consumption and only vary by postcode.

![Overall Monthly Cost Distribution](analyses/plots/e_boxplot_price.png)
*Market and our pricing distributions are nearly identical, indicating our pricing is well-aligned with market without requiring excessive bonuses.*

![Price Component Breakdown](analyses/plots/e_boxplot_price_components.png)
*Our unit rates and standing charges are competitive. This allows modest signup bonuses while maintaining strong market positioning.*

![Rank Distribution Histogram](analyses/plots/e_histogram_rank_dist.png)
*We rank 7th out of ~33 competitors on average. Left-skewed distribution shows most slots in top half of market, with 58% of slots in top quartile.*

![Percentile Heatmap - Town x Consumption Level](analyses/plots/e_heatmap_consumption_by_town.png)
*Strong green positioning across most town-consumption combinations (80.3% median percentile). Single-tier pricing strategy aligns well with market average customer profile.*

![Top Competitor Comparison](analyses/plots/e_top_competitors.png)
*More fragmented competition compared to gas—no single dominant competitor. Reflects balanced market structure with multiple viable players offering similar pricing.*


## Potential Next Steps

1. **Gas: Rebalance Margins** 
   - Reduce unit rate margin from 1.0 to 0.5 ct/kWh
   - Increase standing charge margin to recover same total profit
   - Benefit: Lower headline unit rates (primary PCW metric)

2. **Gas: Segment Signup Bonuses by Consumption Level**
   - Higher bonuses for high-consumption (currently worst performers)
   - Lower bonuses for low-consumption (already competitive)
   - Benefit: Improve positioning for bad performing consumption bands

### Future Improvements
- **Procurement Analysis**: Investigate why gas procurement is less competitive than electricity
- **Consumption Band Optimization**: More granular pricing bands per postcode × energy type

