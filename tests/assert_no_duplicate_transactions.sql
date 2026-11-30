{{ config(severity='warn') }}

-- Sinaliza transações com IDs diferentes mas mesmo cliente, ativo, operação,
-- quantidade, preço e data: possíveis lançamentos duplicados na origem.

select
    client_id,
    asset_ticker,
    operation,
    quantity,
    unit_price,
    transaction_date,
    count(*)                    as occurrences,
    min(transaction_id)         as first_transaction_id
from {{ ref('transactions') }}
group by client_id, asset_ticker, operation, quantity, unit_price, transaction_date
having count(*) > 1
