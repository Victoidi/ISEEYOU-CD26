/* ZZZ | Validação pós-carga (deve ser o último arquivo). Esperado: 0 em todas as linhas de #r. */
USE [DB_I_SEE_YOU];
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
SET NOCOUNT ON;

IF OBJECT_ID('tempdb..#r') IS NOT NULL DROP TABLE #r;
CREATE TABLE #r (regra NVARCHAR(200) NOT NULL, violacoes BIGINT NOT NULL);

-- 1) contagem por tabela x manifesto
DECLARE @esperado TABLE (tabela SYSNAME, linhas BIGINT);
INSERT INTO @esperado VALUES
(N'TB_SY_PLANO', 4),
(N'TB_SY_LINK', 150),
(N'TB_SY_MISSAO', 40),
(N'TB_SY_CATEGORIA_MISSAO', 8),
(N'TB_SY_A_CATEGORIA_MISSAO', 58),
(N'TB_SY_GATILHO', 20),
(N'TB_SY_CONQUISTA', 30),
(N'TB_SY_MUNDO', 8),
(N'TB_SY_CATEGORIA_PUBLICACAO', 10),
(N'TB_SY_TERMO_VERSAO', 14),
(N'TB_SY_HUMOR', 16),
(N'TB_SY_PREMIO', 25),
(N'TB_SY_AUDIO_RELAXAMENTO', 120),
(N'TB_SY_USUARIO', 1008),
(N'TB_SY_SEQUENCIA', 1008),
(N'TB_SY_RESPONSAVEL', 236),
(N'TB_SY_CONSENTIMENTO_RESPONSAVEL', 260),
(N'TB_SY_VINCULO_RESPONSAVEL', 260),
(N'TB_SY_TERMO_LGPD', 4799),
(N'TB_SY_DISPOSITIVO', 1312),
(N'TB_SY_ARQUIVO_USUARIO', 458),
(N'TB_SY_LOG_ACESSO', 133818),
(N'TB_SY_MNT_SONO', 85112),
(N'TB_SY_REGISTRO_HUMOR', 137427),
(N'TB_SY_MNT_ESTRESSE', 47252),
(N'TB_SY_A_ESTRESSE_GATILHO', 74657),
(N'TB_SY_EVENTO', 13051),
(N'TB_SY_LOG_STATUS_EVENTO', 25277),
(N'TB_SY_MEMORIA_AFETIVA', 1649),
(N'TB_SY_ARQUIVO_MEMORIA', 2230),
(N'TB_SY_MOVIMENTACAO_PONTOS', 28076),
(N'TB_SY_A_USUARIO_MISSAO', 9429),
(N'TB_SY_A_USUARIO_CONQUISTA', 11886),
(N'TB_SY_A_USUARIO_MUNDO', 3265),
(N'TB_SY_RESGATE_PREMIO', 4533),
(N'TB_SY_LOG_STATUS_SEQUENCIA', 146927),
(N'TB_SY_PUBLICACAO', 2884),
(N'TB_SY_LOG_STATUS_PUBLICACAO', 3363),
(N'TB_SY_A_REACAO_PUBLICACAO', 23598),
(N'TB_SY_DENUNCIA', 236),
(N'TB_SY_LOG_STATUS_DENUNCIA', 708),
(N'TB_SY_BLOQUEIO_USUARIO', 97),
(N'TB_SY_ASSINATURA', 155),
(N'TB_SY_LOG_STATUS_ASSINATURA', 502),
(N'TB_SY_TRANSACAO_ASSINATURA', 384),
(N'TB_SY_CONVITE_GUARDIAO', 304),
(N'TB_SY_LOG_ACESSO_GUARDIAO', 10180);
DECLARE @real TABLE (tabela SYSNAME, linhas BIGINT);
INSERT INTO @real
SELECT N'TB_SY_PLANO', COUNT_BIG(*) FROM dbo.TB_SY_PLANO
UNION ALL SELECT N'TB_SY_LINK', COUNT_BIG(*) FROM dbo.TB_SY_LINK
UNION ALL SELECT N'TB_SY_MISSAO', COUNT_BIG(*) FROM dbo.TB_SY_MISSAO
UNION ALL SELECT N'TB_SY_CATEGORIA_MISSAO', COUNT_BIG(*) FROM dbo.TB_SY_CATEGORIA_MISSAO
UNION ALL SELECT N'TB_SY_A_CATEGORIA_MISSAO', COUNT_BIG(*) FROM dbo.TB_SY_A_CATEGORIA_MISSAO
UNION ALL SELECT N'TB_SY_GATILHO', COUNT_BIG(*) FROM dbo.TB_SY_GATILHO
UNION ALL SELECT N'TB_SY_CONQUISTA', COUNT_BIG(*) FROM dbo.TB_SY_CONQUISTA
UNION ALL SELECT N'TB_SY_MUNDO', COUNT_BIG(*) FROM dbo.TB_SY_MUNDO
UNION ALL SELECT N'TB_SY_CATEGORIA_PUBLICACAO', COUNT_BIG(*) FROM dbo.TB_SY_CATEGORIA_PUBLICACAO
UNION ALL SELECT N'TB_SY_TERMO_VERSAO', COUNT_BIG(*) FROM dbo.TB_SY_TERMO_VERSAO
UNION ALL SELECT N'TB_SY_HUMOR', COUNT_BIG(*) FROM dbo.TB_SY_HUMOR
UNION ALL SELECT N'TB_SY_PREMIO', COUNT_BIG(*) FROM dbo.TB_SY_PREMIO
UNION ALL SELECT N'TB_SY_AUDIO_RELAXAMENTO', COUNT_BIG(*) FROM dbo.TB_SY_AUDIO_RELAXAMENTO
UNION ALL SELECT N'TB_SY_USUARIO', COUNT_BIG(*) FROM dbo.TB_SY_USUARIO
UNION ALL SELECT N'TB_SY_SEQUENCIA', COUNT_BIG(*) FROM dbo.TB_SY_SEQUENCIA
UNION ALL SELECT N'TB_SY_RESPONSAVEL', COUNT_BIG(*) FROM dbo.TB_SY_RESPONSAVEL
UNION ALL SELECT N'TB_SY_CONSENTIMENTO_RESPONSAVEL', COUNT_BIG(*) FROM dbo.TB_SY_CONSENTIMENTO_RESPONSAVEL
UNION ALL SELECT N'TB_SY_VINCULO_RESPONSAVEL', COUNT_BIG(*) FROM dbo.TB_SY_VINCULO_RESPONSAVEL
UNION ALL SELECT N'TB_SY_TERMO_LGPD', COUNT_BIG(*) FROM dbo.TB_SY_TERMO_LGPD
UNION ALL SELECT N'TB_SY_DISPOSITIVO', COUNT_BIG(*) FROM dbo.TB_SY_DISPOSITIVO
UNION ALL SELECT N'TB_SY_ARQUIVO_USUARIO', COUNT_BIG(*) FROM dbo.TB_SY_ARQUIVO_USUARIO
UNION ALL SELECT N'TB_SY_LOG_ACESSO', COUNT_BIG(*) FROM dbo.TB_SY_LOG_ACESSO
UNION ALL SELECT N'TB_SY_MNT_SONO', COUNT_BIG(*) FROM dbo.TB_SY_MNT_SONO
UNION ALL SELECT N'TB_SY_REGISTRO_HUMOR', COUNT_BIG(*) FROM dbo.TB_SY_REGISTRO_HUMOR
UNION ALL SELECT N'TB_SY_MNT_ESTRESSE', COUNT_BIG(*) FROM dbo.TB_SY_MNT_ESTRESSE
UNION ALL SELECT N'TB_SY_A_ESTRESSE_GATILHO', COUNT_BIG(*) FROM dbo.TB_SY_A_ESTRESSE_GATILHO
UNION ALL SELECT N'TB_SY_EVENTO', COUNT_BIG(*) FROM dbo.TB_SY_EVENTO
UNION ALL SELECT N'TB_SY_LOG_STATUS_EVENTO', COUNT_BIG(*) FROM dbo.TB_SY_LOG_STATUS_EVENTO
UNION ALL SELECT N'TB_SY_MEMORIA_AFETIVA', COUNT_BIG(*) FROM dbo.TB_SY_MEMORIA_AFETIVA
UNION ALL SELECT N'TB_SY_ARQUIVO_MEMORIA', COUNT_BIG(*) FROM dbo.TB_SY_ARQUIVO_MEMORIA
UNION ALL SELECT N'TB_SY_MOVIMENTACAO_PONTOS', COUNT_BIG(*) FROM dbo.TB_SY_MOVIMENTACAO_PONTOS
UNION ALL SELECT N'TB_SY_A_USUARIO_MISSAO', COUNT_BIG(*) FROM dbo.TB_SY_A_USUARIO_MISSAO
UNION ALL SELECT N'TB_SY_A_USUARIO_CONQUISTA', COUNT_BIG(*) FROM dbo.TB_SY_A_USUARIO_CONQUISTA
UNION ALL SELECT N'TB_SY_A_USUARIO_MUNDO', COUNT_BIG(*) FROM dbo.TB_SY_A_USUARIO_MUNDO
UNION ALL SELECT N'TB_SY_RESGATE_PREMIO', COUNT_BIG(*) FROM dbo.TB_SY_RESGATE_PREMIO
UNION ALL SELECT N'TB_SY_LOG_STATUS_SEQUENCIA', COUNT_BIG(*) FROM dbo.TB_SY_LOG_STATUS_SEQUENCIA
UNION ALL SELECT N'TB_SY_PUBLICACAO', COUNT_BIG(*) FROM dbo.TB_SY_PUBLICACAO
UNION ALL SELECT N'TB_SY_LOG_STATUS_PUBLICACAO', COUNT_BIG(*) FROM dbo.TB_SY_LOG_STATUS_PUBLICACAO
UNION ALL SELECT N'TB_SY_A_REACAO_PUBLICACAO', COUNT_BIG(*) FROM dbo.TB_SY_A_REACAO_PUBLICACAO
UNION ALL SELECT N'TB_SY_DENUNCIA', COUNT_BIG(*) FROM dbo.TB_SY_DENUNCIA
UNION ALL SELECT N'TB_SY_LOG_STATUS_DENUNCIA', COUNT_BIG(*) FROM dbo.TB_SY_LOG_STATUS_DENUNCIA
UNION ALL SELECT N'TB_SY_BLOQUEIO_USUARIO', COUNT_BIG(*) FROM dbo.TB_SY_BLOQUEIO_USUARIO
UNION ALL SELECT N'TB_SY_ASSINATURA', COUNT_BIG(*) FROM dbo.TB_SY_ASSINATURA
UNION ALL SELECT N'TB_SY_LOG_STATUS_ASSINATURA', COUNT_BIG(*) FROM dbo.TB_SY_LOG_STATUS_ASSINATURA
UNION ALL SELECT N'TB_SY_TRANSACAO_ASSINATURA', COUNT_BIG(*) FROM dbo.TB_SY_TRANSACAO_ASSINATURA
UNION ALL SELECT N'TB_SY_CONVITE_GUARDIAO', COUNT_BIG(*) FROM dbo.TB_SY_CONVITE_GUARDIAO
UNION ALL SELECT N'TB_SY_LOG_ACESSO_GUARDIAO', COUNT_BIG(*) FROM dbo.TB_SY_LOG_ACESSO_GUARDIAO;
INSERT INTO #r SELECT N'Contagem diferente do manifesto: ' + e.tabela, ABS(e.linhas - ISNULL(r.linhas, 0))
FROM @esperado e LEFT JOIN @real r ON r.tabela = e.tabela WHERE ISNULL(r.linhas, -1) <> e.linhas;
INSERT INTO #r VALUES (N'Contagem por tabela confere com o manifesto (47 tabelas)', 0);

