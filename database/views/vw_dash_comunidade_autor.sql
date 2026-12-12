USE DB_I_SEE_YOU;
GO

/* =====================================================================
   10. MINHA PARTICIPAÇÃO NA COMUNIDADE
   Para o AUTOR: publicações ativas por mês e o apoio recebido.
   Reações: J = "já passei por isso", A = apoio. Só reações ativas.
   As reações são agregadas por publicação antes do JOIN (sem fan-out).
   O feed continua anônimo: a view só é lida pelo próprio autor.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_comunidade_autor
AS
WITH reacao_por_publicacao AS (
    SELECT
        id_publicacao,
        SUM(CASE WHEN tp_reacao = 'J' THEN 1 ELSE 0 END) AS qt_reacoes_ja_passei,
        SUM(CASE WHEN tp_reacao = 'A' THEN 1 ELSE 0 END) AS qt_reacoes_apoio
    FROM dbo.TB_SY_A_REACAO_PUBLICACAO
    WHERE fl_ativo = 1
    GROUP BY id_publicacao
),
publicacao_ativa AS (
    SELECT
        p.id_publicacao,
        p.id_usuario,
        DATEFROMPARTS(
            YEAR(DATEADD(HOUR, -3, p.dt_registro)),
            MONTH(DATEADD(HOUR, -3, p.dt_registro)),
            1
        ) AS dt_mes
    FROM dbo.TB_SY_PUBLICACAO AS p
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = p.id_usuario
    WHERE u.dt_exclusao IS NULL
      AND p.st_publicacao = 'A'
)
SELECT
    pa.id_usuario,
    pa.dt_mes,
    COUNT(*) AS qt_publicacoes_ativas,
    SUM(ISNULL(rp.qt_reacoes_ja_passei, 0)) AS qt_reacoes_ja_passei,
    SUM(ISNULL(rp.qt_reacoes_apoio, 0)) AS qt_reacoes_apoio
FROM publicacao_ativa AS pa
LEFT JOIN reacao_por_publicacao AS rp
    ON rp.id_publicacao = pa.id_publicacao
GROUP BY pa.id_usuario, pa.dt_mes;
GO
