-- Dimensão de clientes, com um resumo da atividade de negociação.

with clients as (

    select * from {{ ref('stg_clients') }}

),

activity as (

    select
        client_id,
        count(*)                as transaction_count,
        min(transaction_date)   as first_transaction_date,
        max(transaction_date)   as last_transaction_date
    from {{ ref('fact_transactions') }}
    group by client_id

)

select
    c.client_id,
    c.client_name,
    c.city,
    c.state,
    c.created_at,
    coalesce(a.transaction_count, 0)    as transaction_count,
    a.first_transaction_date,
    a.last_transaction_date
from clients as c
left join activity as a
    on c.client_id = a.client_id
