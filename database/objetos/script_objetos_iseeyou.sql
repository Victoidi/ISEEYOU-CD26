/*
    I SEE YOU | Trabalho de Conclusão de Curso (Técnico em Ciência de Dados)
    BANCO DB_I_SEE_YOU (SQL Server 2019+) - OBJETOS PROGRAMÁVEIS

    Conteúdo, na ordem em que precisam ser criados:
      1. Funções ............ FN_SY_IDADE, FN_SY_EH_MENOR, FN_SY_CAL_PERIODO, FN_SY_SALDO_PONTOS
      2. Views do app ....... 7 views (vw_info_usuario ... vw_mundo_usuario)
      3. Views do dashboard . 10 views vw_dash_*
      4. Procedures ......... SP_SY_CONVITE_CRIAR, SP_SY_INICIAR_MISSAO, SP_SY_DESBLOQUEAR_USUARIO
      5. Triggers ........... TR_SY_USUARIO_SOFT_DELETE, TR_SY_SEQUENCIA_LOG_STATUS, TR_SY_USUARIO_INICIALIZA

    Pré-requisito: script_DDL-iseeyou.sql já executado.
    Todos os objetos usam CREATE OR ALTER e o índice só é criado se não
    existir: o script pode ser executado de novo sem erro.
*/
USE DB_I_SEE_YOU;
GO

-- ========================================================================
-- 1. FUNÇÕES
--    FN_SY_IDADE vem antes de FN_SY_EH_MENOR, que a usa.
--    FN_SY_CAL_PERIODO é usada pela vw_sono_semanal; FN_SY_SALDO_PONTOS pela vw_missoes_usuario.
-- ========================================================================

-- ---------------------------------------------------------------------
-- FN_SY_IDADE
-- ---------------------------------------------------------------------
-- Idade em anos completos a partir da data de nascimento.
--    Uso: SELECT dbo.FN_SY_IDADE('2009-01-15');
CREATE OR ALTER FUNCTION dbo.FN_SY_IDADE (@dt_nascimento DATE)
RETURNS INT
AS
BEGIN
    DECLARE @idade INT;

    -- DATEDIFF só conta a virada do ano
    SET @idade = DATEDIFF(YEAR, @dt_nascimento, GETDATE());

    -- Se o aniversário deste ano ainda não chegou, tira 1
    IF DATEADD(YEAR, @idade, @dt_nascimento) > GETDATE()
        SET @idade = @idade - 1;

    RETURN @idade;
END;
GO

-- ---------------------------------------------------------------------
-- FN_SY_EH_MENOR
-- ---------------------------------------------------------------------
-- Diz se o usuário é menor de idade: 1 = menor, 0 = maior, NULL = não existe.
--    Usa a FN_SY_IDADE, então precisa ser criada depois dela.
--    Uso: SELECT dbo.FN_SY_EH_MENOR(1);
CREATE OR ALTER FUNCTION dbo.FN_SY_EH_MENOR (@id_usuario INT)
RETURNS BIT
AS
BEGIN
    DECLARE @dt_nascimento DATE;

    SELECT @dt_nascimento = dt_nascimento
    FROM dbo.TB_SY_USUARIO
    WHERE id_usuario = @id_usuario;

    IF @dt_nascimento IS NULL
        RETURN NULL;

    IF dbo.FN_SY_IDADE(@dt_nascimento) < 18
        RETURN 1;

    RETURN 0;
END;
GO

-- ---------------------------------------------------------------------
-- FN_SY_CAL_PERIODO
-- ---------------------------------------------------------------------
-- Horas entre duas datas, com casas decimais (7h30 = 7.50).
CREATE OR ALTER FUNCTION dbo.FN_SY_CAL_PERIODO (@dt_inicio DATETIME2, @dt_fim DATETIME2)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @qnt_horas DECIMAL(10,2);
    SET @qnt_horas = DATEDIFF(MINUTE, @dt_inicio, @dt_fim);

    RETURN @qnt_horas / 60;
END;
GO

-- ---------------------------------------------------------------------
-- FN_SY_SALDO_PONTOS
-- ---------------------------------------------------------------------
-- Índice de apoio ao cálculo do saldo (lê só id_usuario, tipo e pontos).
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_MOVIMENTACAO_PONTOS_USUARIO'
                 AND object_id = OBJECT_ID('dbo.TB_SY_MOVIMENTACAO_PONTOS'))
    CREATE NONCLUSTERED INDEX IX_MOVIMENTACAO_PONTOS_USUARIO
    ON dbo.TB_SY_MOVIMENTACAO_PONTOS (id_usuario)
    INCLUDE (tp_movimentacao, nr_pontos);
GO

-- Saldo = créditos (C) - débitos (D). Sem movimentação, devolve 0.
CREATE OR ALTER FUNCTION dbo.FN_SY_SALDO_PONTOS(@usuario INT)

RETURNS INT
AS
BEGIN
    DECLARE @saldo INT = (
        SELECT SUM(
            CASE
                WHEN tp_movimentacao = 'C' THEN nr_pontos
                WHEN tp_movimentacao = 'D' THEN -nr_pontos
                ELSE 0
            END
            )
        FROM TB_SY_MOVIMENTACAO_PONTOS
        WHERE id_usuario = @usuario);

    RETURN ISNULL(@saldo, 0);
END;
GO

