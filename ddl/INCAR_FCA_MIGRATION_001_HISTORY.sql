SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.TB_PROCESS_EXECUTION', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.TB_PROCESS_EXECUTION (
            Execution_ID       BIGINT IDENTITY(1,1) NOT NULL,
            Request_ID         UNIQUEIDENTIFIER NULL,
            Request_Hash       VARBINARY(32) NULL,
            Prev_Execution_ID  BIGINT NULL,
            Inspection_ID      VARCHAR(20) NULL,
            Product_ID         VARCHAR(20) NOT NULL,
            WO_NO              VARCHAR(20) NOT NULL,
            Lot_NO             VARCHAR(20) NOT NULL,
            Process_ID         VARCHAR(30) NOT NULL,
            Equipment_ID       VARCHAR(20) NULL,
            Worker_ID          VARCHAR(20) NOT NULL,
            Start_DT           DATETIME2(3) NOT NULL
                CONSTRAINT DF_TB_PROCESS_EXECUTION_Start_DT DEFAULT SYSUTCDATETIME(),
            End_DT             DATETIME2(3) NULL,
            Result_CD          VARCHAR(5) NULL,
            Error_CD           VARCHAR(10) NULL,
            Attempt_NO         INT NOT NULL
                CONSTRAINT DF_TB_PROCESS_EXECUTION_Attempt_NO DEFAULT 1,
            Use_YN             CHAR(1) NOT NULL
                CONSTRAINT DF_TB_PROCESS_EXECUTION_Use_YN DEFAULT 'Y',
            Created_By         VARCHAR(20) NOT NULL
                CONSTRAINT DF_TB_PROCESS_EXECUTION_Created_By DEFAULT 'SYSTEM',
            Created_DT         DATETIME2(3) NOT NULL
                CONSTRAINT DF_TB_PROCESS_EXECUTION_Created_DT DEFAULT SYSUTCDATETIME(),
            CONSTRAINT PK_TB_PROCESS_EXECUTION
                PRIMARY KEY CLUSTERED (Execution_ID),
            CONSTRAINT FK_TB_PROCESS_EXECUTION_PREVIOUS
                FOREIGN KEY (Prev_Execution_ID)
                REFERENCES dbo.TB_PROCESS_EXECUTION (Execution_ID),
            CONSTRAINT CK_TB_PROCESS_EXECUTION_Attempt_NO CHECK (Attempt_NO > 0),
            CONSTRAINT CK_TB_PROCESS_EXECUTION_Use_YN CHECK (Use_YN IN ('Y', 'N'))
        );
    END;

    IF OBJECT_ID(N'dbo.TB_INSPECTION_RESULT', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.TB_INSPECTION_RESULT (
            Seq_NO             BIGINT IDENTITY(1,1) NOT NULL,
            Execution_ID       BIGINT NOT NULL,
            Inspection_Item_ID VARCHAR(10) NOT NULL,
            Raw_Value          NVARCHAR(256) NOT NULL,
            Numeric_Value      DECIMAL(19,6) NULL,
            Unit               NVARCHAR(20) NULL,
            Judgment_CD        VARCHAR(5) NULL,
            Defect_CD          VARCHAR(10) NULL,
            Measured_By        VARCHAR(20) NOT NULL,
            Measured_DT        DATETIME2(3) NOT NULL
                CONSTRAINT DF_TB_INSPECTION_RESULT_Measured_DT DEFAULT SYSUTCDATETIME(),
            Use_YN             CHAR(1) NOT NULL
                CONSTRAINT DF_TB_INSPECTION_RESULT_Use_YN DEFAULT 'Y',
            Created_By         VARCHAR(20) NOT NULL,
            Created_DT         DATETIME2(3) NOT NULL
                CONSTRAINT DF_TB_INSPECTION_RESULT_Created_DT DEFAULT SYSUTCDATETIME(),
            CONSTRAINT PK_TB_INSPECTION_RESULT PRIMARY KEY CLUSTERED (Seq_NO),
            CONSTRAINT FK_TB_INSPECTION_RESULT_EXECUTION
                FOREIGN KEY (Execution_ID)
                REFERENCES dbo.TB_PROCESS_EXECUTION (Execution_ID),
            CONSTRAINT FK_TB_INSPECTION_RESULT_ITEM
                FOREIGN KEY (Inspection_Item_ID)
                REFERENCES dbo.TB_INSPECTION_ITEM (Inspection_Item_ID),
            CONSTRAINT CK_TB_INSPECTION_RESULT_Use_YN CHECK (Use_YN IN ('Y', 'N'))
        );
    END;

    IF OBJECT_ID(N'dbo.TB_AUDIT_HISTORY', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.TB_AUDIT_HISTORY (
            Audit_ID      BIGINT IDENTITY(1,1) NOT NULL,
            Request_ID    UNIQUEIDENTIFIER NULL,
            User_ID       VARCHAR(20) NOT NULL,
            Action_CD     VARCHAR(20) NOT NULL,
            Entity_Type   VARCHAR(50) NOT NULL,
            Entity_ID     NVARCHAR(200) NOT NULL,
            Before_JSON   NVARCHAR(MAX) NULL,
            After_JSON    NVARCHAR(MAX) NULL,
            Client_IP     VARCHAR(45) NULL,
            Created_DT    DATETIME2(3) NOT NULL
                CONSTRAINT DF_TB_AUDIT_HISTORY_Created_DT DEFAULT SYSUTCDATETIME(),
            CONSTRAINT PK_TB_AUDIT_HISTORY PRIMARY KEY CLUSTERED (Audit_ID),
            CONSTRAINT CK_TB_AUDIT_HISTORY_Before_JSON
                CHECK (Before_JSON IS NULL OR ISJSON(Before_JSON) = 1),
            CONSTRAINT CK_TB_AUDIT_HISTORY_After_JSON
                CHECK (After_JSON IS NULL OR ISJSON(After_JSON) = 1)
        );
    END;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE object_id = OBJECT_ID(N'dbo.TB_PROCESS_EXECUTION')
          AND name = N'UX_TB_PROCESS_EXECUTION_Request_ID'
    )
        CREATE UNIQUE INDEX UX_TB_PROCESS_EXECUTION_Request_ID
            ON dbo.TB_PROCESS_EXECUTION (Request_ID)
            WHERE Request_ID IS NOT NULL;

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE object_id = OBJECT_ID(N'dbo.TB_PROCESS_EXECUTION')
          AND name = N'IX_TB_PROCESS_EXECUTION_Product_DT'
    )
        CREATE INDEX IX_TB_PROCESS_EXECUTION_Product_DT
            ON dbo.TB_PROCESS_EXECUTION (Product_ID, Created_DT DESC)
            INCLUDE (Process_ID, Result_CD, Error_CD, WO_NO);

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE object_id = OBJECT_ID(N'dbo.TB_INSPECTION_RESULT')
          AND name = N'IX_TB_INSPECTION_RESULT_Execution'
    )
        CREATE INDEX IX_TB_INSPECTION_RESULT_Execution
            ON dbo.TB_INSPECTION_RESULT (Execution_ID, Seq_NO)
            INCLUDE (Inspection_Item_ID, Raw_Value, Numeric_Value, Judgment_CD);

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE object_id = OBJECT_ID(N'dbo.TB_AUDIT_HISTORY')
          AND name = N'IX_TB_AUDIT_HISTORY_Entity_DT'
    )
        CREATE INDEX IX_TB_AUDIT_HISTORY_Entity_DT
            ON dbo.TB_AUDIT_HISTORY (Entity_Type, Entity_ID, Created_DT DESC);

    IF NOT EXISTS (
        SELECT 1
        FROM sys.indexes
        WHERE object_id = OBJECT_ID(N'dbo.TB_AUDIT_HISTORY')
          AND name = N'IX_TB_AUDIT_HISTORY_User_DT'
    )
        CREATE INDEX IX_TB_AUDIT_HISTORY_User_DT
            ON dbo.TB_AUDIT_HISTORY (User_ID, Created_DT DESC);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
