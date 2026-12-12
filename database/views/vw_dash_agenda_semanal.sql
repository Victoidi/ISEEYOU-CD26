USE DB_I_SEE_YOU;
GO

/* =====================================================================
   9. AGENDA SEMANAL (organização pessoal)
   Eventos por semana de início: total, concluídos, taxa de conclusão e
   eventos já vencidos que não foram marcados como concluídos.
   Uso: barras de conclusão semanal.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_agenda_semanal
AS
WITH evento_local AS (
    SELECT
        ev.id_usuario,
        ev.fl_concluido,
        ev.dt_fim,
        CAST(DATEADD(HOUR, -3, ev.dt_inicio) AS DATE) AS dt_dia_inicio
    FROM dbo.TB_SY_EVENTO AS ev
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = ev.id_usuario
    WHERE u.dt_exclusao IS NULL
),
evento_semana AS (
    SELECT
        id_usuario,
        fl_concluido,
        dt_fim,
        DATEADD(DAY, -(DATEDIFF(DAY, '19000101', dt_dia_inicio) % 7), dt_dia_inicio) AS dt_inicio_semana
    FROM evento_local
)
SELECT
    id_usuario,
    dt_inicio_semana,
    COUNT(*) AS qt_eventos,
    SUM(CASE WHEN fl_concluido = 1 THEN 1 ELSE 0 END) AS qt_eventos_concluidos,
    CAST(
        100.0 * SUM(CASE WHEN fl_concluido = 1 THEN 1 ELSE 0 END) / COUNT(*)
        AS DECIMAL(5,2)
    ) AS pc_conclusao,
    SUM(CASE WHEN fl_concluido = 0 AND dt_fim < SYSUTCDATETIME() THEN 1 ELSE 0 END) AS qt_eventos_vencidos
FROM evento_semana
GROUP BY id_usuario, dt_inicio_semana;
GO