-- ========================================================================
-- 2. VIEWS DO APLICATIVO (telas)
--    Ordem respeita as dependências: vw_mundo_usuario usa vw_info_usuario;
--    vw_correlacao_sono_estresse usa vw_estresse_semanal e vw_sono_semanal.
-- ========================================================================

-- ---------------------------------------------------------------------
-- vw_info_usuario
-- ---------------------------------------------------------------------
CREATE OR ALTER VIEW vw_info_usuario AS (
SELECT
    r.id_usuario,
    r.nm_exibicao,
    r.id_mundo,
    r.nm_mundo

FROM (
    SELECT
        mu.id_usuario,
        ISNULL(u.nm_exibicao, 'Desconhecido') AS nm_exibicao,
        mu.id_mundo,
        m.nm_mundo,
        ROW_NUMBER() OVER(PARTITION BY mu.id_usuario ORDER BY m.nr_ordem DESC) AS nr_rank

    FROM TB_SY_A_USUARIO_MUNDO mu
    LEFT JOIN TB_SY_USUARIO u
    ON mu.id_usuario = u.id_usuario

    LEFT JOIN TB_SY_MUNDO m
    ON mu.id_mundo = m.id_mundo
) r

WHERE r.nr_rank = 1
);
GO

-- ---------------------------------------------------------------------
-- vw_mundo_usuario
-- ---------------------------------------------------------------------
CREATE OR ALTER VIEW vw_mundo_usuario AS (
SELECT
    i.id_usuario,
    i.id_mundo,
    i.nm_mundo,
    m.ds_mundo,
    m.nr_ordem AS nr_nivel,
    (SELECT ISNULL(SUM(mp.nr_pontos), 0)
     FROM TB_SY_MOVIMENTACAO_PONTOS mp
     WHERE mp.id_usuario = i.id_usuario AND mp.tp_movimentacao = 'C') AS nr_pontos_acumulados,
    prox.nr_pontos_necessarios AS nr_pontos_proximo_nivel

FROM vw_info_usuario i
INNER JOIN TB_SY_MUNDO m
ON i.id_mundo = m.id_mundo

LEFT JOIN TB_SY_MUNDO prox
ON m.nr_ordem + 1 = prox.nr_ordem
);
GO

-- ---------------------------------------------------------------------
-- vw_missoes_usuario
-- ---------------------------------------------------------------------
CREATE OR ALTER VIEW vw_missoes_usuario AS (
SELECT
    u.id_usuario,
    m.id_missao,
    m.nm_missao,
    m.ds_missao,
    m.vl_ponto,
    ISNULL(um.fl_concluido, 0) AS fl_concluido,
    dbo.FN_SY_SALDO_PONTOS(u.id_usuario) AS nr_saldo_pontos

FROM TB_SY_USUARIO u
CROSS JOIN TB_SY_MISSAO m
LEFT JOIN TB_SY_A_USUARIO_MISSAO um
ON u.id_usuario = um.id_usuario AND m.id_missao = um.id_missao

WHERE u.dt_exclusao IS NULL
);
GO

-- ---------------------------------------------------------------------
-- vw_eventos_usuario
-- ---------------------------------------------------------------------
CREATE OR ALTER VIEW vw_eventos_usuario AS (
SELECT
    e.id_usuario,
    ISNULL(u.nm_exibicao, 'Desconhecido') AS nm_exibicao,
    e.nm_evento,
    e.ds_evento,
    CAST(DATEADD(HOUR, -3, e.dt_inicio) AS DATE) AS dt_inicio,
    FORMAT(DATEADD(HOUR, -3, e.dt_inicio), 'HH:mm') AS dt_hora_minuto_inicio,
    FORMAT(DATEADD(HOUR, -3, e.dt_inicio), 'dddd', 'pt-BR') AS dt_dia_semana,
    CAST(DATEADD(HOUR, -3, e.dt_fim) AS DATE) AS dt_fim,
    FORMAT(DATEADD(HOUR, -3, e.dt_fim), 'HH:mm') AS dt_hora_minuto_fim,
    e.fl_concluido

FROM TB_SY_EVENTO e
LEFT JOIN TB_SY_USUARIO u
ON e.id_usuario = u.id_usuario
);
GO

-- ---------------------------------------------------------------------
-- vw_estresse_semanal
-- ---------------------------------------------------------------------
CREATE OR ALTER VIEW vw_estresse_semanal AS (
SELECT
    e.id_usuario,
    e.dt_dia,
    DATEADD(DAY, -(DATEDIFF(DAY, '19000101', e.dt_dia) % 7), e.dt_dia) AS dt_inicio_semana,
    CASE DATEDIFF(DAY, '19000101', e.dt_dia) % 7
        WHEN 0 THEN 'Seg'
        WHEN 1 THEN 'Ter'
        WHEN 2 THEN 'Qua'
        WHEN 3 THEN 'Qui'
        WHEN 4 THEN 'Sex'
        WHEN 5 THEN 'Sáb'
        WHEN 6 THEN 'Dom'
    END AS nm_dia_semana,
    DATEDIFF(DAY, '19000101', e.dt_dia) % 7 + 1 AS nr_dia_semana,
    MAX(e.nr_nivel) AS nr_pico

FROM (
    SELECT
        id_usuario,
        CAST(DATEADD(HOUR, -3, dt_registro) AS DATE) AS dt_dia,
        nr_nivel
    FROM TB_SY_MNT_ESTRESSE
) e

GROUP BY e.id_usuario, e.dt_dia
);
GO

