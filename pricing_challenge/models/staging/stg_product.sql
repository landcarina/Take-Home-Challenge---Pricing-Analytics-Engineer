SELECT 
    product_code,
    product_name,
    energy_type,
    expected_customer_life_time AS expected_customer_life_time_years,
    lead_cost AS lead_cost_eur,
    vat AS vat_rate,
    net_procurement_cost_ct_per_kwh/100 AS net_procurement_cost_eur_per_kwh,
    price_guarantee_months,
    contract_length_months
FROM {{ ref('product') }}