-- 2) restrições (CHECK e FK) revalidadas pelo próprio SQL Server
DECLARE @dbcc TABLE (tabela NVARCHAR(400), restricao NVARCHAR(400), onde NVARCHAR(4000));
INSERT INTO @dbcc EXEC (N'DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS, NO_INFOMSGS');
INSERT INTO #r SELECT N'DBCC CHECKCONSTRAINTS (ALL_CONSTRAINTS)', COUNT(*) FROM @dbcc;
INSERT INTO #r SELECT N'Restrições desabilitadas ou não confiáveis', COUNT(*) FROM (SELECT name FROM sys.check_constraints WHERE is_disabled = 1 OR is_not_trusted = 1 UNION ALL SELECT name FROM sys.foreign_keys WHERE is_disabled = 1 OR is_not_trusted = 1) x;

-- 3) regras de negócio que o DDL não garante
INSERT INTO #r (regra, violacoes) SELECT N'Sono sobreposto (mesmo usuário)', COUNT(*) FROM (SELECT dt_inicio, LAG(dt_fim) OVER (PARTITION BY id_usuario ORDER BY dt_inicio) AS fim_ant FROM dbo.TB_SY_MNT_SONO) x WHERE dt_inicio < fim_ant;
INSERT INTO #r (regra, violacoes) SELECT N'Saldo de pontos negativo em algum instante', COUNT(*) FROM (SELECT SUM(CASE tp_movimentacao WHEN 'C' THEN nr_pontos ELSE -nr_pontos END) OVER (PARTITION BY id_usuario ORDER BY dt_registro, tp_movimentacao, id_movimentacao_pontos ROWS UNBOUNDED PRECEDING) AS saldo FROM dbo.TB_SY_MOVIMENTACAO_PONTOS) x WHERE saldo < 0;
INSERT INTO #r (regra, violacoes) SELECT N'Débito R sem resgate correspondente', COUNT(*) FROM dbo.TB_SY_MOVIMENTACAO_PONTOS m WHERE m.tp_origem = 'R' AND NOT EXISTS (SELECT 1 FROM dbo.TB_SY_RESGATE_PREMIO r WHERE r.id_usuario = m.id_usuario AND r.nr_pontos_gastos = m.nr_pontos AND r.dt_registro = m.dt_registro);
INSERT INTO #r (regra, violacoes) SELECT N'Resgate sem débito R', COUNT(*) FROM dbo.TB_SY_RESGATE_PREMIO r WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_MOVIMENTACAO_PONTOS m WHERE m.tp_origem = 'R' AND r.id_usuario = m.id_usuario AND r.nr_pontos_gastos = m.nr_pontos AND r.dt_registro = m.dt_registro);
INSERT INTO #r (regra, violacoes) SELECT N'Menor (no cadastro) sem vínculo de responsável', COUNT(*) FROM dbo.TB_SY_USUARIO u WHERE u.tp_perfil = 'U' AND u.dt_registro < DATEADD(HOUR, 3, CAST(DATEADD(YEAR, 18, u.dt_nascimento) AS DATETIME2)) AND NOT EXISTS (SELECT 1 FROM dbo.TB_SY_VINCULO_RESPONSAVEL v WHERE v.id_usuario = u.id_usuario);
INSERT INTO #r (regra, violacoes) SELECT N'Vínculo não encerrado (E) no aniversário de 18 anos', COUNT(*) FROM dbo.TB_SY_VINCULO_RESPONSAVEL v JOIN dbo.TB_SY_USUARIO u ON u.id_usuario = v.id_usuario CROSS APPLY (SELECT DATEADD(HOUR, 3, CAST(DATEADD(YEAR, 18, u.dt_nascimento) AS DATETIME2)) AS t18) a WHERE a.t18 < '2026-11-16' AND (u.dt_exclusao IS NULL OR a.t18 < u.dt_exclusao) AND NOT (v.st_vinculo = 'E' AND v.dt_fim = a.t18);
INSERT INTO #r (regra, violacoes) SELECT N'Registro de menor fora de vínculo vigente', COUNT(*) FROM dbo.TB_SY_REGISTRO_HUMOR h JOIN dbo.TB_SY_USUARIO u ON u.id_usuario = h.id_usuario WHERE h.dt_registro < DATEADD(HOUR, 3, CAST(DATEADD(YEAR, 18, u.dt_nascimento) AS DATETIME2)) AND NOT EXISTS (SELECT 1 FROM dbo.TB_SY_VINCULO_RESPONSAVEL v WHERE v.id_usuario = h.id_usuario AND v.dt_inicio <= h.dt_registro AND (v.dt_fim IS NULL OR h.dt_registro < v.dt_fim));
INSERT INTO #r (regra, violacoes) SELECT N'Denunciante = autor da publicação', COUNT(*) FROM dbo.TB_SY_DENUNCIA d JOIN dbo.TB_SY_PUBLICACAO p ON p.id_publicacao = d.id_publicacao WHERE d.id_usuario_denunciante = p.id_usuario;
INSERT INTO #r (regra, violacoes) SELECT N'Bloqueio que não corresponde à denúncia (bloqueador/bloqueado)', COUNT(*) FROM dbo.TB_SY_BLOQUEIO_USUARIO b JOIN dbo.TB_SY_DENUNCIA d ON d.id_denuncia = b.id_denuncia JOIN dbo.TB_SY_PUBLICACAO p ON p.id_publicacao = d.id_publicacao WHERE b.id_usuario <> d.id_usuario_denunciante OR b.id_usuario_bloqueado <> p.id_usuario;
INSERT INTO #r (regra, violacoes) SELECT N'REGISTRO_HUMOR: sem aceite do termo S vigente no instante', COUNT(*) FROM dbo.TB_SY_REGISTRO_HUMOR x WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_TERMO_LGPD l JOIN dbo.TB_SY_TERMO_VERSAO tv ON tv.id_termo_versao = l.id_termo_versao WHERE tv.tp_termo = 'S' AND l.id_usuario = x.id_usuario AND l.dt_aceite <= x.dt_registro AND (l.dt_revogacao IS NULL OR x.dt_registro < l.dt_revogacao));
INSERT INTO #r (regra, violacoes) SELECT N'MNT_ESTRESSE: sem aceite do termo S vigente no instante', COUNT(*) FROM dbo.TB_SY_MNT_ESTRESSE x WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_TERMO_LGPD l JOIN dbo.TB_SY_TERMO_VERSAO tv ON tv.id_termo_versao = l.id_termo_versao WHERE tv.tp_termo = 'S' AND l.id_usuario = x.id_usuario AND l.dt_aceite <= x.dt_registro AND (l.dt_revogacao IS NULL OR x.dt_registro < l.dt_revogacao));
INSERT INTO #r (regra, violacoes) SELECT N'MNT_SONO: sem aceite do termo S vigente no instante', COUNT(*) FROM dbo.TB_SY_MNT_SONO x WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_TERMO_LGPD l JOIN dbo.TB_SY_TERMO_VERSAO tv ON tv.id_termo_versao = l.id_termo_versao WHERE tv.tp_termo = 'S' AND l.id_usuario = x.id_usuario AND l.dt_aceite <= x.dt_inicio AND (l.dt_revogacao IS NULL OR x.dt_inicio < l.dt_revogacao));
INSERT INTO #r (regra, violacoes) SELECT N'MEMORIA_AFETIVA: sem aceite do termo S vigente no instante', COUNT(*) FROM dbo.TB_SY_MEMORIA_AFETIVA x WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_TERMO_LGPD l JOIN dbo.TB_SY_TERMO_VERSAO tv ON tv.id_termo_versao = l.id_termo_versao WHERE tv.tp_termo = 'S' AND l.id_usuario = x.id_usuario AND l.dt_aceite <= x.dt_registro AND (l.dt_revogacao IS NULL OR x.dt_registro < l.dt_revogacao));
INSERT INTO #r (regra, violacoes) SELECT N'Mais de uma assinatura aberta (P/A/G/C) por usuário', COUNT(*) FROM (SELECT id_usuario FROM dbo.TB_SY_ASSINATURA WHERE st_assinatura IN ('P','A','G','C') GROUP BY id_usuario HAVING COUNT(*) > 1) x;
INSERT INTO #r (regra, violacoes) SELECT N'Reação anterior ao post ou do próprio autor', COUNT(*) FROM dbo.TB_SY_A_REACAO_PUBLICACAO r JOIN dbo.TB_SY_PUBLICACAO p ON p.id_publicacao = r.id_publicacao WHERE r.dt_registro < p.dt_registro OR r.id_usuario = p.id_usuario;
INSERT INTO #r (regra, violacoes) SELECT N'Acesso de guardião fora do período autorizado', COUNT(*) FROM dbo.TB_SY_LOG_ACESSO_GUARDIAO l JOIN dbo.TB_SY_CONVITE_GUARDIAO c ON c.id_convite = l.id_convite WHERE c.dt_aceite IS NULL OR l.dt_acesso < c.dt_aceite OR (c.dt_fim IS NOT NULL AND l.dt_acesso >= c.dt_fim);
INSERT INTO #r (regra, violacoes) SELECT N'Conta excluída com dados sensíveis ou dispositivo', (SELECT COUNT(*) FROM dbo.TB_SY_REGISTRO_HUMOR x JOIN dbo.TB_SY_USUARIO u ON u.id_usuario = x.id_usuario WHERE u.dt_exclusao IS NOT NULL) + (SELECT COUNT(*) FROM dbo.TB_SY_MNT_SONO x JOIN dbo.TB_SY_USUARIO u ON u.id_usuario = x.id_usuario WHERE u.dt_exclusao IS NOT NULL) + (SELECT COUNT(*) FROM dbo.TB_SY_MNT_ESTRESSE x JOIN dbo.TB_SY_USUARIO u ON u.id_usuario = x.id_usuario WHERE u.dt_exclusao IS NOT NULL) + (SELECT COUNT(*) FROM dbo.TB_SY_MEMORIA_AFETIVA x JOIN dbo.TB_SY_USUARIO u ON u.id_usuario = x.id_usuario WHERE u.dt_exclusao IS NOT NULL) + (SELECT COUNT(*) FROM dbo.TB_SY_EVENTO x JOIN dbo.TB_SY_USUARIO u ON u.id_usuario = x.id_usuario WHERE u.dt_exclusao IS NOT NULL) + (SELECT COUNT(*) FROM dbo.TB_SY_DISPOSITIVO x JOIN dbo.TB_SY_USUARIO u ON u.id_usuario = x.id_usuario WHERE u.dt_exclusao IS NOT NULL);
INSERT INTO #r (regra, violacoes) SELECT N'Conta excluída cujo último LOG_ACESSO não é E', COUNT(*) FROM dbo.TB_SY_USUARIO u CROSS APPLY (SELECT TOP (1) tp_evento FROM dbo.TB_SY_LOG_ACESSO l WHERE l.id_usuario = u.id_usuario ORDER BY l.dt_evento DESC, l.id_log_acesso DESC) x WHERE u.dt_exclusao IS NOT NULL AND x.tp_evento <> 'E';
INSERT INTO #r (regra, violacoes) SELECT N'Sequência atual diferente do último log', COUNT(*) FROM dbo.TB_SY_SEQUENCIA s CROSS APPLY (SELECT TOP (1) nr_novo FROM dbo.TB_SY_LOG_STATUS_SEQUENCIA l WHERE l.id_sequencia = s.id_sequencia ORDER BY l.dt_mudanca DESC, l.id_log_status_sequencia DESC) x WHERE x.nr_novo <> s.nr_sequencia_atual;
INSERT INTO #r (regra, violacoes) SELECT N'Mundo desbloqueado sem pontos acumulados suficientes', COUNT(*) FROM dbo.TB_SY_A_USUARIO_MUNDO am JOIN dbo.TB_SY_MUNDO m ON m.id_mundo = am.id_mundo WHERE m.nr_pontos_necessarios > (SELECT ISNULL(SUM(mp.nr_pontos), 0) FROM dbo.TB_SY_MOVIMENTACAO_PONTOS mp WHERE mp.id_usuario = am.id_usuario AND mp.tp_movimentacao = 'C' AND mp.dt_registro <= am.dt_desbloqueio);
INSERT INTO #r (regra, violacoes) SELECT N'Missão concluída sem crédito M de mesmo valor', COUNT(*) FROM dbo.TB_SY_A_USUARIO_MISSAO um JOIN dbo.TB_SY_MISSAO m ON m.id_missao = um.id_missao LEFT JOIN dbo.TB_SY_MOVIMENTACAO_PONTOS mp ON mp.id_movimentacao_pontos = um.id_movimentacao_pontos WHERE um.fl_concluido = 1 AND (mp.tp_origem <> 'M' OR mp.nr_pontos <> m.vl_ponto OR mp.id_movimentacao_pontos IS NULL);
INSERT INTO #r (regra, violacoes) SELECT N'Timestamp de sistema fora da janela (amostra de tabelas)', (SELECT COUNT(*) FROM dbo.TB_SY_USUARIO WHERE dt_registro < '2024-11-16' OR dt_registro >= '2026-11-16') + (SELECT COUNT(*) FROM dbo.TB_SY_REGISTRO_HUMOR WHERE dt_registro < '2024-11-16' OR dt_registro >= '2026-11-16') + (SELECT COUNT(*) FROM dbo.TB_SY_LOG_ACESSO WHERE dt_evento < '2024-11-16' OR dt_evento >= '2026-11-16') + (SELECT COUNT(*) FROM dbo.TB_SY_MOVIMENTACAO_PONTOS WHERE dt_registro < '2024-11-16' OR dt_registro >= '2026-11-16') + (SELECT COUNT(*) FROM dbo.TB_SY_MNT_SONO WHERE dt_inicio < '2024-11-16' OR dt_fim >= '2026-11-16');
INSERT INTO #r (regra, violacoes) SELECT N'LOG_STATUS_PUBLICACAO: cadeia desencadeada ou estado final divergente', COUNT(*) FROM (SELECT l.id_publicacao, l.st_anterior, l.st_novo, LAG(l.st_novo) OVER (PARTITION BY l.id_publicacao ORDER BY l.dt_mudanca, l.id_log_status_publicacao) AS ant_esperado, ROW_NUMBER() OVER (PARTITION BY l.id_publicacao ORDER BY l.dt_mudanca, l.id_log_status_publicacao) AS rn, ROW_NUMBER() OVER (PARTITION BY l.id_publicacao ORDER BY l.dt_mudanca DESC, l.id_log_status_publicacao DESC) AS rd FROM dbo.TB_SY_LOG_STATUS_PUBLICACAO l) x JOIN dbo.TB_SY_PUBLICACAO p ON p.id_publicacao = x.id_publicacao WHERE (x.rn = 1 AND x.st_anterior IS NOT NULL) OR (x.rn > 1 AND (x.st_anterior IS NULL OR x.st_anterior <> x.ant_esperado)) OR (x.rd = 1 AND x.st_novo <> p.st_publicacao);
INSERT INTO #r (regra, violacoes) SELECT N'PUBLICACAO sem log de status', COUNT(*) FROM dbo.TB_SY_PUBLICACAO p WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_LOG_STATUS_PUBLICACAO l WHERE l.id_publicacao = p.id_publicacao);
INSERT INTO #r (regra, violacoes) SELECT N'LOG_STATUS_DENUNCIA: cadeia desencadeada ou estado final divergente', COUNT(*) FROM (SELECT l.id_denuncia, l.st_anterior, l.st_novo, LAG(l.st_novo) OVER (PARTITION BY l.id_denuncia ORDER BY l.dt_mudanca, l.id_log_status_denuncia) AS ant_esperado, ROW_NUMBER() OVER (PARTITION BY l.id_denuncia ORDER BY l.dt_mudanca, l.id_log_status_denuncia) AS rn, ROW_NUMBER() OVER (PARTITION BY l.id_denuncia ORDER BY l.dt_mudanca DESC, l.id_log_status_denuncia DESC) AS rd FROM dbo.TB_SY_LOG_STATUS_DENUNCIA l) x JOIN dbo.TB_SY_DENUNCIA p ON p.id_denuncia = x.id_denuncia WHERE (x.rn = 1 AND x.st_anterior IS NOT NULL) OR (x.rn > 1 AND (x.st_anterior IS NULL OR x.st_anterior <> x.ant_esperado)) OR (x.rd = 1 AND x.st_novo <> p.st_denuncia);
INSERT INTO #r (regra, violacoes) SELECT N'DENUNCIA sem log de status', COUNT(*) FROM dbo.TB_SY_DENUNCIA p WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_LOG_STATUS_DENUNCIA l WHERE l.id_denuncia = p.id_denuncia);
INSERT INTO #r (regra, violacoes) SELECT N'LOG_STATUS_ASSINATURA: cadeia desencadeada ou estado final divergente', COUNT(*) FROM (SELECT l.id_assinatura, l.st_anterior, l.st_novo, LAG(l.st_novo) OVER (PARTITION BY l.id_assinatura ORDER BY l.dt_mudanca, l.id_log_status_assinatura) AS ant_esperado, ROW_NUMBER() OVER (PARTITION BY l.id_assinatura ORDER BY l.dt_mudanca, l.id_log_status_assinatura) AS rn, ROW_NUMBER() OVER (PARTITION BY l.id_assinatura ORDER BY l.dt_mudanca DESC, l.id_log_status_assinatura DESC) AS rd FROM dbo.TB_SY_LOG_STATUS_ASSINATURA l) x JOIN dbo.TB_SY_ASSINATURA p ON p.id_assinatura = x.id_assinatura WHERE (x.rn = 1 AND x.st_anterior IS NOT NULL) OR (x.rn > 1 AND (x.st_anterior IS NULL OR x.st_anterior <> x.ant_esperado)) OR (x.rd = 1 AND x.st_novo <> p.st_assinatura);
INSERT INTO #r (regra, violacoes) SELECT N'ASSINATURA sem log de status', COUNT(*) FROM dbo.TB_SY_ASSINATURA p WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_LOG_STATUS_ASSINATURA l WHERE l.id_assinatura = p.id_assinatura);
INSERT INTO #r (regra, violacoes) SELECT N'LOG_STATUS_EVENTO: cadeia desencadeada ou estado final divergente', COUNT(*) FROM (SELECT l.id_evento, l.fl_anterior, l.fl_novo, LAG(l.fl_novo) OVER (PARTITION BY l.id_evento ORDER BY l.dt_mudanca, l.id_log_status_evento) AS ant_esperado, ROW_NUMBER() OVER (PARTITION BY l.id_evento ORDER BY l.dt_mudanca, l.id_log_status_evento) AS rn, ROW_NUMBER() OVER (PARTITION BY l.id_evento ORDER BY l.dt_mudanca DESC, l.id_log_status_evento DESC) AS rd FROM dbo.TB_SY_LOG_STATUS_EVENTO l) x JOIN dbo.TB_SY_EVENTO p ON p.id_evento = x.id_evento WHERE (x.rn = 1 AND x.fl_anterior IS NOT NULL) OR (x.rn > 1 AND (x.fl_anterior IS NULL OR x.fl_anterior <> x.ant_esperado)) OR (x.rd = 1 AND x.fl_novo <> p.fl_concluido);
INSERT INTO #r (regra, violacoes) SELECT N'EVENTO sem log de status', COUNT(*) FROM dbo.TB_SY_EVENTO p WHERE NOT EXISTS (SELECT 1 FROM dbo.TB_SY_LOG_STATUS_EVENTO l WHERE l.id_evento = p.id_evento);

SELECT regra, violacoes, CASE WHEN violacoes = 0 THEN N'OK' ELSE N'FALHOU' END AS resultado FROM #r ORDER BY CASE WHEN violacoes = 0 THEN 1 ELSE 0 END, regra;
DECLARE @falhas INT = (SELECT COUNT(*) FROM #r WHERE violacoes <> 0);
IF @falhas > 0
    RAISERROR(N'ZZZ_VALIDACAO: %d regra(s) com violação. Veja a grade de resultados.', 16, 1, @falhas);
ELSE
    PRINT N'ZZZ_VALIDACAO: todas as regras com 0 violações.';
GO
