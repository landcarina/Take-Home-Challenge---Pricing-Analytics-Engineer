WITH basecosts AS (
    SELECT 
        *,
        ((consumption_from_kwh_per_year + consumption_to_kwh_per_year) / 2) 
            AS consumption_midpoint_kwh_per_year
    FROM {{ ref('stg_basecost') }}
),
products AS (
    SELECT 
        *
    FROM {{ ref('stg_product') }}
)

SELECT
    p.product_code,
    p.product_name,
    p.energy_type,
    p.expected_customer_life_time_years,
    p.lead_cost_eur,
    p.vat_rate,
    p.contract_length_months,
    p.price_guarantee_months,
    b.postcode,
    b.town,
    b.consumption_from_kwh_per_year,
    b.consumption_to_kwh_per_year,
    b.consumption_midpoint_kwh_per_year,
    b.basecost_net_unit_rate_eur_per_kwh,
    b.basecost_net_standing_charge_eur_per_month,
    {{ var("abs_margin_unit_rate_eur_per_kwh") }} as abs_margin_unit_rate_eur_per_kwh,
    {{ var("abs_margin_standing_charge_eur_per_month") }} as abs_margin_standing_charge_eur_per_month,  
    (1 + p.vat_rate) * (b.basecost_net_unit_rate_eur_per_kwh 
        + p.net_procurement_cost_eur_per_kwh
        + {{ var("abs_margin_unit_rate_eur_per_kwh") }}) 
        AS gross_unit_rate_eur_per_kwh,
    (1 + p.vat_rate) * (b.basecost_net_standing_charge_eur_per_month 
        + p.lead_cost_eur / (p.expected_customer_life_time_years * 12)
        + {{ var("abs_margin_standing_charge_eur_per_month") }})
        AS gross_standing_charge_eur_per_month
FROM products p
JOIN basecosts b ON p.energy_type = b.energy_type