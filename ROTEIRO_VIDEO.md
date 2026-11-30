# Roteiro do vídeo (máx. 5 min)

1. **(0:00–0:30) Objetivo.** Projeto dbt que transforma `transactions` e `clients` em modelos confiáveis. Banco: DuckDB.
2. **(0:30–1:30) Estrutura.** Mostre as pastas: seeds, staging, intermediate, marts, macros, tests. Uma frase por camada.
3. **(1:30–2:30) Dados e decisões.** Cite os 5 problemas da tabela do README. Explique "staging filtra, seeds sinalizam" e o uso de `severity: warn`.
4. **(2:30–3:30) Modelos-chave.** `mart_client_portfolio` (BUY − SELL, net_amount), `fact_transactions` incremental (`>=` + `unique_key`) e as duas macros.
5. **(3:30–4:30) Demonstração.** Rode `dbt seed`, `dbt run`, `dbt test`. Aponte os 5 warnings, principalmente as 6 posições negativas.
6. **(4:30–5:00) Como rodar e fechamento.** Venv, `pip install -r requirements.txt`, os 3 comandos. Cite o que melhoraria (ex.: tratar duplicatas na origem, mais testes de volume).
