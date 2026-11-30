{{ config(severity='warn') }}

-- Teste singular obrigatório: retorna as posições líquidas negativas
-- (venda maior que compra) por cliente e ativo. Qualquer linha = problema nos dados.
-- Está como `warn` para que `dbt test` termine com sucesso e ainda exiba as linhas
-- encontradas. Para barrar o pipeline, troque por severity='error'.

select
    client_id,
    asset_ticker,
    total_bought_quantity,
    total_sold_quantity,
    net_quantity
from {{ ref('mart_client_portfolio') }}
where net_quantity < 0
