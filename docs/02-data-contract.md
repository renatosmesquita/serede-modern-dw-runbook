# Contrato de dados

`service_orders.csv`: `order_id` (chave única), `technician_id`, `cost_center_id`, `product_code`, `order_date`, `status`, `duration_minutes` (não negativo), `order_value` (decimal não negativo).

`technicians.csv`: `technician_id` (chave), `technician_name`, `region`, `employment_status`.

`cost_centers.csv`: `cost_center_id` (chave), `cost_center_name`, `region`.

Arquivos sintéticos. Em produção, definir origem, frequência, timezone, late-arriving data, chave natural, política de exclusão, CDC/extração incremental, domínio e owner.
