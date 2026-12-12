USE DB_I_SEE_YOU;
GO

-- Índice de apoio ao cálculo do saldo (lê só id_usuario, tipo e pontos).
IF NOT EXISTS (SELECT 1 FROM sys.indexes
               WHERE name = 'IX_MOVIMENTACAO_PONTOS_USUARIO'
                 AND object_id = OBJECT_ID('dbo.TB_SY_MOVIMENTACAO_PONTOS'))
    CREATE NONCLUSTERED INDEX IX_MOVIMENTACAO_PONTOS_USUARIO
    ON dbo.TB_SY_MOVIMENTACAO_PONTOS (id_usuario)
    INCLUDE (tp_movimentacao, nr_pontos);
GO

-- Saldo = créditos (C) - débitos (D). Sem movimentação, devolve 0.
--    Usada pela vw_missoes_usuario.
--    Uso: SELECT dbo.FN_SY_SALDO_PONTOS(1);
CREATE OR ALTER FUNCTION dbo.FN_SY_SALDO_PONTOS (@usuario INT)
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
        FROM dbo.TB_SY_MOVIMENTACAO_PONTOS
        WHERE id_usuario = @usuario);

    RETURN ISNULL(@saldo, 0);
END;
GO
