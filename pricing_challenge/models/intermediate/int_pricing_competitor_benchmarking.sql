WITH base_pricing AS (
    SELECT * FROM {{ ref('int_pricing_base') }}
),
competitor_comparison AS (
    SELECT 
        b.product_code,
        b.energy_type,
        b.postcode,
        b.town,
        b.consumption_from_kwh_per_year,
        b.consumption_to_kwh_per_year,
        b.consumption_midpoint_kwh_per_year,
        b.contract_length_months,
        b.price_guarantee_months,
        b.gross_unit_rate_eur_per_kwh,
        b.gross_standing_charge_eur_per_month,
        c.consumption_level_kwh_per_year,
        (1/12 * c.consumption_level_kwh_per_year * b.gross_unit_rate_eur_per_kwh) 
            + b.gross_standing_charge_eur_per_month AS monthly_price_pre_bonus_eur,
        (1/12 * c.consumption_level_kwh_per_year * c.gross_unit_rate_eur_per_kwh) 
            + c.gross_standing_charge_eur_per_month
            - c.signup_bonus_eur / b.contract_length_months 
            AS monthly_competitor_price_incl_bonus_eur,
        c.provider,
        c.product_name AS competitor_product_name,
        c.signup_bonus_eur AS competitor_signup_bonus_eur,
        c.gross_unit_rate_eur_per_kwh AS competitor_gross_unit_rate_eur_per_kwh,
        c.gross_standing_charge_eur_per_month AS competitor_gross_standing_charge_eur_per_month
    FROM base_pricing b
    JOIN {{ ref('stg_comparison') }} c
        ON b.energy_type = c.energy_type
        AND b.postcode = c.postcode
        AND b.contract_length_months = c.contract_length_months
        AND b.price_guarantee_months = c.price_guarantee_months
        AND b.consumption_from_kwh_per_year <= c.consumption_level_kwh_per_year
        AND b.consumption_to_kwh_per_year >= c.consumption_level_kwh_per_year
)

SELECT 
    *,
    (monthly_price_pre_bonus_eur - monthly_competitor_price_incl_bonus_eur) 
        * contract_length_months AS implied_signup_bonus_eur
FROM competitor_comparison