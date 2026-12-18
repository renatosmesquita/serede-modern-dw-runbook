# SEREDE Modern Data Warehouse — Runbook

Projeto demonstrativo de modernização conceitual da arquitetura de BI/DW da apresentação de referência: fontes e Master Data, higienização, DW dimensional, fatos/dimensões, cubo e self-service BI.

> Repositório de portfólio independente, com dados sintéticos. Não representa implementação real nem contém dados, credenciais ou regras proprietárias da SEREDE.

## Arquitetura

```mermaid
flowchart TD
 A[ERP / APIs / CSV / Master Data] --> B[ETL Python: extração, validação e ingestão]
 B --> C[Snowflake RAW]
 C --> D[dbt Staging]
 D --> E[dbt Intermediate]
 E --> F[dbt Marts: fatos e dimensões]
 F --> G[Semantic Views / métricas governadas]
 G --> H[Excel: ODBC / Power Query / Pivot]
 G --> I[Power BI: Import / DirectQuery]
 J[GitHub Actions CI/CD] --> D
```

**Responsabilidades:** Python realiza ingestão e auditoria de lotes; Snowflake persiste os dados; dbt executa o ELT e os testes; views semânticas publicam os dados governados para Excel e Power BI. Regras analíticas ficam no dbt, não duplicadas no ETL.

## Modelo dimensional

Granularidade da fato: uma linha por ordem de serviço (exemplo sintético).

- `DIM_DATE`: calendário.
- `DIM_TECHNICIAN`: técnico e atributos organizacionais.
- `DIM_COST_CENTER`: centro de custo.
- `DIM_PRODUCT`: domínio de produto/serviço.
- `FACT_SERVICE_ORDER`: quantidade, duração e valor por ordem.

A apresentação de referência cita fatos operacionais como OSs, atividades e ocorrências, e dimensões como técnicos, centro de custo, produto e tempo. A granularidade e as regras reais devem ser confirmadas com os responsáveis de negócio.

## Estrutura

```text
data/raw/                   CSVs sintéticos
etl/load_to_snowflake.py    ingestão Python para RAW
snowflake/01_bootstrap.sql  DDL inicial
dbt/models/staging/         padronização
dbt/models/intermediate/    integração
dbt/models/marts/core/      fatos e dimensões
dbt/models/semantic/        views de consumo
dbt/seeds/                 mapas de domínio
dbt/tests/                  testes singulares
docs/                       runbooks e contratos
.github/workflows/          CI/CD
```

## Pré-requisitos

Python 3.11+, conta Snowflake, warehouse/database/schema, Git e dbt Core com `dbt-snowflake`. Para consumo, Snowflake ODBC Driver e Excel/Power BI.

## Instalação

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate
# Linux/macOS: source .venv/bin/activate
pip install -r requirements.txt
```

Configure as variáveis de `.env.example` no ambiente. Não versione senhas nem `profiles.yml`.

Execute `snowflake/01_bootstrap.sql` com uma role autorizada. Copie `dbt/profiles.yml.example` para `~/.dbt/profiles.yml` e configure as variáveis de ambiente.

## Execução

A primeira carga segue esta ordem:

```bash
python etl/load_to_snowflake.py --input-dir data/raw
cd dbt
dbt debug
dbt seed
dbt run
dbt test
dbt docs generate
```

Em execução recorrente, use `dbt source freshness` quando a origem e o campo de ingestão estiverem corretamente configurados. `dbt build` é uma alternativa para executar seeds, modelos e testes na ordem de dependência.

### Comandos dbt

| Comando | Objetivo |
|---|---|
| `dbt debug` | Verificar perfil e conexão |
| `dbt seed` | Carregar CSVs de referência |
| `dbt run` | Executar modelos SQL |
| `dbt test` | Executar testes genéricos e singulares |
| `dbt build` | Executar seeds, modelos e testes |
| `dbt docs generate` | Gerar documentação e catálogo |
| `dbt source freshness` | Verificar atualização das fontes |

## CI/CD

O workflow em `.github/workflows/dbt-ci-cd.yml` valida conexão, seeds, modelos e testes. Cadastre os secrets Snowflake no GitHub. O exemplo usa senha por simplicidade; em produção, prefira key-pair/OAuth, service users e segregação DEV/QA/PROD.

## Consumo semântico

A view `ANALYTICS.VW_SERVICE_ORDER_ANALYTICS` é a interface de consumo.

- **Excel:** Dados → Obter Dados → Do Snowflake (ou ODBC), selecionar a view e criar Tabela/Gráfico Dinâmico.
- **Power BI:** Obter Dados → Snowflake, selecionar warehouse e view. Import atende cenários com atualização agendada; DirectQuery deve ser avaliado quando houver requisito de baixa latência.
- **Governança:** centralizar definições, granularidade, métricas, owner, SLA, atualização e segurança. Para medidas compartilhadas, KPIs certificados e hierarquias, publicar também um modelo semântico corporativo no Power BI/Fabric.

A view SQL não é, por si só, um cubo OLAP nem substitui um modelo tabular compartilhado. Ela fornece uma interface governada sobre o mart.

## Segurança e custos

Nunca versionar segredos ou dados reais. Restringir consumidores ao schema de analytics; não conceder acesso RAW a usuários de negócio. Aplicar masking/RLS conforme requisitos. Configurar auto-suspend, auto-resume e dimensionamento do warehouse.

**Autor:** **Renato da Silva Mesquita** — Especialista em BI | Engenheiro de Dados | Arquiteto de Dados
