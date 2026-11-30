-- Posição líquida atual por cliente e ativo (BUY - SELL).
-- Posições negativas NÃO são filtradas aqui de propósito: elas indicam venda
-- maior que a compra e são sinalizadas por tests/assert_no_negative_position.sql.

select
    client_id || '-' || asset_ticker                                  as position_id,
    client_id,
    asset_ticker,
    sum(case when operation = 'BUY'  then quantity else 0 end)        as total_bought_quantity,
    sum(case when operation = 'SELL' then quantity else 0 end)        as total_sold_quantity,
    sum(signed_quantity)                                              as net_quantity,
    sum(signed_amount)                                                as net_amount,
    count(*)                                                          as transaction_count,
    max(transaction_date)                                             as last_transaction_date
from {{ ref('fact_transactions') }}
group by client_id, asset_ticker
