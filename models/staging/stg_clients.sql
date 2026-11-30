-- Limpeza e tipagem do cadastro de clientes.
-- O seed contém client_id duplicado (C1 e C6). Mantemos um registro por cliente,
-- preferindo o mais completo (com cidade preenchida). A duplicidade original
-- continua sinalizada pelo teste `unique` no seed `clients` (ver seeds/schema.yml).

with source as (

    select * from {{ ref('clients') }}

),

renamed as (

    select
        {{ clean_text('client_id') }}          as client_id,
        {{ clean_text('name') }}               as client_name,
        {{ clean_text('city') }}               as city,
        upper({{ clean_text('state') }})       as state,
        cast(created_at as date)               as created_at
    from source

),

deduplicated as (

    select
        *,
        row_number() over (
            partition by client_id
            order by case when city is null then 1 else 0 end, created_at
        ) as row_num
    from renamed
    where client_id is not null

)

select
    client_id,
    client_name,
    city,
    state,
    created_at
from deduplicated
where row_num = 1
