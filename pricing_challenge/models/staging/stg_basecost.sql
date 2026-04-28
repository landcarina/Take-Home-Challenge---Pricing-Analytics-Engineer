SELECT 
    energy_type,
    postcode,
    town,
    min(consumption_from) AS consumption_from_kwh_per_year,
    max(consumption_to) AS consumption_to_kwh_per_year,
    basecost_net_unit_rate_eur_per_kwh,
    basecost_net_standing_charge_eur_per_year / 12 AS basecost_net_standing_charge_eur_per_month
FROM {{ ref('basecost') }}
GROUP BY 
    energy_type,
    postcode,
    town,
    basecost_net_unit_rate_eur_per_kwh,
    basecost_net_standing_charge_eur_per_year
