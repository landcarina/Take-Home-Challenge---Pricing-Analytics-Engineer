SELECT
    energy_type,
    postcode,
    location_name as town,
    consumption_level_kwh AS consumption_level_kwh_per_year,
    provider,
    product AS product_name,
    unit_rate_ct_per_kwh/100 AS gross_unit_rate_eur_per_kwh,
    standing_charge_eur_per_year/12 AS gross_standing_charge_eur_per_month,
    signup_bonus AS signup_bonus_eur,
    price_guarantee_months,
    CAST(regexp_extract(contract_length_months, '(\d+)', 1) AS INTEGER)
        /
        CASE
            WHEN contract_length_months LIKE '%Woche%' 
                THEN 365.25 / (12 * 7)
            WHEN contract_length_months LIKE '%Monat%' 
                THEN 1
             WHEN contract_length_months LIKE '%Jahr%' 
                THEN 1/12
            ELSE 1
        END AS contract_length_months
FROM {{ ref('comparison') }}
