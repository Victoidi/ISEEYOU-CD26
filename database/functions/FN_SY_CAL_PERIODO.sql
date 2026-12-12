USE DB_I_SEE_YOU;
GO

-- Horas entre duas datas, com casas decimais (7h30 = 7.50).
--    Usada pela vw_sono_semanal para a duração do sono.
--    Uso: SELECT dbo.FN_SY_CAL_PERIODO('2026-11-01 23:00', '2026-11-02 06:30');
CREATE OR ALTER FUNCTION dbo.FN_SY_CAL_PERIODO (@dt_inicio DATETIME2, @dt_fim DATETIME2)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @qnt_horas DECIMAL(10,2);
    SET @qnt_horas = DATEDIFF(MINUTE, @dt_inicio, @dt_fim);

    RETURN @qnt_horas / 60;
END;
GO
