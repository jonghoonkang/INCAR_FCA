SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    IF COL_LENGTH(N'dbo.TB_EQUIPMENT', N'Process_CD') IS NULL
    BEGIN
        EXEC(N'
            ALTER TABLE dbo.TB_EQUIPMENT
                ADD Process_CD VARCHAR(20) NULL;
        ');

        EXEC(N'
            UPDATE dbo.TB_EQUIPMENT
               SET Process_CD = (
                   SELECT TOP (1) Process_CD
                     FROM dbo.TB_PROCESS
                    WHERE Use_YN = ''Y''
                    ORDER BY Sequence_NO, Process_ID
               )
             WHERE Process_CD IS NULL;
        ');

        EXEC(N'
            IF EXISTS (
                SELECT 1
                  FROM dbo.TB_EQUIPMENT
                 WHERE Process_CD IS NULL
            )
                THROW 52001, N''활성 공정이 없어 기존 설비의 매핑 공정을 자동 설정할 수 없습니다.'', 1;
        ');

        EXEC(N'
            ALTER TABLE dbo.TB_EQUIPMENT
                ALTER COLUMN Process_CD VARCHAR(20) NOT NULL;
        ');
    END;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