-- ---------------------------------------------------------------------
-- vw_sono_semanal
-- ---------------------------------------------------------------------
CREATE OR ALTER VIEW vw_sono_semanal AS (
SELECT
    s.id_usuario,
    s.dt_dia,
    DATEADD(DAY, -(DATEDIFF(DAY, '19000101', s.dt_dia) % 7), s.dt_dia) AS dt_inicio_semana,
    CASE DATEDIFF(DAY, '19000101', s.dt_dia) % 7
        WHEN 0 THEN 'Seg'
        WHEN 1 THEN 'Ter'
        WHEN 2 THEN 'Qua'
        WHEN 3 THEN 'Qui'
        WHEN 4 THEN 'Sex'
        WHEN 5 THEN 'Sáb'
        WHEN 6 THEN 'Dom'
    END AS nm_dia_semana,
    DATEDIFF(DAY, '19000101', s.dt_dia) % 7 + 1 AS nr_dia_semana,
    SUM(s.nr_horas) AS nr_horas_dormidas,
    SUM(s.nr_despertares) AS nr_despertares,
    CAST(AVG(CAST(s.nr_qualidade AS DECIMAL(3,2))) AS DECIMAL(3,2)) AS nr_qualidade_media

FROM (
    SELECT
        id_usuario,
        CAST(DATEADD(HOUR, -3, dt_fim) AS DATE) AS dt_dia,
        nr_despertares,
        nr_qualidade,
        dbo.FN_SY_CAL_PERIODO(dt_inicio, dt_fim) AS nr_horas
    FROM TB_SY_MNT_SONO
) s

GROUP BY s.id_usuario, s.dt_dia
);
GO

-- ---------------------------------------------------------------------
-- vw_correlacao_sono_estresse
-- ---------------------------------------------------------------------
CREATE OR ALTER VIEW vw_correlacao_sono_estresse AS (
SELECT
    e.id_usuario,
    ISNULL(u.nm_exibicao, 'Desconhecido') AS nm_exibicao,
    e.nr_pico,
    s.nr_horas_dormidas,
    e.dt_dia

FROM vw_estresse_semanal e
INNER JOIN vw_sono_semanal s
ON e.id_usuario = s.id_usuario AND e.dt_dia = s.dt_dia

LEFT JOIN TB_SY_USUARIO u
ON e.id_usuario = u.id_usuario
);
GO

-- ========================================================================
-- 3. VIEWS DO DASHBOARD (vw_dash_*)
--    Uma linha por usuário e período; o app/Power BI SEMPRE filtra por id_usuario.
--    Datas em UTC convertidas com -3h; semana começa na segunda; contas excluídas ficam fora.
--    vw_dash_bem_estar_diario usa vw_dash_humor_diario; vw_dash_resumo_semanal usa a de bem-estar.
-- ========================================================================

