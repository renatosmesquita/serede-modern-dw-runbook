# Troubleshooting

| Sintoma | Verificação |
|---|---|
| `dbt debug` falha | account, user, role, warehouse, database, schema e variáveis |
| tabela RAW ausente | execução ETL e schema configurado |
| freshness falha | `_INGESTED_AT` e configuração de source |
| teste unique falha | duplicidade da chave de negócio / reprocessamento |
| fato sem dimensão | cadastro Master Data ou chave sem correspondência |
| Excel/Power BI sem acesso | driver, role, grants e conectividade |
| custo alto | tamanho do warehouse, concorrência e auto-suspend |

Não apagar dados para “resolver” falhas sem análise de lote e aprovação.
