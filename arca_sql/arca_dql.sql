-- ============================================================
--  PROJETO ARCA – DQL – Consultas / Relatório
-- ============================================================

USE arca;

-- ============================================================
-- QUERY 1 – Relação de adoções de cães e gatos por mês
-- ============================================================
-- Exibe, para cada mês, o total de adoções concluídas
-- discriminando cães e gatos, além do total geral.
-- ============================================================

SELECT
    DATE_FORMAT(a.data_adocao, '%Y-%m')          AS mes,
    DATE_FORMAT(a.data_adocao, '%m/%Y')           AS mes_formatado,
    SUM(CASE WHEN an.especie = 'Cão'  THEN 1 ELSE 0 END) AS adocoes_caes,
    SUM(CASE WHEN an.especie = 'Gato' THEN 1 ELSE 0 END) AS adocoes_gatos,
    COUNT(*)                                       AS total_adocoes
FROM   Adocao  a
JOIN   Animal  an ON an.id_animal = a.id_animal
WHERE  a.status = 'Concluído'
  AND  a.data_adocao IS NOT NULL
GROUP  BY DATE_FORMAT(a.data_adocao, '%Y-%m'),
          DATE_FORMAT(a.data_adocao, '%m/%Y')
ORDER  BY mes;

-- ============================================================
-- QUERY 2 – Demanda de castração de gatos e cães
-- ============================================================
-- Apresenta, por espécie, o total de solicitações de
-- castração e o detalhamento por status.
-- ============================================================

SELECT
    an.especie,
    COUNT(*)                                                  AS total_solicitacoes,
    SUM(CASE WHEN c.status = 'Solicitado' THEN 1 ELSE 0 END) AS pendentes,
    SUM(CASE WHEN c.status = 'Agendado'   THEN 1 ELSE 0 END) AS agendadas,
    SUM(CASE WHEN c.status = 'Concluído'  THEN 1 ELSE 0 END) AS realizadas,
    SUM(CASE WHEN c.status = 'Cancelado'  THEN 1 ELSE 0 END) AS canceladas,
    ROUND(
        SUM(CASE WHEN c.status = 'Concluído' THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2
    )                                                         AS perc_realizadas
FROM   Castracao c
JOIN   Animal    an ON an.id_animal = c.id_animal
GROUP  BY an.especie;

-- ============================================================
-- QUERY 3 – Média mensal de adoções
-- ============================================================
-- Calcula, mês a mês, o total de adoções concluídas e
-- compara com a média geral, indicando se o mês ficou
-- acima ou abaixo da média.
-- ============================================================

WITH adocoes_mensais AS (
    SELECT
        DATE_FORMAT(data_adocao, '%Y-%m') AS mes,
        DATE_FORMAT(data_adocao, '%m/%Y') AS mes_fmt,
        COUNT(*)                          AS total
    FROM  Adocao
    WHERE status = 'Concluído'
      AND data_adocao IS NOT NULL
    GROUP BY DATE_FORMAT(data_adocao, '%Y-%m'),
             DATE_FORMAT(data_adocao, '%m/%Y')
),
media_calc AS (
    SELECT ROUND(AVG(total), 2) AS media_geral
    FROM   adocoes_mensais
)
SELECT
    am.mes,
    am.mes_fmt,
    am.total                                             AS adocoes_no_mes,
    mc.media_geral                                       AS media_mensal_geral,
    ROUND(am.total - mc.media_geral, 2)                  AS diferenca_da_media,
    CASE
        WHEN am.total >= mc.media_geral THEN 'Acima da média'
        ELSE 'Abaixo da média'
    END                                                  AS classificacao
FROM   adocoes_mensais am
CROSS  JOIN media_calc mc
ORDER  BY am.mes;