/* =====================================================================
   1. HUMOR DIÁRIO
   Um registro por usuário e dia: quantidade de registros, intensidade
   média e máxima e o humor predominante (o mais registrado no dia;
   empate resolvido pela maior intensidade e, depois, pelo menor id).
   Uso: calendário de humor ("ano em pixels") e base da view 5.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_humor_diario
AS
WITH registro_humor_local AS (
    SELECT
        rh.id_usuario,
        rh.id_humor,
        rh.nr_intensidade,
        CAST(DATEADD(HOUR, -3, rh.dt_registro) AS DATE) AS dt_dia
    FROM dbo.TB_SY_REGISTRO_HUMOR AS rh
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = rh.id_usuario
    WHERE u.dt_exclusao IS NULL
),
ranking_humor_dia AS (
    SELECT
        id_usuario,
        dt_dia,
        id_humor,
        ROW_NUMBER() OVER (
            PARTITION BY id_usuario, dt_dia
            ORDER BY COUNT(*) DESC, MAX(nr_intensidade) DESC, id_humor
        ) AS nr_posicao
    FROM registro_humor_local
    GROUP BY id_usuario, dt_dia, id_humor
),
resumo_dia AS (
    SELECT
        id_usuario,
        dt_dia,
        COUNT(*) AS qt_registros,
        CAST(AVG(CAST(nr_intensidade AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_intensidade_media,
        MAX(nr_intensidade) AS nr_intensidade_maxima
    FROM registro_humor_local
    GROUP BY id_usuario, dt_dia
)
SELECT
    rd.id_usuario,
    rd.dt_dia,
    DATEADD(DAY, -(DATEDIFF(DAY, '19000101', rd.dt_dia) % 7), rd.dt_dia) AS dt_inicio_semana,
    rd.qt_registros,
    rd.nr_intensidade_media,
    rd.nr_intensidade_maxima,
    h.id_humor AS id_humor_predominante,
    h.nm_humor AS nm_humor_predominante
FROM resumo_dia AS rd
INNER JOIN ranking_humor_dia AS rk
    ON rk.id_usuario = rd.id_usuario
   AND rk.dt_dia = rd.dt_dia
   AND rk.nr_posicao = 1
INNER JOIN dbo.TB_SY_HUMOR AS h
    ON h.id_humor = rk.id_humor;
GO

/* =====================================================================
   2. DISTRIBUIÇÃO MENSAL DE HUMORES
   Quantas vezes cada humor apareceu no mês e qual a fatia (%) dele no
   total de registros do mês. Uso: barras horizontais ou rosca.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_humor_distribuicao_mensal
AS
WITH registro_humor_mes AS (
    SELECT
        rh.id_usuario,
        rh.id_humor,
        rh.nr_intensidade,
        DATEFROMPARTS(
            YEAR(DATEADD(HOUR, -3, rh.dt_registro)),
            MONTH(DATEADD(HOUR, -3, rh.dt_registro)),
            1
        ) AS dt_mes
    FROM dbo.TB_SY_REGISTRO_HUMOR AS rh
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = rh.id_usuario
    WHERE u.dt_exclusao IS NULL
)
SELECT
    rm.id_usuario,
    rm.dt_mes,
    h.id_humor,
    h.nm_humor,
    COUNT(*) AS qt_registros,
    CAST(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY rm.id_usuario, rm.dt_mes)
        AS DECIMAL(5,2)
    ) AS pc_registros_mes,
    CAST(AVG(CAST(rm.nr_intensidade AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_intensidade_media
FROM registro_humor_mes AS rm
INNER JOIN dbo.TB_SY_HUMOR AS h
    ON h.id_humor = rm.id_humor
GROUP BY rm.id_usuario, rm.dt_mes, h.id_humor, h.nm_humor;
GO

/* =====================================================================
   3. MAPA DE CALOR DO HUMOR (dia da semana x período do dia)
   Janela móvel dos últimos dias (definida em parametro_janela) para
   mostrar o padrão recente, e não o histórico inteiro.
   Uso: heatmap 7 colunas x 4 linhas.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_humor_mapa_calor
AS
WITH parametro_janela AS (
    SELECT 90 AS nr_dias_janela
),
registro_humor_local AS (
    SELECT
        rh.id_usuario,
        rh.nr_intensidade,
        DATEADD(HOUR, -3, rh.dt_registro) AS dt_registro_local
    FROM dbo.TB_SY_REGISTRO_HUMOR AS rh
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = rh.id_usuario
    CROSS JOIN parametro_janela AS pj
    WHERE u.dt_exclusao IS NULL
      AND rh.dt_registro >= DATEADD(DAY, -pj.nr_dias_janela, SYSUTCDATETIME())
),
registro_classificado AS (
    SELECT
        id_usuario,
        nr_intensidade,
        DATEDIFF(DAY, '19000101', CAST(dt_registro_local AS DATE)) % 7 + 1 AS nr_dia_semana,
        -- Faixas de 6 horas: 1 madrugada (0-5h), 2 manhã (6-11h), 3 tarde (12-17h), 4 noite (18-23h).
        CASE
            WHEN DATEPART(HOUR, dt_registro_local) < 6 THEN 1
            WHEN DATEPART(HOUR, dt_registro_local) < 12 THEN 2
            WHEN DATEPART(HOUR, dt_registro_local) < 18 THEN 3
            ELSE 4
        END AS nr_periodo_dia
    FROM registro_humor_local
)
SELECT
    id_usuario,
    nr_dia_semana,
    CASE nr_dia_semana
        WHEN 1 THEN 'Seg' WHEN 2 THEN 'Ter' WHEN 3 THEN 'Qua' WHEN 4 THEN 'Qui'
        WHEN 5 THEN 'Sex' WHEN 6 THEN 'Sáb' WHEN 7 THEN 'Dom'
    END AS nm_dia_semana,
    nr_periodo_dia,
    CASE nr_periodo_dia
        WHEN 1 THEN 'Madrugada' WHEN 2 THEN 'Manhã' WHEN 3 THEN 'Tarde' WHEN 4 THEN 'Noite'
    END AS nm_periodo_dia,
    COUNT(*) AS qt_registros,
    CAST(AVG(CAST(nr_intensidade AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_intensidade_media
FROM registro_classificado
GROUP BY id_usuario, nr_dia_semana, nr_periodo_dia;
GO

/* =====================================================================
   4. GATILHOS DE ESTRESSE POR MÊS
   Ocorrências de cada gatilho no mês, nível médio de estresse quando
   ele aparece e a posição no ranking do mês (1 = mais frequente).
   Uso: barras horizontais "o que mais te estressou".
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_gatilho_mensal
AS
WITH estresse_gatilho_mes AS (
    SELECT
        e.id_usuario,
        eg.id_gatilho,
        e.nr_nivel,
        DATEFROMPARTS(
            YEAR(DATEADD(HOUR, -3, e.dt_registro)),
            MONTH(DATEADD(HOUR, -3, e.dt_registro)),
            1
        ) AS dt_mes
    FROM dbo.TB_SY_MNT_ESTRESSE AS e
    INNER JOIN dbo.TB_SY_A_ESTRESSE_GATILHO AS eg
        ON eg.id_estresse = e.id_estresse
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = e.id_usuario
    WHERE u.dt_exclusao IS NULL
)
SELECT
    egm.id_usuario,
    egm.dt_mes,
    g.id_gatilho,
    g.nm_gatilho,
    COUNT(*) AS qt_ocorrencias,
    CAST(AVG(CAST(egm.nr_nivel AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_nivel_medio,
    DENSE_RANK() OVER (
        PARTITION BY egm.id_usuario, egm.dt_mes
        ORDER BY COUNT(*) DESC
    ) AS nr_ranking_mes
FROM estresse_gatilho_mes AS egm
INNER JOIN dbo.TB_SY_GATILHO AS g
    ON g.id_gatilho = egm.id_gatilho
GROUP BY egm.id_usuario, egm.dt_mes, g.id_gatilho, g.nm_gatilho;
GO

/* =====================================================================
   5. BEM-ESTAR DIÁRIO (visão consolidada)
   Um registro por usuário e dia em que houve QUALQUER registro de humor,
   estresse ou sono. Colunas vazias indicam que aquele tipo não foi
   registrado no dia (não são zero).
   Uso: linha do tempo combinada e base das correlações (sono x humor,
   sono x estresse). Correlação nos registros do usuário não indica causa.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_bem_estar_diario
AS
WITH estresse_dia AS (
    SELECT
        id_usuario,
        CAST(DATEADD(HOUR, -3, dt_registro) AS DATE) AS dt_dia,
        CAST(AVG(CAST(nr_nivel AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_estresse_medio,
        MAX(nr_nivel) AS nr_estresse_pico
    FROM dbo.TB_SY_MNT_ESTRESSE
    GROUP BY id_usuario, CAST(DATEADD(HOUR, -3, dt_registro) AS DATE)
),
sono_dia AS (
    SELECT
        id_usuario,
        CAST(DATEADD(HOUR, -3, dt_fim) AS DATE) AS dt_dia,
        CAST(SUM(DATEDIFF(MINUTE, dt_inicio, dt_fim)) / 60.0 AS DECIMAL(4,2)) AS nr_horas_sono,
        CAST(AVG(CAST(nr_qualidade AS DECIMAL(4,2))) AS DECIMAL(3,2)) AS nr_qualidade_sono_media,
        SUM(nr_despertares) AS qt_despertares
    FROM dbo.TB_SY_MNT_SONO
    GROUP BY id_usuario, CAST(DATEADD(HOUR, -3, dt_fim) AS DATE)
),
dia_com_registro AS (
    SELECT id_usuario, dt_dia FROM dbo.vw_dash_humor_diario
    UNION
    SELECT id_usuario, dt_dia FROM estresse_dia
    UNION
    SELECT id_usuario, dt_dia FROM sono_dia
)
SELECT
    d.id_usuario,
    d.dt_dia,
    DATEADD(DAY, -(DATEDIFF(DAY, '19000101', d.dt_dia) % 7), d.dt_dia) AS dt_inicio_semana,
    hd.nm_humor_predominante,
    hd.nr_intensidade_media AS nr_intensidade_humor_media,
    ed.nr_estresse_medio,
    ed.nr_estresse_pico,
    sd.nr_horas_sono,
    sd.nr_qualidade_sono_media,
    sd.qt_despertares
FROM dia_com_registro AS d
INNER JOIN dbo.TB_SY_USUARIO AS u
    ON u.id_usuario = d.id_usuario
LEFT JOIN dbo.vw_dash_humor_diario AS hd
    ON hd.id_usuario = d.id_usuario AND hd.dt_dia = d.dt_dia
LEFT JOIN estresse_dia AS ed
    ON ed.id_usuario = d.id_usuario AND ed.dt_dia = d.dt_dia
LEFT JOIN sono_dia AS sd
    ON sd.id_usuario = d.id_usuario AND sd.dt_dia = d.dt_dia
WHERE u.dt_exclusao IS NULL;
GO

/* =====================================================================
   6. RESUMO SEMANAL ("sua semana em números")
   Indicadores por semana e a variação em relação à semana anterior
   (semana de calendário imediatamente anterior). Uso: cards de KPI da tela inicial.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_resumo_semanal
AS
WITH bem_estar_semana AS (
    SELECT
        id_usuario,
        dt_inicio_semana,
        COUNT(*) AS qt_dias_com_registro,
        CAST(AVG(nr_estresse_medio) AS DECIMAL(3,2)) AS nr_estresse_medio,
        CAST(AVG(nr_horas_sono) AS DECIMAL(4,2)) AS nr_horas_sono_media,
        CAST(AVG(nr_qualidade_sono_media) AS DECIMAL(3,2)) AS nr_qualidade_sono_media
    FROM dbo.vw_dash_bem_estar_diario
    GROUP BY id_usuario, dt_inicio_semana
),
credito_local AS (
    SELECT
        id_usuario,
        nr_pontos,
        CAST(DATEADD(HOUR, -3, dt_registro) AS DATE) AS dt_dia
    FROM dbo.TB_SY_MOVIMENTACAO_PONTOS
    WHERE tp_movimentacao = 'C'
),
credito_semana AS (
    SELECT
        id_usuario,
        nr_pontos,
        DATEADD(DAY, -(DATEDIFF(DAY, '19000101', dt_dia) % 7), dt_dia) AS dt_inicio_semana
    FROM credito_local
),
pontos_semana AS (
    SELECT
        id_usuario,
        dt_inicio_semana,
        SUM(nr_pontos) AS qt_pontos_ganhos
    FROM credito_semana
    GROUP BY id_usuario, dt_inicio_semana
),
semana_com_atividade AS (
    SELECT id_usuario, dt_inicio_semana FROM bem_estar_semana
    UNION
    SELECT id_usuario, dt_inicio_semana FROM pontos_semana
),
resumo AS (
    SELECT
        s.id_usuario,
        s.dt_inicio_semana,
        ISNULL(bs.qt_dias_com_registro, 0) AS qt_dias_com_registro,
        bs.nr_estresse_medio,
        bs.nr_horas_sono_media,
        bs.nr_qualidade_sono_media,
        ISNULL(ps.qt_pontos_ganhos, 0) AS qt_pontos_ganhos
    FROM semana_com_atividade AS s
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = s.id_usuario
    LEFT JOIN bem_estar_semana AS bs
        ON bs.id_usuario = s.id_usuario AND bs.dt_inicio_semana = s.dt_inicio_semana
    LEFT JOIN pontos_semana AS ps
        ON ps.id_usuario = s.id_usuario AND ps.dt_inicio_semana = s.dt_inicio_semana
    WHERE u.dt_exclusao IS NULL
)
SELECT
    atual.id_usuario,
    atual.dt_inicio_semana,
    DATEADD(DAY, 6, atual.dt_inicio_semana) AS dt_fim_semana,
    atual.qt_dias_com_registro,
    atual.nr_estresse_medio,
    atual.nr_estresse_medio - anterior.nr_estresse_medio AS nr_variacao_estresse,
    atual.nr_horas_sono_media,
    atual.nr_horas_sono_media - anterior.nr_horas_sono_media AS nr_variacao_horas_sono,
    atual.nr_qualidade_sono_media,
    atual.qt_pontos_ganhos
FROM resumo AS atual
LEFT JOIN resumo AS anterior
    ON anterior.id_usuario = atual.id_usuario
   AND anterior.dt_inicio_semana = DATEADD(DAY, -7, atual.dt_inicio_semana);
GO

/* =====================================================================
   7. EXTRATO MENSAL DE PONTOS
   Créditos por origem, débitos (resgates e ajustes) e saldo acumulado
   mês a mês. A origem A (ajuste) pode ser crédito ou débito.
   Uso: barras empilhadas por origem + linha de saldo.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_pontos_extrato_mensal
AS
WITH movimentacao_mes AS (
    SELECT
        mp.id_usuario,
        mp.nr_pontos,
        mp.tp_movimentacao,
        mp.tp_origem,
        DATEFROMPARTS(
            YEAR(DATEADD(HOUR, -3, mp.dt_registro)),
            MONTH(DATEADD(HOUR, -3, mp.dt_registro)),
            1
        ) AS dt_mes
    FROM dbo.TB_SY_MOVIMENTACAO_PONTOS AS mp
    INNER JOIN dbo.TB_SY_USUARIO AS u
        ON u.id_usuario = mp.id_usuario
    WHERE u.dt_exclusao IS NULL
),
resumo_mes AS (
    SELECT
        id_usuario,
        dt_mes,
        SUM(CASE WHEN tp_movimentacao = 'C' AND tp_origem = 'M' THEN nr_pontos ELSE 0 END) AS qt_pontos_missao,
        SUM(CASE WHEN tp_movimentacao = 'C' AND tp_origem = 'Q' THEN nr_pontos ELSE 0 END) AS qt_pontos_conquista,
        SUM(CASE WHEN tp_movimentacao = 'C' AND tp_origem = 'S' THEN nr_pontos ELSE 0 END) AS qt_pontos_sequencia,
        SUM(CASE WHEN tp_movimentacao = 'C' AND tp_origem = 'A' THEN nr_pontos ELSE 0 END) AS qt_pontos_ajuste_credito,
        SUM(CASE WHEN tp_movimentacao = 'C' THEN nr_pontos ELSE 0 END) AS qt_pontos_creditados,
        SUM(CASE WHEN tp_movimentacao = 'D' THEN nr_pontos ELSE 0 END) AS qt_pontos_debitados
    FROM movimentacao_mes
    GROUP BY id_usuario, dt_mes
)
SELECT
    id_usuario,
    dt_mes,
    qt_pontos_missao,
    qt_pontos_conquista,
    qt_pontos_sequencia,
    qt_pontos_ajuste_credito,
    qt_pontos_creditados,
    qt_pontos_debitados,
    qt_pontos_creditados - qt_pontos_debitados AS qt_saldo_mes,
    SUM(qt_pontos_creditados - qt_pontos_debitados) OVER (
        PARTITION BY id_usuario
        ORDER BY dt_mes
        ROWS UNBOUNDED PRECEDING
    ) AS qt_saldo_acumulado
FROM resumo_mes;
GO

/* =====================================================================
   8. RESUMO DA GAMIFICAÇÃO
   Um registro por usuário ativo com o progresso geral. Cada métrica é
   agregada em CTE própria antes do JOIN, para não multiplicar linhas.
   Pontos acumulados = só créditos (mesma regra de vw_mundo_usuario:
   o usuário não perde nível ao resgatar prêmios).
   Uso: cards da tela "Minha jornada" junto com vw_mundo_usuario.
   ===================================================================== */
