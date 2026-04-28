WITH base_pricing AS (
    SELECT * FROM {{ ref('int_pricing_base') }}
),
competitive_bonuses AS (
    SELECT 
        product_code,
        energy_type,
        postcode,
        consumption_from_kwh_per_year,
        consumption_to_kwh_per_year,
        contract_length_months,
        price_guarantee_months,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY implied_signup_bonus_eur) 
            AS competitive_signup_bonus_eur,
        COUNT(*) AS num_competitors
    FROM {{ ref('int_pricing_competitor_benchmarking') }}
    GROUP BY 
        product_code, 
        energy_type, 
        postcode, 
        consumption_from_kwh_per_year, 
        consumption_to_kwh_per_year,
        contract_length_months,
        price_guarantee_months
),

pricing_with_calcs AS (
    SELECT 
        b.*,
        (b.consumption_midpoint_kwh_per_year * b.gross_unit_rate_eur_per_kwh) 
            + (b.gross_standing_charge_eur_per_month * 12) 
            AS annual_price_eur_pre_bonus,
        COALESCE(cb.competitive_signup_bonus_eur, 0) AS competitive_signup_bonus_eur,
        cb.num_competitors AS num_competitors,
        b.expected_customer_life_time_years
            * (b.consumption_midpoint_kwh_per_year * {{ var("abs_margin_unit_rate_eur_per_kwh") }} + 12 * {{ var("abs_margin_standing_charge_eur_per_month") }})
            * (1 + b.vat_rate)
            AS customer_lifetime_value_pre_bonus_eur   -- gross to make it comparable to annual price and competitive signup bonus, which are gross
    FROM base_pricing b
    LEFT JOIN competitive_bonuses cb
        ON b.product_code = cb.product_code
        AND b.energy_type = cb.energy_type
        AND b.postcode = cb.postcode
        AND b.consumption_from_kwh_per_year = cb.consumption_from_kwh_per_year
        AND b.consumption_to_kwh_per_year = cb.consumption_to_kwh_per_year
        AND b.contract_length_months = cb.contract_length_months
        AND b.price_guarantee_months = cb.price_guarantee_months
),

signup_bonus_limits AS (
    SELECT 
        *,
        {{ var("signup_bonus_cap_annual_price_pct") }} * annual_price_eur_pre_bonus AS signup_bonus_cap_annual_price_eur,
        {{ var("signup_bonus_cap_clv_pct") }} * customer_lifetime_value_pre_bonus_eur AS signup_bonus_cap_clv_eur
    FROM pricing_with_calcs
),


signup_bonus_calculation AS (
    SELECT 
        *,
        LEAST(
            GREATEST(competitive_signup_bonus_eur, 0),
            signup_bonus_cap_annual_price_eur,
            signup_bonus_cap_clv_eur
        ) AS signup_bonus_eur,

        CASE
            WHEN competitive_signup_bonus_eur <= 0 THEN 'no_bonus_already_competitive'
            WHEN signup_bonus_cap_clv_eur <= LEAST(
                    competitive_signup_bonus_eur,
                    signup_bonus_cap_annual_price_eur
                ) THEN 'clv_cap'
            WHEN signup_bonus_cap_annual_price_eur <= competitive_signup_bonus_eur THEN 'annual_price_cap'
            ELSE 'competitor_pricing'
        END AS signup_bonus_source,
    FROM signup_bonus_limits
)

SELECT 
    *
FROM signup_bonus_calculation