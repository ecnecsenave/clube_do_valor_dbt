-- Limpeza e tipagem das transações.
-- Registros inválidos descartados aqui: sem client_id, quantidade <= 0,
-- preço <= 0 ou operação diferente de BUY/SELL. Eles continuam sinalizados
-- pelos testes no seed `transactions` (ver seeds/schema.yml e tests/).

with source as (

    select * from {{ ref('transactions') }}

),

renamed as (

    select
        {{ clean_text('transaction_id') }}              as transaction_id,
        {{ clean_text('client_id') }}                   as client_id,
        upper({{ clean_text('asset_ticker') }})         as asset_ticker,
        upper({{ clean_text('operation') }})            as operation,
        cast(quantity as bigint)                        as quantity,
        cast(unit_price as decimal(18, 4))              as unit_price,
        cast(transaction_date as date)                  as transaction_date
    from source

)

select *
from renamed
where transaction_id is not null
  and client_id is not null
  and operation in ('BUY', 'SELL')
  and quantity > 0
  and unit_price > 0
