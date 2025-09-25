USE varejo_omnicanal_db;

SELECT
  p.id_pedido,
  p.data_hora,
  c.nome AS cliente,
  l.nome AS loja,
  cv.nome AS canal,
  p.valor_bruto,
  COALESCE(p.valor_desconto,0) + COALESCE(SUM(pc.valor_aplicado),0) AS descontos_total,
  p.valor_liquido,
  sp.nome AS status_pedido
FROM pedido p
JOIN cliente c ON c.id_cliente = p.id_cliente
JOIN loja l ON l.id_loja = p.id_loja
JOIN canal_venda cv ON cv.id_canal = p.id_canal
JOIN status_pedido sp ON sp.id_status = p.id_status
LEFT JOIN pedido_cupom pc ON pc.id_pedido = p.id_pedido
WHERE p.id_pedido = 1
GROUP BY p.id_pedido, p.data_hora, c.nome, l.nome, cv.nome, p.valor_bruto, p.valor_desconto, p.valor_liquido, sp.nome;

SELECT
  cp.id_cliente,
  c.nome,
  cp.pontos_saldo,
  SUM(CASE WHEN mp.tipo='ACUMULO' THEN mp.pontos ELSE -mp.pontos END) AS movimento_total
FROM cliente_programa cp
JOIN cliente c ON c.id_cliente = cp.id_cliente
LEFT JOIN movimento_pontos mp
  ON mp.id_cliente = cp.id_cliente AND mp.id_programa = cp.id_programa
WHERE cp.id_cliente = 1 AND cp.id_programa = 1
GROUP BY cp.id_cliente, c.nome, cp.pontos_saldo;

SELECT
  e.id_loja,
  l.nome AS loja,
  e.id_produto,
  pr.sku,
  pr.nome AS produto,
  e.quantidade
FROM estoque_diario e
JOIN (
  SELECT id_loja, id_produto, MAX(data_saldo) AS data_max
  FROM estoque_diario
  GROUP BY id_loja, id_produto
) ult
  ON ult.id_loja = e.id_loja
 AND ult.id_produto = e.id_produto
 AND ult.data_max = e.data_saldo
JOIN loja l ON l.id_loja = e.id_loja
JOIN produto pr ON pr.id_produto = e.id_produto;

SELECT
  DATE_FORMAT(p.data_hora, '%Y-%m') AS mes,
  cv.nome AS canal,
  SUM(p.valor_liquido) AS total
FROM pedido p
JOIN canal_venda cv ON cv.id_canal = p.id_canal
GROUP BY mes, canal
ORDER BY mes, canal;

UPDATE pagamento
SET id_status_pagamento = (SELECT id_status_pagamento FROM status_pagamento WHERE nome='PAGO'),
    data_pagamento = NOW()
WHERE id_pedido = 1;

UPDATE pedido
SET id_status = (SELECT id_status FROM status_pedido WHERE nome='PAGO')
WHERE id_pedido = 1;

INSERT INTO movimento_pontos (id_programa, id_cliente, tipo, pontos, descricao)
VALUES (1,1,'RESGATE', 200, 'Uso de pontos em compra');

UPDATE cliente_programa
SET pontos_saldo = pontos_saldo - 200
WHERE id_programa = 1 AND id_cliente = 1;


