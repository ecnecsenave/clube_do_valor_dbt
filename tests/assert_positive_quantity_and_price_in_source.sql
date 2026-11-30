{{ config(severity='warn') }}

-- Sinaliza no seed bruto transações com quantidade ou preço não positivos
-- (descartadas em stg_transactions).

select
    transaction_id,
    client_id,
    quantity,
    unit_price
from {{ ref('transactions') }}
where quantity <= 0
   or unit_price <= 0