CREATE OR ALTER VIEW dbo.vw_dash_gamificacao_resumo
AS
WITH pontos_usuario AS (
    SELECT
        id_usuario,
        SUM(CASE WHEN tp_movimentacao = 'C' THEN nr_pontos ELSE 0 END) AS qt_pontos_acumulados,
        SUM(CASE WHEN tp_movimentacao = 'C' THEN nr_pontos ELSE -nr_pontos END) AS qt_saldo_pontos
    FROM dbo.TB_SY_MOVIMENTACAO_PONTOS
    GROUP BY id_usuario
),
missoes_usuario AS (
    SELECT
        id_usuario,
        SUM(CASE WHEN fl_concluido = 1 THEN 1 ELSE 0 END) AS qt_missoes_concluidas,
        SUM(CASE WHEN fl_concluido = 0 THEN 1 ELSE 0 END) AS qt_missoes_em_andamento
    FROM dbo.TB_SY_A_USUARIO_MISSAO
    GROUP BY id_usuario
),
conquistas_usuario AS (
    SELECT id_usuario, COUNT(*) AS qt_conquistas_obtidas
    FROM dbo.TB_SY_A_USUARIO_CONQUISTA
    GROUP BY id_usuario
),
mundos_usuario AS (
    SELECT id_usuario, COUNT(*) AS qt_mundos_desbloqueados
    FROM dbo.TB_SY_A_USUARIO_MUNDO
    GROUP BY id_usuario
),
resgates_usuario AS (
    SELECT id_usuario, COUNT(*) AS qt_premios_resgatados
    FROM dbo.TB_SY_RESGATE_PREMIO
    GROUP BY id_usuario
),
total_catalogo AS (
    SELECT
        (SELECT COUNT(*) FROM dbo.TB_SY_MISSAO) AS qt_missoes_total,
        (SELECT COUNT(*) FROM dbo.TB_SY_CONQUISTA WHERE fl_ativo = 1) AS qt_conquistas_total,
        (SELECT COUNT(*) FROM dbo.TB_SY_MUNDO WHERE fl_ativo = 1) AS qt_mundos_total
)
SELECT
    u.id_usuario,
    ISNULL(u.nm_exibicao, 'Desconhecido') AS nm_exibicao,
    ISNULL(pu.qt_pontos_acumulados, 0) AS qt_pontos_acumulados,
    ISNULL(pu.qt_saldo_pontos, 0) AS qt_saldo_pontos,
    ISNULL(sq.nr_sequencia_atual, 0) AS nr_sequencia_atual,
    ISNULL(sq.nr_maior_sequencia, 0) AS nr_maior_sequencia,
    ISNULL(mu.qt_missoes_concluidas, 0) AS qt_missoes_concluidas,
    ISNULL(mu.qt_missoes_em_andamento, 0) AS qt_missoes_em_andamento,
    tc.qt_missoes_total,
    ISNULL(cu.qt_conquistas_obtidas, 0) AS qt_conquistas_obtidas,
    tc.qt_conquistas_total,
    CAST(
        100.0 * ISNULL(cu.qt_conquistas_obtidas, 0) / NULLIF(tc.qt_conquistas_total, 0)
        AS DECIMAL(5,2)
    ) AS pc_conquistas_obtidas,
    ISNULL(mn.qt_mundos_desbloqueados, 0) AS qt_mundos_desbloqueados,
    tc.qt_mundos_total,
    ISNULL(rg.qt_premios_resgatados, 0) AS qt_premios_resgatados
