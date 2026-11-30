# Teste Técnico — Engenheiro de Dados (Clube do Valor)

Projeto dbt que transforma dados brutos de uma corretora fictícia (`transactions.csv` e `clients.csv`)
em modelos analíticos, com camadas, testes e documentação. Usa **DuckDB**: nenhum servidor ou credencial.

## Como rodar

Requisitos: Python 3.9+.

```bash
python3 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt

dbt seed     # carrega os CSVs
dbt run      # builda todos os modelos
dbt test     # roda todos os testes
```

Rode os comandos na raiz do projeto (o `profiles.yml` já está aqui). O banco é criado em `clube_do_valor.duckdb`.

Resultado esperado de `dbt test`: **termina com sucesso (exit 0), com 5 warnings**. Os warnings são os
problemas de qualidade dos dados sendo sinalizados (ver abaixo).

Documentação navegável: `dbt docs generate && dbt docs serve`.

## Estrutura

```
seeds/            clients.csv, transactions.csv + schema.yml (testes nos dados brutos)
models/
  staging/        stg_clients, stg_transactions   (view)
  intermediate/   int_transactions                (view)
  marts/          fact_transactions (incremental), dim_clients, mart_client_portfolio (tabelas)
macros/           clean_text, operation_sign
tests/            assert_no_negative_position (obrigatório) + 2 testes singulares extras
```

## Problemas de qualidade encontrados nos dados

| Problema | Onde | Como é sinalizado |
|---|---|---|
| `client_id` duplicado (C1 e C6; o C6 repetido sem cidade) | `clients.csv` | teste `unique` no seed (warn) |
| Transação sem `client_id` (T021) | `transactions.csv` | teste `not_null` no seed (warn) |
| Quantidade negativa (T037, -50) | `transactions.csv` | `assert_positive_quantity_and_price_in_source` (warn) |
| Possível lançamento duplicado (T035 e T036, mesmos dados) | `transactions.csv` | `assert_no_duplicate_transactions` (warn) |
| 6 posições líquidas negativas (venda maior que compra) | `mart_client_portfolio` | `assert_no_negative_position` (warn) |

## Decisões

- **Staging filtra, seeds sinalizam.** O enunciado pede filtro de registros inválidos no staging e também que os
  testes sinalizem os problemas. Por isso o staging descarta sem `client_id`, quantidade/preço <= 0 e operação
  fora de BUY/SELL, e os mesmos problemas são testados no dado bruto (seeds), onde ainda existem.
- **Clientes duplicados:** mantém-se um registro por `client_id`, preferindo o mais completo (com cidade).
- **Testes de qualidade com `severity: warn`.** Assim `dbt test` passa por completo e os problemas continuam
  visíveis, com a contagem de linhas. Para barrar o pipeline, troque por `severity: error`
  (no `assert_no_negative_position.sql`, por exemplo).
- **Posições negativas não são filtradas** no mart: elas são o que o teste singular precisa detectar.
- **`net_amount` = valor das compras − valor das vendas** (fluxo de caixa líquido). Não é custo médio nem valor de mercado.
- **`fact_transactions` incremental:** `transaction_date` como chave de controle, com `>=` e `unique_key = transaction_id`
  (estratégia `delete+insert`). Reprocessa a última data já carregada, então transações atrasadas do mesmo dia
  entram sem duplicar. Rodar `dbt run` várias vezes é idempotente.
- **Macros:** `clean_text` (trim + vazio vira NULL, usada nos dois staging) e `operation_sign` (BUY = +1, SELL = -1,
  usada para quantidade e valor assinados).
