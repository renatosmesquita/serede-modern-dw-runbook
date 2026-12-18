# Runbook operacional

## Carga inicial
1. Executar `snowflake/01_bootstrap.sql` com role autorizada.
2. Configurar variáveis Snowflake e perfil dbt.
3. Executar `python etl/load_to_snowflake.py --input-dir data/raw`.
4. Conferir `RAW.ETL_BATCH_AUDIT`.
5. Em `dbt/`: `dbt debug`, `dbt seed`, `dbt run`, `dbt test`.
6. Validar `ANALYTICS.VW_SERVICE_ORDER_ANALYTICS`.

## Carga recorrente
- Confirmar disponibilidade e contrato dos arquivos.
- Ingerir lote e verificar contagens/status.
- Executar `dbt source freshness` e `dbt build`.
- Reconciliar contagem e valores RAW x MART.
- Monitorar falhas, duração e créditos do warehouse.

## Rollback
Identificar `BATCH_ID`, preservar auditoria, avaliar impacto e obter aprovação antes de corrigir/remover dados. Reverter código/modelos via Git e reimplantar versão validada. Avaliar Time Travel/clone conforme retenção contratada.

## Aceite
`dbt debug`, seeds, modelos e testes concluídos; chaves válidas; reconciliação aprovada; view semântica acessível somente por role de leitura.