FROM dbo.TB_SY_USUARIO AS u
CROSS JOIN total_catalogo AS tc
LEFT JOIN pontos_usuario AS pu ON pu.id_usuario = u.id_usuario
LEFT JOIN dbo.TB_SY_SEQUENCIA AS sq ON sq.id_usuario = u.id_usuario
LEFT JOIN missoes_usuario AS mu ON mu.id_usuario = u.id_usuario
LEFT JOIN conquistas_usuario AS cu ON cu.id_usuario = u.id_usuario
LEFT JOIN mundos_usuario AS mn ON mn.id_usuario = u.id_usuario
LEFT JOIN resgates_usuario AS rg ON rg.id_usuario = u.id_usuario
WHERE u.dt_exclusao IS NULL;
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

/* =====================================================================
   EXEMPLOS DE CONSUMO (a aplicação troca @id_usuario pelo usuário logado)
   ---------------------------------------------------------------------
   DECLARE @id_usuario INT = 1;

   -- Cards da tela inicial: semana atual e anterior
   SELECT TOP (2) * FROM dbo.vw_dash_resumo_semanal
   WHERE id_usuario = @id_usuario ORDER BY dt_inicio_semana DESC;

   -- Calendário de humor do ano
   SELECT dt_dia, nm_humor_predominante, nr_intensidade_media
   FROM dbo.vw_dash_humor_diario
   WHERE id_usuario = @id_usuario AND dt_dia >= DATEFROMPARTS(YEAR(GETDATE()), 1, 1);

   -- Top 5 gatilhos do mês atual
   SELECT TOP (5) nm_gatilho, qt_ocorrencias, nr_nivel_medio
   FROM dbo.vw_dash_gatilho_mensal
   WHERE id_usuario = @id_usuario
     AND dt_mes = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
   ORDER BY nr_ranking_mes, nm_gatilho;
   ===================================================================== */
