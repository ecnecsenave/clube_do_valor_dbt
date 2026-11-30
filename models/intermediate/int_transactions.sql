-- Regras de negócio: enriquece a transação com dados do cliente, calcula o valor
-- financeiro e os valores "assinados" (BUY positivo, SELL negativo).

with transactions as (

    select * from {{ ref('stg_transactions') }}

),

clients as (

    select * from {{ ref('stg_clients') }}

)

select
    t.transaction_id,
    t.client_id,
    c.client_name,
    c.state                                                         as client_state,
    t.asset_ticker,
    t.operation,
    t.quantity,
    t.unit_price,
    t.quantity * t.unit_price                                       as total_amount,
    t.quantity * {{ operation_sign('t.operation') }}                as signed_quantity,
    t.quantity * t.unit_price * {{ operation_sign('t.operation') }} as signed_amount,
    t.transaction_date
from transactions as t
left join clients as c
    on t.client_id = c.client_id
