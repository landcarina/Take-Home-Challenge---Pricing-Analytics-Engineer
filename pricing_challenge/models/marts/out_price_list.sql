SELECT
    energy_type,
    product_code,
    product_name,
    postcode,
    town,
    consumption_from_kwh_per_year AS consumption_from,
    consumption_to_kwh_per_year AS consumption_to,
    ROUND(gross_unit_rate_eur_per_kwh * 100, 2) AS unit_rate_gross, -- assuming ct/kwh which is standard
    ROUND(gross_standing_charge_eur_per_month, 2) AS standing_charge_gross_eur_per_month,
    ROUND(signup_bonus_eur, 2) AS signup_bonus,
    contract_length_months AS contract_length,
    price_guarantee_months AS price_guarantee
FROM {{ ref('int_pricing_with_bonuses') }}
ORDER BY product_name, postcode, consumption_from_kwh_per_year