GO

-- ========================================================================
-- 4. PROCEDURES
-- ========================================================================

-- ---------------------------------------------------------------------
-- SP_SY_CONVITE_CRIAR
-- ---------------------------------------------------------------------
-- Usuário cria um convite de guardião (nasce pendente, 'P').
--    O guardião só é preenchido quando alguém aceitar.
--    tp_relacao: F família | A amigo | P parceiro | O outro
--    Uso: EXEC dbo.SP_SY_CONVITE_CRIAR @id_usuario_monitorado = 1, @tp_relacao = 'F';
CREATE OR ALTER PROCEDURE dbo.SP_SY_CONVITE_CRIAR
    @id_usuario_monitorado INT,
    @tp_relacao            CHAR(1)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.TB_SY_USUARIO
                   WHERE id_usuario = @id_usuario_monitorado AND dt_exclusao IS NULL)
    BEGIN
        PRINT 'Usuário inexistente ou excluído.';
        RETURN;
    END;

    -- st_convite e dt_solicitacao são preenchidos pelo DEFAULT da tabela
    INSERT INTO dbo.TB_SY_CONVITE_GUARDIAO (tp_relacao, id_usuario_monitorado)
    VALUES (@tp_relacao, @id_usuario_monitorado);

    PRINT 'Convite criado.';
