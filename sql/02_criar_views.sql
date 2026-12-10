USE Indicadores;
GO

-- 1. Uma linha por mês, com os três indicadores lado a lado
CREATE OR ALTER VIEW dbo.vw_indicadores_mensais AS
SELECT
    data AS mes,
    MAX(CASE WHEN indicador = 'ipca_mensal'  THEN valor END) AS ipca_mes,
    MAX(CASE WHEN indicador = 'selic_mensal' THEN valor END) AS selic_mes,
    MAX(CASE WHEN indicador = 'dolar_venda'  THEN valor END) AS dolar
FROM dbo.indicadores
WHERE data < DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)  -- descarta o mês em andamento
GROUP BY data;
GO

-- 2. Acumulados de 12 meses e juro real
CREATE OR ALTER VIEW dbo.vw_indicadores_12m AS
WITH acum AS (
    SELECT
        mes, ipca_mes, selic_mes, dolar,
        EXP(SUM(LOG(1 + ipca_mes / 100))  OVER (ORDER BY mes ROWS BETWEEN 11 PRECEDING AND CURRENT ROW)) - 1 AS ipca_12m_fator,
        COUNT(ipca_mes)                    OVER (ORDER BY mes ROWS BETWEEN 11 PRECEDING AND CURRENT ROW)     AS meses_ipca,
        EXP(SUM(LOG(1 + selic_mes / 100)) OVER (ORDER BY mes ROWS BETWEEN 11 PRECEDING AND CURRENT ROW)) - 1 AS selic_12m_fator,
        COUNT(selic_mes)                   OVER (ORDER BY mes ROWS BETWEEN 11 PRECEDING AND CURRENT ROW)     AS meses_selic
    FROM dbo.vw_indicadores_mensais
)
SELECT
    mes, ipca_mes, selic_mes, dolar,
    CASE WHEN meses_ipca = 12  THEN ipca_12m_fator * 100 END  AS ipca_12m,
    CASE WHEN meses_selic = 12 THEN selic_12m_fator * 100 END AS selic_12m,
    CASE WHEN meses_ipca = 12 AND meses_selic = 12
         THEN ((1 + selic_12m_fator) / (1 + ipca_12m_fator) - 1) * 100 END AS juro_real_12m
FROM acum;
GO
SELECT TOP 6 * FROM dbo.vw_indicadores_12m ORDER BY mes DESC;