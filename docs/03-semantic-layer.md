# Camada semântica e consumo

A view `ANALYTICS.VW_SERVICE_ORDER_ANALYTICS` é a interface estável de consumo.

Métricas sugeridas:
- Ordens: `SUM(ORDER_COUNT)`.
- Valor: `SUM(ORDER_VALUE)`.
- Duração total: `SUM(DURATION_MINUTES)`.
- Duração média: `SUM(DURATION_MINUTES) / NULLIF(SUM(ORDER_COUNT),0)`.

O significado de status e de “ordem concluída” deve ser homologado pelo negócio; não presumir códigos oficiais.

**Excel:** Dados → Obter Dados → Do Snowflake (ou ODBC), selecionar a view e criar Tabela/Gráfico Dinâmico.

**Power BI:** Obter Dados → Snowflake, selecionar warehouse e view. Usar Import se atualização agendada atende ao SLA; avaliar DirectQuery se baixa latência for requisito real.

Para KPIs certificados, medidas compartilhadas, hierarquias e RLS centralizado, publicar também um modelo semântico corporativo no Power BI/Fabric. A view Snowflake não é automaticamente um cubo OLAP.