END;
GO

-- ---------------------------------------------------------------------
-- SP_SY_INICIAR_MISSAO
-- ---------------------------------------------------------------------
-- Usuário abre uma missão (fica com fl_concluido = 0).
--    Se a missão não existir, a FK do banco já barra o INSERT.
--    Uso: EXEC dbo.SP_SY_INICIAR_MISSAO @id_usuario = 1, @id_missao = 3;
CREATE OR ALTER PROCEDURE dbo.SP_SY_INICIAR_MISSAO
    @id_usuario INT,
    @id_missao  INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.TB_SY_USUARIO
                   WHERE id_usuario = @id_usuario AND dt_exclusao IS NULL)
    BEGIN
        PRINT 'Usuário inexistente ou excluído.';
        RETURN;
    END;

    IF EXISTS (SELECT 1 FROM dbo.TB_SY_A_USUARIO_MISSAO
               WHERE id_usuario = @id_usuario AND id_missao = @id_missao)
    BEGIN
        PRINT 'Essa missão já foi iniciada.';
        RETURN;
    END;

    INSERT INTO dbo.TB_SY_A_USUARIO_MISSAO (id_usuario, id_missao)
    VALUES (@id_usuario, @id_missao);

    PRINT 'Missão iniciada.';
END;
GO

-- ---------------------------------------------------------------------
-- SP_SY_DESBLOQUEAR_USUARIO
-- ---------------------------------------------------------------------
-- Usuário desfaz um bloqueio que ele mesmo fez.
--    Não apaga a linha: só preenche dt_fim, para manter o histórico.
--    Uso: EXEC dbo.SP_SY_DESBLOQUEAR_USUARIO @id_usuario = 2, @id_bloqueio = 3;
CREATE OR ALTER PROCEDURE dbo.SP_SY_DESBLOQUEAR_USUARIO
    @id_usuario  INT,
    @id_bloqueio INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.TB_SY_BLOQUEIO_USUARIO
                   WHERE id_bloqueio = @id_bloqueio
                     AND id_usuario  = @id_usuario
                     AND dt_fim IS NULL)
    BEGIN
        PRINT 'Bloqueio inexistente, já encerrado ou não pertence ao usuário.';
        RETURN;
    END;

    UPDATE dbo.TB_SY_BLOQUEIO_USUARIO
    SET dt_fim = SYSUTCDATETIME()
    WHERE id_bloqueio = @id_bloqueio;

    PRINT 'Bloqueio encerrado.';
END;
GO

-- ========================================================================
-- 5. TRIGGERS
--    TR_SY_USUARIO_INICIALIZA fica por último: crie DEPOIS da carga de dados (DML).
-- ========================================================================

-- ---------------------------------------------------------------------
-- TR_SY_USUARIO_SOFT_DELETE
-- ---------------------------------------------------------------------
-- DELETE de usuário vira exclusão lógica: só preenche dt_exclusao.
--    INSTEAD OF = roda NO LUGAR do DELETE, então a linha não é apagada
--    e as FKs dos registros do usuário não quebram.
CREATE OR ALTER TRIGGER dbo.TR_SY_USUARIO_SOFT_DELETE
ON dbo.TB_SY_USUARIO
INSTEAD OF DELETE
AS
BEGIN
    UPDATE dbo.TB_SY_USUARIO
    SET dt_exclusao = SYSUTCDATETIME()
    WHERE id_usuario IN (SELECT id_usuario FROM deleted)
      AND dt_exclusao IS NULL;
END;
GO

-- ---------------------------------------------------------------------
-- TR_SY_SEQUENCIA_LOG_STATUS
-- ---------------------------------------------------------------------
-- Sempre que a sequência atual mudar, grava o antes e o depois no log.
CREATE OR ALTER TRIGGER dbo.TR_SY_SEQUENCIA_LOG_STATUS
ON dbo.TB_SY_SEQUENCIA
AFTER UPDATE
AS
BEGIN
    INSERT INTO dbo.TB_SY_LOG_STATUS_SEQUENCIA (nr_anterior, nr_novo, id_sequencia)
    SELECT d.nr_sequencia_atual, i.nr_sequencia_atual, i.id_sequencia
    FROM inserted i
    JOIN deleted d ON d.id_sequencia = i.id_sequencia
    -- só registra se o número mudou de verdade (o CHECK do log também exige isso)
    WHERE i.nr_sequencia_atual <> d.nr_sequencia_atual;
END;
GO

-- ---------------------------------------------------------------------
-- TR_SY_USUARIO_INICIALIZA
-- ---------------------------------------------------------------------
-- Ao cadastrar um usuário, cria a sequência dele zerada.
--    ATENÇÃO: crie depois da carga de dados. A carga já insere as sequências,
--    e com o trigger ativo cada usuário ganharia uma segunda (erro de UNIQUE).
CREATE OR ALTER TRIGGER dbo.TR_SY_USUARIO_INICIALIZA
ON dbo.TB_SY_USUARIO
AFTER INSERT
AS
BEGIN
    INSERT INTO dbo.TB_SY_SEQUENCIA (nr_sequencia_atual, nr_maior_sequencia, dt_ultima_atividade, id_usuario)
    SELECT 0, 0, dt_registro, id_usuario
    FROM inserted;
END;
GO
