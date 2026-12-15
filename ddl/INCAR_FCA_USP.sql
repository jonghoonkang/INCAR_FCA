-- ============================================================================
-- Error 처리 프로시저
-- ============================================================================
IF OBJECT_ID('USP_GetError', 'P') IS NOT NULL DROP PROCEDURE USP_GetError;
GO
CREATE PROCEDURE USP_GetError
    @P_Save_YN  BIT = 0     -- DB Save(1), No Save(0)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ErrNum         INT           = ERROR_NUMBER();
    DECLARE @ErrSeverity    INT           = ERROR_SEVERITY();
    DECLARE @ErrState       NVARCHAR(48)  = ERROR_STATE();
    DECLARE @ErrLine        INT           = ERROR_LINE();
    DECLARE @ErrProc        NVARCHAR(128) = ISNULL(ERROR_PROCEDURE(), N'Dynamic SQL');
    DECLARE @ErrMsg         NVARCHAR(4000)= ERROR_MESSAGE();

    if @P_Save_YN = 1
    BEGIN
        SELECT  'NG' AS RESULT,
                @ErrNum AS ErrNo,
                @ErrSeverity AS ErrSevr,
                @ErrState AS ErrStat,
                @ErrLine AS ErrLine,
                @ErrProc AS ErrProc,
                @ErrMsg AS errMsg;
                -- [TODO] insert error
    END
    ELSE
    BEGIN
        IF @ErrNum IS NOT NULL
        BEGIN
            SELECT  'NG' AS RESULT,
                    @ErrNum AS ECODE,
                    CONCAT(
                        N'[Procedure: ', @ErrProc,
                        N' | State: ', @ErrState,
                        N' | Line: ', @ErrLine,
                        N' | No: ', @ErrNum, 
                        N'] ', @ErrMsg
                    ) AS MESSAGE;
        END
        ELSE
        BEGIN
            SELECT 'NG' AS RESULT, '알 수 없는 오류가 발생했습니다.' AS MESSAGE;
        END
    END
END;
GO

-- ============================================================================
-- 공통 코드 / 마스터 데이터 수신 프로시저
-- ============================================================================

-------------------------------------------------------------------------------
-- 그룹 공통코드 등록/수정 (USP_SET_GROUP_COMM_CODE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_GROUP_COMM_CODE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_GROUP_COMM_CODE;
GO
CREATE PROCEDURE dbo.USP_SET_GROUP_COMM_CODE
    @P_Group_CD     VARCHAR(10),
    @P_Group_NM     VARCHAR(20),
    @P_Use_YN       CHAR(1)     = 'Y',
    @P_Description  VARCHAR(50) = NULL,
    @P_User_ID      VARCHAR(10) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        MERGE INTO dbo.TB_GROUP_COMM_CODE WITH (HOLDLOCK) AS T
        USING (SELECT @P_Group_CD AS Group_CD) AS S
        ON (T.Group_CD = S.Group_CD)
        WHEN MATCHED THEN
            UPDATE SET
                Group_NM    = @P_Group_NM,
                Description = @P_Description,
                Use_YN      = @P_Use_YN,
                Modified_By = @P_User_ID,
                Modified_DT = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (Group_CD, Group_NM, Description, Use_YN, Created_By, Created_DT)
            VALUES (@P_Group_CD, @P_Group_NM, @P_Description, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 그룹 공통코드 조회 (USP_GET_GROUP_COMM_CODE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_GROUP_COMM_CODE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_GROUP_COMM_CODE;
GO
CREATE PROCEDURE dbo.USP_GET_GROUP_COMM_CODE
    @P_Keyword  VARCHAR(50) = '',
    @P_Use_YN   CHAR(1)     = ''
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT  Group_CD, Group_NM, Use_YN, Description
          FROM  dbo.TB_GROUP_COMM_CODE
         --WHERE (Group_CD = @P_Group_CD OR @P_Group_CD IS NULL);
         WHERE  (@P_Keyword = '' OR Group_CD LIKE '%' + @P_Keyword + '%' OR Group_NM LIKE '%' + @P_Keyword + '%')
           AND  (@P_Use_YN  = '' OR Use_YN = @P_Use_YN)
        ORDER BY Group_CD ASC;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 공통코드 등록/수정 (USP_SET_COMM_CODE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_COMM_CODE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_COMM_CODE;
GO
CREATE PROCEDURE dbo.USP_SET_COMM_CODE
    @P_Group_CD     VARCHAR(10),
    @P_Code         VARCHAR(20),
    @P_Name         VARCHAR(10),
    @P_Disp_NO      INT,
    @P_Value1       VARCHAR(10) = NULL,
    @P_Value2       VARCHAR(10) = NULL,
    @P_Value3       VARCHAR(10) = NULL,
    @P_Use_YN       CHAR(1)     = 'Y',
    @P_Description  VARCHAR(50) = NULL,
    @P_User_ID      VARCHAR(10) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        MERGE INTO dbo.TB_COMM_CODE WITH (HOLDLOCK) AS T
        USING (SELECT @P_Group_CD AS Group_CD, @P_Code AS Code) AS S
        ON (T.Group_CD = S.Group_CD AND T.Code = S.Code)
        WHEN MATCHED THEN
            UPDATE SET 
                Name        = @P_Name,
                Disp_NO     = @P_Disp_NO,
                Value1      = @P_Value1,
                Value2      = @P_Value2,
                Value3      = @P_Value3,
                Description = @P_Description,
                Use_YN      = @P_Use_YN,
                Modified_By = @P_User_ID,
                Modified_DT = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (Group_CD, Code, Name, Disp_NO, Value1, Value2, Value3, Description, Use_YN, Created_By, Created_DT)
            VALUES (@P_Group_CD, @P_Code, @P_Name, @P_Disp_NO, @P_Value1, @P_Value2, @P_Value3, @P_Description, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 공통코드 조회 (USP_GET_COMM_CODE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_COMM_CODE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_COMM_CODE;
GO
CREATE PROCEDURE dbo.USP_GET_COMM_CODE
    @P_Group_CD     VARCHAR(10),
    @P_Code         VARCHAR(10) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT  Group_CD, Code, Name, Disp_NO, Value1, Value2, Value3, Use_YN, Description
          FROM  dbo.TB_COMM_CODE
         WHERE  (Group_CD = @P_Group_CD)
           AND  (Code = @P_Code OR ISNULL(@P_Code, '') = '')
         ORDER BY Disp_NO, Code;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 모델 마스터 등록/수정 (USP_SET_MODEL)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_MODEL', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_MODEL;
GO
CREATE PROCEDURE dbo.USP_SET_MODEL
    @P_Model_CD             VARCHAR(10),
    @P_Model_NM             VARCHAR(30),
    @P_Model_Type           VARCHAR(10) = NULL,
    @P_Color_CD             VARCHAR(10),
    @P_Model_Revision       VARCHAR(10),
    @P_Effective_From_DT    DATETIME2(0),
    @P_Effective_To_DT      DATETIME2(0) = NULL,
    @P_Use_YN               CHAR(1)      = 'Y',
    @P_Description          VARCHAR(50)  = NULL,
    @P_User_ID              VARCHAR(10)  = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;
    PRINT @P_Effective_From_DT;
    PRINT @P_Effective_To_DT;
    BEGIN TRY
        MERGE INTO dbo.TB_MODEL WITH (HOLDLOCK) AS T
        USING (SELECT @P_Model_CD AS Model_CD) AS S
        ON (T.Model_CD = S.Model_CD)
        WHEN MATCHED THEN
            UPDATE SET 
                Model_NM          = @P_Model_NM,
                Model_Type        = @P_Model_Type,
                Color_CD          = @P_Color_CD,
                Model_Revision    = @P_Model_Revision,
                Effective_From_DT = @P_Effective_From_DT,
                Effective_To_DT   = @P_Effective_To_DT,
                Description       = @P_Description,
                Use_YN            = @P_Use_YN,
                Modified_By       = @P_User_ID,
                Modified_DT       = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (Model_CD, Model_NM, Model_Type, Color_CD, Model_Revision, Effective_From_DT, Effective_To_DT, Description, Use_YN, Created_By, Created_DT)
            VALUES (@P_Model_CD, @P_Model_NM, @P_Model_Type, @P_Color_CD, @P_Model_Revision, @P_Effective_From_DT, @P_Effective_To_DT, @P_Description, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 모델 마스터 조회 (USP_GET_MODEL)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_MODEL', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_MODEL;
GO
CREATE PROCEDURE dbo.USP_GET_MODEL
    @P_Keyword  VARCHAR(50) = '',
    @P_Use_YN   CHAR(1)     = ''
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT  Model_CD, Model_NM, Model_Type, Color_CD, Model_Revision, 
                CONVERT(VARCHAR(19), Effective_From_DT, 120) AS Effective_From_DT,
                CONVERT(VARCHAR(19), Effective_To_DT, 120)   AS Effective_To_DT,
                Use_YN, Description
          FROM  dbo.TB_MODEL M
         WHERE  (@P_Keyword = '' OR Model_CD LIKE '%' + @P_Keyword + '%' OR Model_NM LIKE '%' + @P_Keyword + '%')
           AND  (@P_Use_YN  = '' OR Use_YN = @P_Use_YN)
        ORDER BY Model_CD;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 불량코드 등록/수정 (USP_SET_DEFECT_CODE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_DEFECT_CODE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_DEFECT_CODE;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_DEFECT_CODE
    @P_Defect_CD      VARCHAR(10),
    @P_Defect_NM      VARCHAR(20),
    @P_Defect_Type_CD VARCHAR(20),
    @P_Process_CD     VARCHAR(10),
    @P_Severity_CD    VARCHAR(10),
    @P_Use_YN         CHAR(1)     = 'Y',
    @P_Description    VARCHAR(50) = NULL,
    @P_Worker_ID      VARCHAR(10) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TargetCD  VARCHAR(10) = UPPER(LTRIM(RTRIM(@P_Defect_CD)));
    DECLARE @CleanNM   VARCHAR(20) = LTRIM(RTRIM(@P_Defect_NM));
    DECLARE @TypeCD    VARCHAR(20) = LTRIM(RTRIM(@P_Defect_Type_CD));
    DECLARE @ProcCD    VARCHAR(10) = LTRIM(RTRIM(@P_Process_CD));
    DECLARE @SevCD     VARCHAR(10) = LTRIM(RTRIM(@P_Severity_CD));
    DECLARE @ActorID   VARCHAR(10) = ISNULL(NULLIF(LTRIM(RTRIM(@P_Worker_ID)), ''), 'SYSTEM');
    DECLARE @IsUpdate  BIT         = 0;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM dbo.TB_DEFECT_CODE WITH (HOLDLOCK) WHERE Defect_CD = @TargetCD)
            SET @IsUpdate = 1;

        MERGE INTO dbo.TB_DEFECT_CODE WITH (HOLDLOCK) AS T
        USING (SELECT @TargetCD AS Defect_CD) AS S
        ON (T.Defect_CD = S.Defect_CD)
        WHEN MATCHED THEN
            UPDATE SET
                T.Defect_NM      = @CleanNM,
                T.Defect_Type_CD = @TypeCD,
                T.Process_CD     = @ProcCD,
                T.Severity_CD    = @SevCD,
                T.Use_YN         = ISNULL(@P_Use_YN, 'Y'),
                T.Description    = NULLIF(LTRIM(RTRIM(@P_Description)), ''),
                T.Modified_By    = @ActorID,
                T.Modified_DT    = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (
                Defect_CD, Defect_NM, Defect_Type_CD, Process_CD, Severity_CD,
                Use_YN, Created_By, Created_DT, Description
            )
            VALUES (
                @TargetCD,
                @CleanNM,
                @TypeCD,
                @ProcCD,
                @SevCD,
                ISNULL(@P_Use_YN, 'Y'),
                @ActorID,
                SYSUTCDATETIME(),
                NULLIF(LTRIM(RTRIM(@P_Description)), '')
            );

        IF @IsUpdate = 0
            SELECT 'OK' AS RESULT, N'불량코드가 정상적으로 등록되었습니다.' AS Message;
        ELSE
            SELECT 'OK' AS RESULT, N'불량코드 정보가 수정되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        SELECT 'NG' AS RESULT, ERROR_MESSAGE() AS Message;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 불량코드 조회 (USP_GET_DEFECT_CODE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_DEFECT_CODE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_DEFECT_CODE;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_DEFECT_CODE
    @P_Keyword        VARCHAR(30) = '',
    @P_Defect_Type_CD VARCHAR(20) = '',
    @P_Process_CD     VARCHAR(10) = '',
    @P_Use_YN         VARCHAR(1)  = ''
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Key VARCHAR(30) = LTRIM(RTRIM(ISNULL(@P_Keyword, '')));

    SELECT  D.Defect_CD,
            D.Defect_NM,
            D.Defect_Type_CD,
            ISNULL(T.Name, D.Defect_Type_CD)          AS Defect_Type_NM,
            D.Process_CD,
            ISNULL(P.Process_NM, D.Process_CD)        AS Process_NM,
            D.Severity_CD,
            ISNULL(S.Name, D.Severity_CD)             AS Severity_NM,
            D.Use_YN,
            D.Description,
            D.Created_By,
            CONVERT(VARCHAR(19), DATEADD(HOUR, 9, D.Created_DT), 120)  AS Created_DT,
            D.Modified_By,
            CONVERT(VARCHAR(19), DATEADD(HOUR, 9, D.Modified_DT), 120) AS Modified_DT
      FROM  dbo.TB_DEFECT_CODE D
      LEFT JOIN dbo.TB_COMM_CODE T
        ON T.Group_CD = 'DFT001' AND T.Code = D.Defect_Type_CD
      LEFT JOIN dbo.TB_COMM_CODE S
        ON S.Group_CD = 'SEV001' AND S.Code = D.Severity_CD
      LEFT JOIN (
          SELECT Process_CD, MAX(Process_NM) AS Process_NM
          FROM dbo.TB_PROCESS
          GROUP BY Process_CD
      ) P ON P.Process_CD = D.Process_CD
     WHERE (@Key = '' OR D.Defect_CD LIKE '%' + @Key + '%' OR D.Defect_NM LIKE '%' + @Key + '%')
       AND (ISNULL(@P_Defect_Type_CD, '') = '' OR D.Defect_Type_CD = @P_Defect_Type_CD)
       AND (ISNULL(@P_Process_CD, '') = '' OR D.Process_CD = @P_Process_CD)
       AND (ISNULL(@P_Use_YN, '') = '' OR D.Use_YN = @P_Use_YN)
     ORDER BY D.Process_CD ASC, D.Defect_CD ASC;
END;
GO

-------------------------------------------------------------------------------
-- 작업자의 공정별 자격 목록 조회 (USP_GET_WORK_SKILLS)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_WORK_SKILLS', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_WORK_SKILLS;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_WORK_SKILLS
    @P_User_ID VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  S.Seq_NO,
            S.Work_Skill_ID,
            S.User_ID,
            S.Process_CD,
            ISNULL(P.Process_NM, S.Process_CD)          AS Process_NM,
            S.Skill_Level_CD,
            ISNULL(L.Name, S.Skill_Level_CD)            AS Skill_Level_NM,
            CONVERT(VARCHAR(8), S.Certified_DT, 112)    AS Certified_DT,
            CONVERT(VARCHAR(8), S.Expired_DT, 112)      AS Expired_DT,
            S.Use_YN,
            S.Description,
            S.Modified_By,
            CONVERT(VARCHAR(19), S.Modified_DT, 120)    AS Modified_DT
      FROM  dbo.TB_WORK_SKILL S
      LEFT JOIN (
          SELECT Process_CD, MAX(Process_NM) AS Process_NM, Sequence_NO
          FROM dbo.TB_PROCESS
          GROUP BY Process_CD
      ) P ON P.Process_CD = S.Process_CD
      LEFT JOIN dbo.TB_COMM_CODE L ON L.Group_CD = 'LEV001' AND L.Code = S.Skill_Level_CD
     WHERE S.User_ID = LTRIM(RTRIM(@P_User_ID))
     ORDER BY P.Sequence_NO ASC;
END;
GO

-------------------------------------------------------------------------------
-- 작업자 공정별 자격 개별 수정 (USP_SET_WORK_SKILL)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_WORK_SKILL', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_WORK_SKILL;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_WORK_SKILL
    @P_Work_Skill_ID  VARCHAR(30),
    @P_Skill_Level_CD VARCHAR(10),
    @P_Certified_DT   VARCHAR(10),        -- '20261205' 또는 '2026-12-05'
    @P_Expired_DT     VARCHAR(10) = NULL, -- 미입력 시 NULL
    @P_Use_YN         CHAR(1)     = 'Y',
    @P_Description    VARCHAR(50) = NULL,
    @P_Worker_ID      VARCHAR(10) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SkillID VARCHAR(30) = LTRIM(RTRIM(@P_Work_Skill_ID));
    DECLARE @ActorID VARCHAR(10) = ISNULL(NULLIF(LTRIM(RTRIM(@P_Worker_ID)), ''), 'SYSTEM');
    DECLARE @CertStr VARCHAR(8)  = REPLACE(LTRIM(RTRIM(@P_Certified_DT)), '-', '');
    DECLARE @ExpStr  VARCHAR(8)  = NULLIF(REPLACE(LTRIM(RTRIM(ISNULL(@P_Expired_DT, ''))), '-', ''), '');

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.TB_WORK_SKILL WHERE Work_Skill_ID = @SkillID)
        BEGIN
            SELECT 'NG' AS RESULT, N'존재하지 않는 작업 자격 ID입니다.' AS Message;
            RETURN;
        END

        IF TRY_CAST(@CertStr AS DATETIME2(0)) IS NULL
        BEGIN
            SELECT 'NG' AS RESULT, N'자격 취득일 형식이 올바르지 않습니다. (YYYYMMDD)' AS Message;
            RETURN;
        END

        IF @ExpStr IS NOT NULL AND TRY_CAST(@ExpStr AS DATETIME2(0)) IS NULL
        BEGIN
            SELECT 'NG' AS RESULT, N'자격 만료일 형식이 올바르지 않습니다. (YYYYMMDD)' AS Message;
            RETURN;
        END

        IF @ExpStr IS NOT NULL AND CAST(@ExpStr AS DATETIME2(0)) < CAST(@CertStr AS DATETIME2(0))
        BEGIN
            SELECT 'NG' AS RESULT, N'자격 만료일은 취득일보다 빠를 수 없습니다.' AS Message;
            RETURN;
        END

        UPDATE dbo.TB_WORK_SKILL
           SET Skill_Level_CD = LTRIM(RTRIM(@P_Skill_Level_CD)),
               Certified_DT   = CAST(@CertStr AS DATETIME2(0)),
               Expired_DT     = CASE WHEN @ExpStr IS NULL THEN NULL ELSE CAST(@ExpStr AS DATETIME2(0)) END,
               Use_YN         = ISNULL(@P_Use_YN, 'Y'),
               Description    = NULLIF(LTRIM(RTRIM(@P_Description)), ''),
               Modified_By    = @ActorID,
               Modified_DT    = SYSUTCDATETIME()
         WHERE Work_Skill_ID = @SkillID;

        SELECT 'OK' AS RESULT, N'공정 자격 정보가 수정되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        SELECT 'NG' AS RESULT, ERROR_MESSAGE() AS Message;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 작업자 공정별 자격 일괄 등록 (USP_SET_WORK_SKILLS)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_WORK_SKILLS', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_WORK_SKILLS;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_WORK_SKILLS
    @P_User_ID              VARCHAR(10),
    @P_Checked_Processes    VARCHAR(MAX) = '',  -- 체크된 공정CD 목록 (예: '100:BEG,200:INT,300:BEG')
    @P_Login_ID             VARCHAR(10)  = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UserID    VARCHAR(10)  = LTRIM(RTRIM(@P_User_ID));
    DECLARE @ActorID   VARCHAR(10)  = ISNULL(NULLIF(LTRIM(RTRIM(@P_Login_ID)), ''), 'SYSTEM');
    DECLARE @RawStr    VARCHAR(MAX) = LTRIM(RTRIM(ISNULL(@P_Checked_Processes, '')));

    -- 체크된 (공정코드, 숙련도코드) 저장용 테이블 변수
    DECLARE @ParsedSkills TABLE (
        Process_CD     VARCHAR(10) PRIMARY KEY,
        Skill_Level_CD VARCHAR(10) NOT NULL
    );

    BEGIN TRY
        -- '100:BEG,200:INT' 문자열 파싱
        IF @RawStr <> ''
        BEGIN
            INSERT INTO @ParsedSkills (Process_CD, Skill_Level_CD)
            SELECT
                UPPER(LTRIM(RTRIM(
                    CASE WHEN CHARINDEX(':', Token) > 0
                         THEN LEFT(Token, CHARINDEX(':', Token) - 1)
                         ELSE Token
                    END
                ))) AS Process_CD,
                ISNULL(NULLIF(UPPER(LTRIM(RTRIM(
                    CASE WHEN CHARINDEX(':', Token) > 0
                         THEN SUBSTRING(Token, CHARINDEX(':', Token) + 1, 20)
                         ELSE ''
                    END
                ))), ''), 'BEG') AS Skill_Level_CD
            FROM (
                SELECT LTRIM(RTRIM(value)) AS Token
                FROM STRING_SPLIT(@RawStr, ',')
                WHERE LTRIM(RTRIM(value)) <> ''
            ) S;
        END

        -- 전체 활성 표준 공정 기준으로 보유(Y)/미보유(N) 및 숙련도 동기화
        ;WITH ActiveProcesses AS (
            SELECT DISTINCT LTRIM(RTRIM(Process_CD)) AS Process_CD
            FROM dbo.TB_PROCESS
            WHERE Use_YN = 'Y'
        )
        MERGE INTO dbo.TB_WORK_SKILL WITH (HOLDLOCK) AS T
        USING (
            SELECT
                @UserID AS User_ID,
                A.Process_CD,
                CASE WHEN P.Process_CD IS NOT NULL THEN 'Y' ELSE 'N' END AS Use_YN,
                ISNULL(P.Skill_Level_CD, 'BEG') AS Skill_Level_CD
            FROM ActiveProcesses A
            LEFT JOIN @ParsedSkills P
                ON P.Process_CD = A.Process_CD
        ) AS S
        ON (T.User_ID = S.User_ID AND T.Process_CD = S.Process_CD)
        WHEN MATCHED THEN
            UPDATE SET
                T.Use_YN         = S.Use_YN,
                T.Skill_Level_CD = CASE WHEN S.Use_YN = 'Y' THEN S.Skill_Level_CD ELSE T.Skill_Level_CD END,
                T.Modified_By    = @ActorID,
                T.Modified_DT    = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (
                Work_Skill_ID, User_ID, Process_CD, Skill_Level_CD,
                Certified_DT, Use_YN, Created_By, Created_DT
            )
            VALUES (
                LEFT(@UserID + '_' + S.Process_CD, 30),
                S.User_ID,
                S.Process_CD,
                S.Skill_Level_CD,
                SYSUTCDATETIME(),
                S.Use_YN,
                @ActorID,
                SYSUTCDATETIME()
            );

        SELECT 'OK' AS RESULT, N'공정별 작업 자격이 일괄 저장되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        SELECT 'NG' AS RESULT, ERROR_MESSAGE() AS Message;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 사용자 등록/수정 (USP_SET_USERS)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_USERS', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_USERS;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_USERS
    @P_User_ID              VARCHAR(10),
    @P_User_PWD             VARCHAR(20) = NULL,  -- 신규 미입력 시 '111111', 수정 미입력 시 기존 유지
    @P_Dept_CD              VARCHAR(30) = NULL,
    @P_Position_CD          VARCHAR(30) = NULL,
    @P_Permission_CD        VARCHAR(10),
    @P_User_NM              VARCHAR(30),
    @P_Use_YN               CHAR(1)     = 'Y',
    @P_Description          VARCHAR(50) = NULL,
    @P_Checked_Processes    VARCHAR(MAX) = '',  -- 체크된 공정CD 목록 (예: '100,200,300')
    @P_Login_ID             VARCHAR(10) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @TargetID  VARCHAR(10) = LTRIM(RTRIM(@P_User_ID));
    DECLARE @CleanPWD  VARCHAR(20) = NULLIF(LTRIM(RTRIM(@P_User_PWD)), '');
    DECLARE @ActorID   VARCHAR(10) = ISNULL(NULLIF(LTRIM(RTRIM(@P_Login_ID)), ''), 'SYSTEM');
    DECLARE @IsUpdate  BIT         = 0;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM dbo.TB_WORKER WITH (HOLDLOCK) WHERE User_ID = @TargetID)
            SET @IsUpdate = 1;

        -- 1) 작업자 마스터 MERGE
        MERGE INTO dbo.TB_WORKER WITH (HOLDLOCK) AS T
        USING (SELECT @TargetID AS User_ID) AS S
        ON (T.User_ID = S.User_ID)
        WHEN MATCHED THEN
            UPDATE SET
                T.User_PWD      = ISNULL(@CleanPWD, T.User_PWD),
                T.Dept_CD       = NULLIF(LTRIM(RTRIM(@P_Dept_CD)), ''),
                T.Position_CD   = NULLIF(LTRIM(RTRIM(@P_Position_CD)), ''),
                T.Permission_CD = LTRIM(RTRIM(@P_Permission_CD)),
                T.User_NM       = LTRIM(RTRIM(@P_User_NM)),
                T.Use_YN        = ISNULL(@P_Use_YN, 'Y'),
                T.Description   = NULLIF(LTRIM(RTRIM(@P_Description)), ''),
                T.Modified_By   = @ActorID,
                T.Modified_DT   = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (
                User_ID, User_PWD, Dept_CD, Position_CD, Permission_CD,
                User_NM, Use_YN, Created_By, Created_DT, Description
            )
            VALUES (
                @TargetID,
                ISNULL(@CleanPWD, '111111'),
                NULLIF(LTRIM(RTRIM(@P_Dept_CD)), ''),
                NULLIF(LTRIM(RTRIM(@P_Position_CD)), ''),
                LTRIM(RTRIM(@P_Permission_CD)),
                LTRIM(RTRIM(@P_User_NM)),
                ISNULL(@P_Use_YN, 'Y'),
                @ActorID,
                SYSUTCDATETIME(),
                NULLIF(LTRIM(RTRIM(@P_Description)), '')
            );

        -- 2) 체크된 공정 코드 테이블 변수화
        EXEC dbo.USP_SET_WORK_SKILLS
            @P_User_ID           = @TargetID,
            @P_Checked_Processes = @P_Checked_Processes,
            @P_Login_ID          = @ActorID;

        COMMIT TRANSACTION;

        IF @IsUpdate = 0
            SELECT 'OK' AS RESULT, N'작업자 및 전체 공정 자격이 등록되었습니다.' AS Message;
        ELSE
            SELECT 'OK' AS RESULT, N'작업자 및 공정 자격 정보가 수정되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 'NG' AS RESULT, ERROR_MESSAGE() AS Message;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 사용자 조회 (USP_GET_USERS)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_USERS', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_USERS;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_USERS
    @P_Search_Text VARCHAR(30) = NULL,
    @P_Use_YN      CHAR(1)     = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Keyword VARCHAR(30) = NULLIF(LTRIM(RTRIM(@P_Search_Text)), '');

    -- Result Set 1: 작업자 목록
    SELECT  W.User_ID,
            W.User_NM,
            W.Dept_CD,
            ISNULL(C_DEPT.Name, W.Dept_CD)         AS Dept_NM,
            W.Position_CD,
            ISNULL(C_POS.Name, W.Position_CD)      AS Position_NM,
            W.Permission_CD,
            ISNULL(C_PMT.Name, W.Permission_CD)    AS Permission_NM,
            W.Last_Login_DT,
            W.Use_YN,
            W.Description,
            W.Created_By,
            CONVERT(VARCHAR(19), W.Created_DT, 120) AS Created_DT
      FROM  dbo.TB_WORKER W
      LEFT JOIN dbo.TB_COMM_CODE C_DEPT ON C_DEPT.Group_CD = 'DPT001' AND C_DEPT.Code = W.Position_CD
      LEFT JOIN dbo.TB_COMM_CODE C_POS ON C_POS.Group_CD = 'PMS001' AND C_POS.Code = W.Position_CD
      LEFT JOIN dbo.TB_COMM_CODE C_PMT  ON C_PMT.Group_CD = 'PMT001' AND C_PMT.Code = W.Permission_CD
     WHERE (@P_Use_YN IS NULL OR @P_Use_YN = '' OR W.Use_YN = @P_Use_YN)
       AND (
           @Keyword IS NULL
           OR W.User_ID LIKE '%' + @Keyword + '%'
           OR W.User_NM LIKE '%' + @Keyword + '%'
           OR W.Dept_CD LIKE '%' + @Keyword + '%'
       )
     ORDER BY W.Use_YN DESC, W.User_ID ASC;

    ---- Result Set 2: 직급 코드 목록 (PMS001)
    --SELECT  Code AS code, Name AS name
    --  FROM  dbo.TB_COMM_CODE
    -- WHERE  Group_CD = 'PMS001' AND Use_YN = 'Y'
    -- ORDER BY Code ASC;

    ---- Result Set 3: 권한 코드 목록 (PMT001)
    --SELECT  Code AS code, Name AS name
    --  FROM  dbo.TB_COMM_CODE
    -- WHERE  Group_CD = 'PMT001' AND Use_YN = 'Y'
    -- ORDER BY Code ASC;
END;
GO

-------------------------------------------------------------------------------
-- 공정 마스터 기준정보 등록/수정 (USP_SET_PROCESS)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_PROCESS', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_PROCESS;
GO
CREATE PROCEDURE dbo.USP_SET_PROCESS
    @P_Process_ID       VARCHAR(10),
    @P_Process_CD       VARCHAR(20),
    @P_Process_Type_CD  VARCHAR(10),
    @P_Process_NM       VARCHAR(30),
    @P_Use_Table_NM     VARCHAR(50) = NULL,
    @P_Sequence_NO      INT,
    @P_Inspection_YN    CHAR(1),
    @P_STD_Cycle_Time   INT,
    @P_Description      VARCHAR(50) = NULL,
    @P_Use_YN           CHAR(1)     = 'Y',
    @P_Login_ID         VARCHAR(10) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SET @P_Use_Table_NM = COALESCE(
            NULLIF(LTRIM(RTRIM(@P_Use_Table_NM)), ''),
            CASE @P_Process_CD
                WHEN '100' THEN 'TB_RESISTANCE_TEST'
                WHEN '200' THEN 'TB_OIL_INJECTION'
                WHEN '300' THEN 'TB_THERMAL_STICKING'
                WHEN '330' THEN 'TB_MOLD_SOLDERING'
                WHEN '400' THEN 'TB_COIL_SOLDERING'
                WHEN '530' THEN 'TB_BALANCING'
                WHEN '800' THEN 'TB_SOLDER_AOI'
                WHEN '1100' THEN 'TB_EOL_TEST'
                WHEN '1200' THEN 'TB_NVH_TEST'
                WHEN '1300' THEN 'TB_PIN_BENT_TEST'
                WHEN '1500' THEN 'TB_PACKING'
                ELSE 'TB_PROCESS_EXECUTION'
            END
        );

        MERGE INTO dbo.TB_PROCESS WITH (HOLDLOCK) AS T
        USING (SELECT @P_Process_ID AS Process_ID) AS S
        ON (T.Process_ID = S.Process_ID)
        WHEN MATCHED THEN
            UPDATE SET 
                Process_CD      = @P_Process_CD,
                Process_Type_CD = @P_Process_Type_CD,
                Process_NM      = @P_Process_NM,
                Use_Table_NM    = @P_Use_Table_NM,
                Sequence_NO     = @P_Sequence_NO,
                Inspection_YN   = @P_Inspection_YN,
                STD_Cycle_Time  = @P_STD_Cycle_Time,
                Description     = @P_Description,
                Use_YN          = @P_Use_YN,
                Modified_By     = @P_Login_ID,
                Modified_DT     = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (Process_ID, Process_CD, Process_Type_CD, Process_NM, Use_Table_NM, Sequence_NO, Inspection_YN, STD_Cycle_Time, Description, Use_YN, Created_By, Created_DT)
            VALUES (@P_Process_ID, @P_Process_CD, @P_Process_Type_CD, @P_Process_NM, @P_Use_Table_NM, @P_Sequence_NO, @P_Inspection_YN, @P_STD_Cycle_Time, @P_Description, @P_Use_YN, @P_Login_ID, SYSUTCDATETIME());
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 공정 마스터 조회 (USP_GET_PROCESS)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_PROCESS', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_PROCESS;
GO
CREATE PROCEDURE dbo.USP_GET_PROCESS
    @P_Process_ID   VARCHAR(10) = NULL,
    @P_Process_CD   VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT  Process_ID, Process_CD, Process_Type_CD, Process_NM, Use_Table_NM, Sequence_NO, Inspection_YN, STD_Cycle_Time, Use_YN, Description
          FROM  dbo.TB_PROCESS
         WHERE  (Process_ID = @P_Process_ID OR @P_Process_ID IS NULL)
           AND  (Process_CD = @P_Process_CD OR @P_Process_CD IS NULL)
         ORDER BY Sequence_NO ASC;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 설비 마스터 등록/수정 (USP_SET_EQUIPMENT)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_EQUIPMENT', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_EQUIPMENT;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_EQUIPMENT
    @P_Equipment_ID      VARCHAR(20),
    @P_Equipment_CD      VARCHAR(20),
    @P_Equipment_NM      VARCHAR(20),
    @P_Line_NO           VARCHAR(10),
    @P_Process_CD        VARCHAR(20),
    @P_Status_CD         VARCHAR(50),
    @P_Use_YN            CHAR(1),
    @P_Description       VARCHAR(50),
    @P_Login_ID          VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF NOT EXISTS (
            SELECT 1
              FROM dbo.TB_PROCESS
             WHERE Process_CD = @P_Process_CD
               AND Use_YN = 'Y'
        )
        BEGIN
            SELECT 'NG' AS RESULT, N'사용 가능한 매핑 공정이 없습니다.' AS ERR_MSG;
            RETURN;
        END

        MERGE INTO dbo.TB_EQUIPMENT WITH (HOLDLOCK) AS T
        USING (SELECT @P_Equipment_ID AS Equipment_ID) AS S
        ON (T.Equipment_ID = S.Equipment_ID)
        WHEN MATCHED THEN
            UPDATE SET 
                Equipment_CD      = @P_Equipment_CD,
                Equipment_NM      = @P_Equipment_NM,
                Equipment_Type_CD = 'EQP',
                Line_ID           = @P_Line_NO,
                Process_CD        = @P_Process_CD,
                Status_CD         = @P_Status_CD,
                Description       = @P_Description,
                Use_YN            = @P_Use_YN,
                Modified_By       = @P_Login_ID,
                Modified_DT       = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (
                Equipment_ID, Equipment_CD, Equipment_NM, Equipment_Type_CD,
                Line_ID, Process_CD, Status_CD, Description, Use_YN,
                Created_By, Created_DT
            )
            VALUES (
                @P_Equipment_ID, @P_Equipment_CD, @P_Equipment_NM, 'EQP',
                @P_Line_NO, @P_Process_CD, @P_Status_CD, @P_Description,
                @P_Use_YN, @P_Login_ID, SYSUTCDATETIME()
            );

        SELECT 'OK' AS RESULT, N'설비 정보가 저장되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 설비 마스터 조회 (USP_GET_EQUIPMENT)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_EQUIPMENT', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_EQUIPMENT;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_EQUIPMENT
    @P_Line_NO VARCHAR(10) = '',
    @P_Use_YN  CHAR(1)     = ''
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT  Equipment_ID, Equipment_CD, Equipment_NM, Equipment_Type_CD,
                Line_ID AS Line_NO, Process_CD, Station_NO, Serial_NO,
                Maker_NM, Model_NM, Purchase_DT, Status_CD, Use_YN, Description
          FROM  dbo.TB_EQUIPMENT
         WHERE  (ISNULL(@P_Line_NO, '') = '' OR Line_ID = @P_Line_NO)
           AND  (ISNULL(@P_Use_YN, '') = '' OR Use_YN = @P_Use_YN)
        ORDER BY Line_ID ASC, Equipment_ID
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 작업지시 등록 (USP_SET_WORK_ORDER)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_WORK_ORDER', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_WORK_ORDER;
GO
CREATE PROCEDURE dbo.USP_SET_WORK_ORDER
    @P_WO_NO            VARCHAR(20) = '',
    @P_Model_CD         VARCHAR(20),
    @P_Plan_QTY         INT,
    @P_Start_Plan_DT    DATETIME2(0),
    @P_End_Plan_DT      DATETIME2(0),
    @P_Source_Type_CD   VARCHAR(10) = 'MANUAL',
    @P_Ext_Order_NO     VARCHAR(20) = NULL,
    @P_Approve_DT       DATETIME2(0) = NULL,
    @P_Release_DT       DATETIME2(0) = NULL,
    @P_Status_CD        VARCHAR(10)  = NULL,
    @P_Good_QTY         INT          = NULL,
    @P_Defect_QTY       INT          = NULL,
    @P_Completion_QTY   INT          = NULL,
    @P_Description      VARCHAR(50)  = NULL,
    @P_Use_YN           CHAR(1)      = 'Y',
    @P_Login_ID         VARCHAR(20)  = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        -- 작업지시번호가 NULL이거나 공백인 경우, 신규 작업지시번호를 자동으로 생성
        DECLARE @Target_WO_NO VARCHAR(30) = NULLIF(LTRIM(RTRIM(@P_WO_NO)), '');

        IF @Target_WO_NO IS NOT NULL
        BEGIN
            -- 등록(REG), 확정(CFM), 생산중(PRD), 완료(CC), 취소(CN)
            IF EXISTS (SELECT 1 FROM dbo.TB_WORK_ORDER WHERE WO_NO = @Target_WO_NO AND Status_CD <> 'REG')
                THROW 51001, N'등록(REG) 상태의 작업지시만 수정할 수 있습니다.', 1;
        END
        ELSE
        BEGIN
            -- 신규 작업지시번호 자동 채번: WO-YYYYMMDD-0001
            --DECLARE @DatePrefix VARCHAR(15) = 'WO-' + CONVERT(VARCHAR(6), @P_Start_Plan_DT, 12) + '-';
            DECLARE @DatePrefix VARCHAR(15) = 'WO-' + LEFT(REPLACE(@P_Start_Plan_DT, '-', ''), 8) + '-';
            DECLARE @NextSeq INT;

            SELECT  @NextSeq = ISNULL(MAX(CAST(RIGHT(WO_NO, 4) AS INT)), 0) + 1
              FROM  dbo.TB_WORK_ORDER WITH (UPDLOCK, HOLDLOCK)
             WHERE  WO_NO LIKE @DatePrefix + '%';

            SET @Target_WO_NO = @DatePrefix + RIGHT('0000' + CAST(@NextSeq AS VARCHAR(4)), 4);
            PRINT @Target_WO_NO;
        END

        PRINT @Target_WO_NO;

        MERGE INTO dbo.TB_WORK_ORDER WITH (HOLDLOCK) AS T
        USING (SELECT @Target_WO_NO AS WO_NO) AS S
        ON (T.WO_NO = S.WO_NO)
        WHEN MATCHED THEN
            UPDATE SET 
                Model_CD        = @P_Model_CD,
                Source_Type_CD  = @P_Source_Type_CD,
                Ext_Order_NO    = ISNULL(@P_Ext_Order_NO, ''),
                Plan_QTY        = @P_Plan_QTY,
                Start_Plan_DT   = @P_Start_Plan_DT,
                End_Plan_DT     = @P_End_Plan_DT,
                Approve_DT      = @P_Approve_DT,
                Release_DT      = @P_Release_DT,
                Status_CD       = ISNULL(NULLIF(@P_Status_CD, ''), T.Status_CD),
                Good_QTY        = ISNULL(@P_Good_QTY, T.Good_QTY),
                Defect_QTY      = ISNULL(@P_Defect_QTY, T.Defect_QTY),
                Completion_QTY  = ISNULL(@P_Completion_QTY, T.Completion_QTY),
                Description     = @P_Description,
                Use_YN          = @P_Use_YN,
                Modified_By     = @P_Login_ID,
                Modified_DT     = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (WO_NO, Model_CD, Source_Type_CD, Ext_Order_NO, Plan_QTY, Start_Plan_DT, End_Plan_DT, Approve_DT, Release_DT, Status_CD, Good_QTY, Defect_QTY, Completion_QTY, Description, Use_YN, Created_By, Created_DT)
            VALUES (@Target_WO_NO, @P_Model_CD, @P_Source_Type_CD, ISNULL(@P_Ext_Order_NO, ''), @P_Plan_QTY, @P_Start_Plan_DT, @P_End_Plan_DT, NULL, NULL, 'REG', 0, 0, 0, @P_Description, @P_Use_YN, @P_Login_ID, SYSUTCDATETIME());
    
        COMMIT TRANSACTION;

        SELECT 'OK' AS RESULT, @Target_WO_NO AS WO_NO, N'' AS MESSAGE;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 작업지시 조회 (USP_GET_WORK_ORDER)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_WORK_ORDER', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_WORK_ORDER;
GO
CREATE PROCEDURE dbo.USP_GET_WORK_ORDER
    @P_Start_DT   VARCHAR(10) = '',
    @P_End_DT     VARCHAR(10) = '',
    @P_Status_CD    VARCHAR(20) = '',
    @P_Keyword      VARCHAR(50) = ''
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT  W.WO_NO, W.Model_CD, M.Model_NM,
                W.Source_Type_CD, ISNULL(C_REG.Name, W.Source_Type_CD) AS Source_Type_NM,
                W.Ext_Order_NO, W.Plan_QTY,
                CONVERT(VARCHAR(19), W.Start_Plan_DT, 120) AS Start_Plan_DT,
                CONVERT(VARCHAR(19), W.End_Plan_DT, 120) AS End_Plan_DT,
                CONVERT(VARCHAR(19), W.Release_DT, 120) AS Release_DT,
                W.Status_CD, ISNULL(C_STA.Name, W.Status_CD) AS Status_NM,
                ISNULL(W.Good_QTY, 0) AS Good_QTY,
                ISNULL(W.Defect_QTY, 0) AS Defect_QTY,
                ISNULL(W.Completion_QTY, 0) AS Completion_QTY,
                W.Use_YN, W.Description,
                (SELECT COUNT(*) FROM dbo.TB_LOT_MASTER L WHERE L.WO_NO = W.WO_NO) AS Created_Lot_Cnt
          FROM  dbo.TB_WORK_ORDER W
          LEFT JOIN dbo.TB_MODEL M ON W.Model_CD = M.Model_CD
          LEFT JOIN dbo.TB_COMM_CODE C_REG ON C_REG.Group_CD = 'REG001' AND C_REG.Code = W.Source_Type_CD
          LEFT JOIN dbo.TB_COMM_CODE C_STA ON C_STA.Group_CD = 'STA001' AND C_STA.Code = W.Status_CD
         WHERE  (@P_Start_DT = '' OR CONVERT(VARCHAR(10), W.Start_Plan_DT, 120) >= @P_Start_DT)
           AND  (@P_End_DT = '' OR CONVERT(VARCHAR(10), W.End_Plan_DT, 120) <= @P_End_DT)
           AND  (@P_Status_CD = '' OR W.Status_CD  = @P_Status_CD)
           AND  (@P_Keyword = '' OR W.WO_NO LIKE '%' + @P_Keyword + '%' OR W.Model_CD LIKE '%' + @P_Keyword + '%')
        ORDER BY W.Start_Plan_DT DESC, W.WO_NO DESC;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 작업지시별 LOT 목록 조회 (USP_GET_WORK_ORDER_LOTS)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_WORK_ORDER_LOTS', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_WORK_ORDER_LOTS;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_WORK_ORDER_LOTS
    @P_WO_NO VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  L.Lot_NO, L.WO_NO, L.Plan_QTY,
            CONVERT(VARCHAR(19), L.Start_DT, 120) AS Start_DT, CONVERT(VARCHAR(19), L.End_DT, 120) AS End_DT,
            ISNULL(L.Good_QTY, 0) AS Good_QTY, ISNULL(L.Defect_QTY, 0) AS Defect_QTY, ISNULL(L.Completion_QTY, 0) AS Completion_QTY,
            L.Status_CD, ISNULL(C.Name, L.Status_CD) AS Status_NM, L.Use_YN, CONVERT(VARCHAR(19), L.Created_DT, 120) AS Created_DT
      FROM  dbo.TB_LOT_MASTER L
      LEFT  JOIN dbo.TB_COMM_CODE C ON C.Group_CD = 'STA003' AND C.Code = L.Status_CD
     WHERE  L.WO_NO = @P_WO_NO
    ORDER BY L.Lot_NO ASC;
END;
GO

-------------------------------------------------------------------------------
-- 작업지시 승인 (USP_APPROVE_WORK_ORDER)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_APPROVE_WORK_ORDER', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_APPROVE_WORK_ORDER;
GO
CREATE OR ALTER PROCEDURE dbo.USP_APPROVE_WORK_ORDER
    @P_WO_NO        VARCHAR(20),
    @P_Action_YN    CHAR(1),    -- 확인(Y), 취소(N)
    @P_Login_ID     VARCHAR(10) = 'SYSTEM',
    @P_Lot_Size     INT         = 0
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        DECLARE @Model_CD       VARCHAR(20),
                @Plan_QTY       INT,
                @Start_Plan_DT  DATETIME2(0),
                @End_Plan_DT    DATETIME2(0),
                @Status_CD      VARCHAR(10),
                @Route_ID       VARCHAR(20),
                @First_Proc     VARCHAR(20);
        DECLARE @CurrentDT      DATETIME2(0) = SYSUTCDATETIME();

        -- 1. 작업지시 유효성 및 상태('REG') 확인
        SELECT  @Model_CD      = Model_CD,
                @Plan_QTY      = Plan_QTY,
                @Start_Plan_DT = Start_Plan_DT,
                @End_Plan_DT   = End_Plan_DT,
                @Status_CD     = Status_CD
          FROM  dbo.TB_WORK_ORDER WITH (UPDLOCK, HOLDLOCK)
         WHERE  WO_NO = @P_WO_NO;

         PRINT @Status_CD

        IF @Status_CD IS NULL
            THROW 51002, N'존재하지 않는 작업지시 번호입니다.', 1;

        -- 등록(REG), 확정(CFM), 생산중(PRD), 완료(CC), 취소(CN)
        IF @Status_CD = 'REG'
        BEGIN
            SET @Status_CD = CASE WHEN @P_Action_YN = 'Y' THEN 'CFM' ELSE 'CN' END;
            UPDATE dbo.TB_WORK_ORDER
               SET Status_CD   = @Status_CD,
                   Approve_DT  = @CurrentDT,
                   Modified_By = @P_Login_ID,
                   Modified_DT = @CurrentDT
             WHERE WO_NO = @P_WO_NO;
        END
        ELSE IF @Status_CD = 'CFM'
        BEGIN
            IF @P_Action_YN = 'N'
                THROW 51003, N'확정(CFM) 상태의 작업지시는 취소(CN)만 할 수 있습니다.', 1;

            SET @Status_CD = 'CN';
            UPDATE dbo.TB_WORK_ORDER
               SET Status_CD   = @Status_CD,
                   Approve_DT  = @CurrentDT,
                   Modified_By = @P_Login_ID,
                   Modified_DT = @CurrentDT
             WHERE WO_NO = @P_WO_NO
               AND @P_Action_YN = 'N';
        END
        ELSE IF @Status_CD = 'PRD'
        BEGIN
            IF @P_Action_YN = 'N'
                THROW 51003, N'생상중(PRD) 상태의 작업지시는 취소(CN)할 수 없습니다.', 1;

            SET @Status_CD = 'CC';
            UPDATE dbo.TB_WORK_ORDER
               SET Status_CD   = @Status_CD,
                   Approve_DT  = @CurrentDT,
                   Modified_By = @P_Login_ID,
                   Modified_DT = @CurrentDT
             WHERE WO_NO = @P_WO_NO
               AND @P_Action_YN = 'Y';
            -- TODO : 완료에 따른 LOT MASTER, PRODUCT MASTER 테이블의 양품/불량/완료일 등 처리
        END

        -- 2. 모델에 매핑된 활성 라우팅 및 첫 번째 공정(Process_ID) 조회
        SELECT  TOP 1 @Route_ID = Route_ID
          FROM  dbo.TB_PROCESS_ROUTE
         WHERE  Model_CD = @Model_CD
           AND  Use_YN = 'Y'
           AND  @CurrentDT >= Effective_From_DT
           AND  (Effective_To_DT IS NULL OR @CurrentDT <= Effective_To_DT)
         ORDER BY Effective_From_DT DESC;

        IF @Route_ID IS NULL
            THROW 51004, N'해당 모델에 유효한 활성 라우팅 정보가 없습니다.', 1;

        SELECT  TOP 1 @First_Proc = Process_CD
          FROM  dbo.TB_PROCESS_ROUTE_DETAIL
         WHERE  Route_ID = @Route_ID AND Use_YN = 'Y'
         ORDER BY Sequence_NO ASC;

        IF @First_Proc IS NULL
            THROW 51005, N'해당 라우팅에 등록된 활성 공정 상세 정보가 없습니다.', 1;

        -- 3. LOT 분할 수량 계산 및 16자리 자동 채번 (LOT-YYYYMMDD-0001 = 16자리)
        DECLARE @Unit_Size   INT = CASE WHEN ISNULL(@P_Lot_Size, 0) <= 0 THEN @Plan_QTY ELSE @P_Lot_Size END;
        DECLARE @Remain_Qty  INT = @Plan_QTY;
        DECLARE @Current_Qty INT;
        --DECLARE @LotPrefix   VARCHAR(7) = 'LOT' + CONVERT(VARCHAR(8), SYSUTCDATETIME(), 12);
        DECLARE @LotPrefix   VARCHAR(20) = 'LOT-' + LEFT(REPLACE(SYSUTCDATETIME(), '-', ''), 8) + '-';
        DECLARE @NextLotSeq  INT;
        DECLARE @New_Lot_NO  VARCHAR(20);

        SELECT @NextLotSeq = ISNULL(MAX(CAST(RIGHT(Lot_NO, 4) AS INT)), 0) + 1
          FROM dbo.TB_LOT_MASTER WITH (UPDLOCK, HOLDLOCK)
         WHERE Lot_NO LIKE @LotPrefix + '%';

        -- LOT 생성수 = 계획량(Plan_QTY) / LOT 단위 수량(Lot_Size)
        WHILE @Remain_Qty > 0
        BEGIN
            SET @NextLotSeq = @NextLotSeq + 1;
            SET @Current_Qty = CASE WHEN @Remain_Qty >= @Unit_Size THEN @Unit_Size ELSE @Remain_Qty END;
            SET @New_Lot_NO = @LotPrefix + RIGHT('0000' + CAST(@NextLotSeq AS VARCHAR(4)), 4);

            INSERT INTO dbo.TB_LOT_MASTER (
                Lot_NO, WO_NO, Plan_QTY,
                Start_DT, End_DT, Good_QTY, Defect_QTY, Completion_QTY,
                Status_CD, Use_YN, Created_By, Created_DT
            ) VALUES (
                @New_Lot_NO, @P_WO_NO, @Current_Qty,
                @Start_Plan_DT, @End_Plan_DT, 0, 0, 0,
                'REG', 'Y', @P_Login_ID, SYSUTCDATETIME()
            );

            SET @Remain_Qty = @Remain_Qty - @Current_Qty;
        END

        -- 4. 작업지시 상태를 'CFM'(확정)으로 업데이트
        --UPDATE dbo.TB_WORK_ORDER
        --SET Status_CD   = 'CFM',
        --    Release_DT  = SYSUTCDATETIME(),
        --    Modified_By = @P_Login_ID,
        --    Modified_DT = SYSUTCDATETIME()
        --WHERE WO_NO = @P_WO_NO;

        COMMIT TRANSACTION;

        -- 5. 생성된 LOT 목록 즉시 반환
        EXEC dbo.USP_GET_WORK_ORDER_LOTS @P_WO_NO = @P_WO_NO;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 작업지시 생산 개시 (USP_RELEASE_WORK_ORDER)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_RELEASE_WORK_ORDER', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_RELEASE_WORK_ORDER;
GO
CREATE OR ALTER PROCEDURE dbo.USP_RELEASE_WORK_ORDER
    @P_WO_NO    VARCHAR(20),
    @P_Login_ID VARCHAR(10) = 'SYSTEM'
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Status_CD VARCHAR(10);
        DECLARE @Current_DT DATETIME2(0) = SYSUTCDATETIME();

        SELECT @Status_CD = Status_CD
          FROM dbo.TB_WORK_ORDER WITH (UPDLOCK, HOLDLOCK)
         WHERE WO_NO = @P_WO_NO;

        IF @Status_CD IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, N'존재하지 않는 작업지시 번호입니다.' AS ERR_MSG;
            RETURN;
        END

        IF @Status_CD <> 'CFM'
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, N'확정(CFM) 상태의 작업지시만 생산을 시작할 수 있습니다.' AS ERR_MSG;
            RETURN;
        END

        IF NOT EXISTS (
            SELECT 1
              FROM dbo.TB_LOT_MASTER WITH (UPDLOCK, HOLDLOCK)
             WHERE WO_NO = @P_WO_NO
               AND Use_YN = 'Y'
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, N'생산 개시할 활성 LOT이 없습니다.' AS ERR_MSG;
            RETURN;
        END

        UPDATE dbo.TB_WORK_ORDER
           SET Status_CD = 'PRD',
               Release_DT = @Current_DT,
               Modified_By = @P_Login_ID,
               Modified_DT = @Current_DT
         WHERE WO_NO = @P_WO_NO
           AND Status_CD = 'CFM';

        UPDATE dbo.TB_LOT_MASTER
           SET Status_CD = 'PRD',
               Modified_By = @P_Login_ID,
               Modified_DT = @Current_DT
         WHERE WO_NO = @P_WO_NO
           AND Use_YN = 'Y'
           AND Status_CD = 'REG';

        COMMIT TRANSACTION;
        SELECT 'OK' AS RESULT, @P_WO_NO AS WO_NO, 'PRD' AS Status_CD;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 생산품 마스터 (재공/WIP) 등록 (USP_SET_PRODUCT_MASTER)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_PRODUCT_MASTER', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_PRODUCT_MASTER;
GO
CREATE PROCEDURE dbo.USP_SET_PRODUCT_MASTER
    @JsonInput VARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
        BEGIN
            RAISERROR(N'잘못된 JSON 형식입니다. 올바른 데이터를 전달해주세요.', 16, 1);
            RETURN;
        END;

        DECLARE @P_User_ID          VARCHAR(20) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_WO_NO            VARCHAR(20) = JSON_VALUE(@JsonInput, '$.WO_NO');
        DECLARE @P_Lot_NO           VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Lot_NO');
        DECLARE @P_Process_ID       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_State    VARCHAR(5)  = JSON_VALUE(@JsonInput, '$.Process_State');
        DECLARE @P_Result_CD        VARCHAR(5)  = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(5)  = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_PRODUCT_MASTER WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET 
                WO_NO            = ISNULL(@P_WO_NO, WO_NO),
                Lot_NO           = ISNULL(@P_Lot_NO, Lot_NO),
                Process_ID       = ISNULL(@P_Process_ID, Process_ID),
                Inspection_ID    = ISNULL(@P_Inspection_ID, Inspection_ID),
                Result_CD        = ISNULL(@P_Result_CD, Result_CD),
                Error_CD         = ISNULL(@P_Error_CD, Error_CD),
                Stator_Barcode   = ISNULL(@P_Stator_Barcode, Stator_Barcode),
                PCB_Barcode      = ISNULL(@P_PCB_Barcode, PCB_Barcode),
                Product_Label    = ISNULL(@P_Product_Label, Product_Label),
                Housing_SN       = ISNULL(@P_Housing_SN, Housing_SN),
                Impeller_SN      = ISNULL(@P_Impeller_SN, Impeller_SN),
                --Process_State    = @P_Process_State,
                Modified_By      = @P_User_ID,
                Modified_DT      = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (Product_ID, WO_NO, Lot_NO, Process_ID, Inspection_ID, Result_CD, Error_CD, Stator_Barcode, PCB_Barcode, Product_Label, Housing_SN, Impeller_SN, Process_State, Use_YN, Created_By, Created_DT)
            VALUES (@P_Product_ID, @P_WO_NO, @P_Lot_NO, @P_Process_ID, @P_Inspection_ID, @P_Result_CD, @P_Error_CD, @P_Stator_Barcode, @P_PCB_Barcode, @P_Product_Label, @P_Housing_SN, @P_Impeller_SN, @P_Process_State, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 생산품 마스터 (재공/WIP) 조회 (USP_GET_PRODUCT_MASTER)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_PRODUCT_MASTER', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_PRODUCT_MASTER;
GO
CREATE PROCEDURE dbo.USP_GET_PRODUCT_MASTER
    @P_Product_ID       VARCHAR(20) = NULL,
    @P_Inspection_ID    VARCHAR(20) = NULL,
    @P_WO_NO            VARCHAR(20) = NULL,
    @P_Lot_NO           VARCHAR(10) = NULL,
    @P_Process_State    VARCHAR(5)  = NULL,
    @P_Result_CD        VARCHAR(5)  = NULL,
    @P_Error_CD         VARCHAR(5)  = NULL,
    @P_Stator_Barcode   VARCHAR(30) = NULL,
    @P_PCB_Barcode      VARCHAR(30) = NULL,
    @P_Product_Label    VARCHAR(30) = NULL,
    @P_Housing_SN       VARCHAR(30) = NULL,
    @P_Impeller_SN      VARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Sql NVARCHAR(MAX);
    DECLARE @WhereClause NVARCHAR(MAX) = N'';
    DECLARE @ParamList NVARCHAR(MAX);
    BEGIN TRY
        SET @Sql = N'SELECT Product_ID, WO_NO, Lot_NO, Process_ID, Inspection_ID, 
                            Result_CD, Error_CD, Stator_Barcode, PCB_Barcode, Product_Label, 
                            Housing_SN, Impeller_SN, Process_State, Use_YN, Description
                       FROM dbo.TB_PRODUCT_MASTER';
        IF @P_Product_ID IS NOT NULL
            SET @WhereClause += N' AND Product_ID = @P_Product_ID';
        IF @P_WO_NO IS NOT NULL
            SET @WhereClause += N' AND WO_NO = @P_WO_NO';
        IF @P_Lot_NO IS NOT NULL
            SET @WhereClause += N' AND Lot_NO = @P_Lot_NO';
        IF @P_Inspection_ID IS NOT NULL
            SET @WhereClause += N' AND Inspection_ID = @P_Inspection_ID';
        IF @P_Result_CD IS NOT NULL
            SET @WhereClause += N' AND Result_CD = @P_Result_CD';
        IF @P_Error_CD IS NOT NULL
            SET @WhereClause += N' AND Error_CD = @P_Error_CD';
        IF @P_Stator_Barcode IS NOT NULL
            SET @WhereClause += N' AND Stator_Barcode = @P_Stator_Barcode';
        IF @P_PCB_Barcode IS NOT NULL
            SET @WhereClause += N' AND PCB_Barcode = @P_PCB_Barcode';
        IF @P_Product_Label IS NOT NULL
            SET @WhereClause += N' AND Product_Label = @P_Product_Label';
        IF @P_Housing_SN IS NOT NULL
            SET @WhereClause += N' AND Housing_SN = @P_Housing_SN';
        IF @P_Impeller_SN IS NOT NULL
            SET @WhereClause += N' AND Impeller_SN = @P_Impeller_SN';

        -- 조건이 하나라도 있으면 WHERE 절 결합
        IF LEN(@WhereClause) > 0
            SET @Sql += N' WHERE 1 = 1' + @WhereClause;

        -- 파라미터 정의
        SET @ParamList = N'@P_Product_ID VARCHAR(20), @P_WO_NO VARCHAR(20), @P_Lot_NO VARCHAR(10), @P_Inspection_ID VARCHAR(20), 
                            @P_Result_CD VARCHAR(5), @P_Error_CD VARCHAR(5), @P_Stator_Barcode VARCHAR(30), @P_PCB_Barcode VARCHAR(30), 
                            @P_Product_Label VARCHAR(30), @P_Housing_SN VARCHAR(30), @P_Impeller_SN VARCHAR(30)';

        -- 동적 SQL 실행
    EXEC sp_executesql @Sql, @ParamList,
        @P_Product_ID, @P_WO_NO, @P_Lot_NO, @P_Inspection_ID, @P_Result_CD, @P_Error_CD,
        @P_Stator_Barcode, @P_PCB_Barcode, @P_Product_Label, @P_Housing_SN, @P_Impeller_SN;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 공정 실적 수신/저장 (USP_SET_PROCESS_EXECUTION)
-------------------------------------------------------------------------------
--IF OBJECT_ID('dbo.USP_SET_PROCESS_EXECUTION', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_PROCESS_EXECUTION;
--GO
--CREATE PROCEDURE dbo.USP_SET_PROCESS_EXECUTION
--    @P_Execution_ID      VARCHAR(20),
--    @P_Prev_Execution_ID VARCHAR(20) = '0',
--    @P_Inspection_ID     VARCHAR(20),
--    @P_Product_ID        VARCHAR(20),
--    @P_WO_NO             VARCHAR(20),
--    @P_Lot_NO            VARCHAR(10),
--    @P_Process_ID        VARCHAR(30),
--    @P_Equipment_ID      VARCHAR(10),
--    @P_Worker_ID         VARCHAR(10),
--    @P_NCount            VARCHAR(10) = '1',
--    @P_Start_DT          VARCHAR(10),
--    @P_End_DT            VARCHAR(10) = NULL,
--    @P_PCheck            VARCHAR(5)  = NULL,
--    @P_Result_CD         VARCHAR(5)  = NULL,
--    @P_Error_CD          VARCHAR(5)  = NULL,
--    @P_Use_YN            CHAR(1)     = 'Y',
--    @P_User_ID           VARCHAR(10) = 'SYSTEM'
--AS
--BEGIN
--    SET NOCOUNT ON;
--    BEGIN TRY
--        MERGE INTO dbo.TB_PROCESS_EXECUTION WITH (HOLDLOCK) AS T
--        USING (SELECT @P_Execution_ID AS Execution_ID) AS S
--        ON (T.Execution_ID = S.Execution_ID)
--        WHEN MATCHED THEN
--            UPDATE SET 
--                Prev_Execution_ID = @P_Prev_Execution_ID,
--                Inspection_ID     = @P_Inspection_ID,
--                Product_ID        = @P_Product_ID,
--                WO_NO             = @P_WO_NO,
--                Lot_NO            = @P_Lot_NO,
--                Process_ID        = @P_Process_ID,
--                Equipment_ID      = @P_Equipment_ID,
--                Worker_ID         = @P_Worker_ID,
--                NCount            = @P_NCount,
--                Start_DT          = @P_Start_DT,
--                End_DT            = @P_End_DT,
--                PCheck            = @P_PCheck,
--                Result_CD         = @P_Result_CD,
--                Error_CD          = @P_Error_CD,
--                Use_YN            = @P_Use_YN,
--                Modified_By       = @P_User_ID,
--                Modified_DT       = SYSUTCDATETIME()
--        WHEN NOT MATCHED THEN
--            INSERT (Execution_ID, Prev_Execution_ID, Inspection_ID, Product_ID, WO_NO, Lot_NO, Process_ID, Equipment_ID, Worker_ID, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
--            VALUES (@P_Execution_ID, @P_Prev_Execution_ID, @P_Inspection_ID, @P_Product_ID, @P_WO_NO, @P_Lot_NO, @P_Process_ID, @P_Equipment_ID, @P_Worker_ID, @P_NCount, @P_Start_DT, @P_End_DT, @P_PCheck, @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());
--    END TRY
--    BEGIN CATCH
--        THROW;
--    END CATCH
--END;
--GO

-------------------------------------------------------------------------------
-- 공정라우터 등록/수정 (USP_SET_PROCESS_ROUTE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_PROCESS_ROUTE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_PROCESS_ROUTE;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_PROCESS_ROUTE
    @P_Route_ID             VARCHAR(20),
    @P_Route_NM             VARCHAR(20),
    @P_Model_CD             VARCHAR(20),
    @P_Use_YN               CHAR(1),
    @P_Description          VARCHAR(50),
    @P_User_ID              VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Revision_CD VARCHAR(10);
        DECLARE @Effective_From_DT DATETIME2(0);
        DECLARE @Effective_To_DT DATETIME2(0);

        SELECT TOP (1)
               @Revision_CD = Model_Revision,
               @Effective_From_DT = Effective_From_DT,
               @Effective_To_DT = Effective_To_DT
          FROM dbo.TB_MODEL WITH (HOLDLOCK)
         WHERE Model_CD = @P_Model_CD
           AND Use_YN = 'Y'
         ORDER BY Effective_From_DT DESC;

        IF @Revision_CD IS NULL OR @Effective_From_DT IS NULL
        BEGIN
            SELECT 'NG' AS RESULT, N'사용 중인 모델 또는 적용 기간이 없습니다.' AS ERR_MSG;
            RETURN;
        END

        IF @P_Use_YN NOT IN ('Y', 'N')
        BEGIN
            SELECT 'NG' AS RESULT, N'사용 여부 값이 유효하지 않습니다.' AS ERR_MSG;
            RETURN;
        END

        MERGE INTO dbo.TB_PROCESS_ROUTE WITH (HOLDLOCK) AS T
        USING (SELECT @P_Route_ID AS Route_ID) AS S
        ON (T.Route_ID = S.Route_ID)
        WHEN MATCHED THEN
            UPDATE SET 
                Route_ID            = @P_Route_ID,
                Route_NM            = @P_Route_NM,
                Model_CD            = @P_Model_CD,
                Revision_CD         = @Revision_CD,
                Effective_From_DT   = @Effective_From_DT,
                Effective_To_DT     = @Effective_To_DT,
                Description         = @P_Description,
                Use_YN              = @P_Use_YN,
                Modified_By         = @P_User_ID,
                Modified_DT         = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (Route_ID, Route_NM, Model_CD, Revision_CD, Effective_From_DT, Effective_To_DT, Status_CD, Description, Use_YN, Created_By, Created_DT)
            VALUES (@P_Route_ID, @P_Route_NM, @P_Model_CD, @Revision_CD, @Effective_From_DT, @Effective_To_DT, 'APP', @P_Description, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        SELECT 'OK' AS RESULT, N'라우팅 마스터가 저장되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 공정라우터 조회 (USP_GET_PROCESS_ROUTE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_PROCESS_ROUTE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_PROCESS_ROUTE;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_PROCESS_ROUTE
    @P_Keyword              VARCHAR(50),
    @P_Use_YN               CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Keyword VARCHAR(50) = NULLIF(LTRIM(RTRIM(@P_Keyword)), '');

        SELECT Route_ID, Route_NM, Model_CD, Revision_CD, Effective_From_DT, Effective_To_DT, Use_YN, Description
        FROM dbo.TB_PROCESS_ROUTE
        WHERE (
            @Keyword IS NULL
            OR Route_ID LIKE '%' + @Keyword + '%'
            OR Route_NM LIKE '%' + @Keyword + '%'
            OR Model_CD LIKE '%' + @Keyword + '%'
        )
        AND (NULLIF(@P_Use_YN, '') IS NULL OR Use_YN = @P_Use_YN)
        ORDER BY Route_ID;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 공정라우터 디테일 조회 (USP_GET_PROCESS_ROUTE_DETAIL)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_PROCESS_ROUTE_DETAIL', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_PROCESS_ROUTE_DETAIL;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_PROCESS_ROUTE_DETAIL
    @P_Route_ID VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT D.RouteD_ID,
           D.Route_ID,
           P.Process_ID,
           P.Process_CD,
           P.Process_NM,
           D.Sequence_NO,
           D.Required_YN AS Mandatory_YN,
           D.Inspection_YN,
           Previous_Process.Process_ID AS Prev_Process_ID,
           D.Line_NO,
           D.STD_Cycle_Time,
           D.Rework_Allowed_YN,
           D.Rework_Process_CD,
           D.Use_YN,
           D.Description
      FROM dbo.TB_PROCESS_ROUTE_DETAIL D
      LEFT JOIN dbo.TB_PROCESS P ON D.Process_CD = P.Process_CD
      LEFT JOIN dbo.TB_PROCESS Previous_Process ON D.PreProcess_CD = Previous_Process.Process_CD
     WHERE D.Route_ID = @P_Route_ID
     ORDER BY D.Sequence_NO ASC, D.Line_NO ASC;
END;
GO

IF OBJECT_ID('dbo.USP_GET_ROUTE_DETAIL', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_ROUTE_DETAIL;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_ROUTE_DETAIL
    @P_Route_ID VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    EXEC dbo.USP_GET_PROCESS_ROUTE_DETAIL @P_Route_ID = @P_Route_ID;
END;
GO

-------------------------------------------------------------------------------
-- 라우팅 상세 저장 (USP_SET_PROCESS_ROUTE_DETAIL)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_PROCESS_ROUTE_DETAIL', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_PROCESS_ROUTE_DETAIL;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_PROCESS_ROUTE_DETAIL
    @P_Route_ID                 VARCHAR(20),
    @P_Sequence_NO              INT,
    @P_Process_ID               VARCHAR(10),
    @P_PreProcess_ID            VARCHAR(10),
    @P_Required_YN              CHAR(1),
    @P_Line_NO                  VARCHAR(10),
    @P_Use_YN                   CHAR(1),
    @P_Description              VARCHAR(50),
    @P_User_ID                  VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @Process_CD VARCHAR(20);
        DECLARE @Process_NM VARCHAR(30);
        DECLARE @Inspection_YN CHAR(1);
        DECLARE @STD_Cycle_Time INT;
        DECLARE @PreProcess_CD VARCHAR(20);
        DECLARE @RouteD_ID VARCHAR(20);

        SELECT @Process_CD = Process_CD,
               @Process_NM = Process_NM,
               @Inspection_YN = Inspection_YN,
               @STD_Cycle_Time = STD_Cycle_Time
          FROM dbo.TB_PROCESS
         WHERE Process_ID = @P_Process_ID
           AND Use_YN = 'Y';

        IF @Process_CD IS NULL OR LEN(@Process_CD) > 10
        BEGIN
            SELECT 'NG' AS RESULT, N'사용 가능한 공정이 없거나 공정 코드가 허용 길이를 초과했습니다.' AS ERR_MSG;
            RETURN;
        END

        IF @P_PreProcess_ID IS NOT NULL
        BEGIN
            SELECT @PreProcess_CD = Process_CD
              FROM dbo.TB_PROCESS
             WHERE Process_ID = @P_PreProcess_ID
               AND Use_YN = 'Y';

            IF @PreProcess_CD IS NULL OR LEN(@PreProcess_CD) > 10
            BEGIN
                SELECT 'NG' AS RESULT, N'선행 공정을 찾을 수 없거나 공정 코드가 허용 길이를 초과했습니다.' AS ERR_MSG;
                RETURN;
            END
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.TB_PROCESS_ROUTE WHERE Route_ID = @P_Route_ID)
        BEGIN
            SELECT 'NG' AS RESULT, N'라우팅 마스터를 찾을 수 없습니다.' AS ERR_MSG;
            RETURN;
        END

        IF NULLIF(LTRIM(RTRIM(@P_Line_NO)), '') IS NULL
           OR @P_Required_YN NOT IN ('Y', 'N')
           OR @P_Use_YN NOT IN ('Y', 'N')
        BEGIN
            SELECT 'NG' AS RESULT, N'라우팅 상세 필수 값이 유효하지 않습니다.' AS ERR_MSG;
            RETURN;
        END

        SELECT @RouteD_ID = RouteD_ID
          FROM dbo.TB_PROCESS_ROUTE_DETAIL
         WHERE Route_ID = @P_Route_ID
           AND Sequence_NO = @P_Sequence_NO
           AND Line_NO = @P_Line_NO;

        IF @RouteD_ID IS NULL
            SET @RouteD_ID = LEFT(REPLACE(CONVERT(VARCHAR(36), NEWID()), '-', ''), 20);

        MERGE INTO dbo.TB_PROCESS_ROUTE_DETAIL WITH (HOLDLOCK) AS T
        USING (
            SELECT @P_Route_ID AS Route_ID,
                   @P_Sequence_NO AS Sequence_NO,
                   @P_Line_NO AS Line_NO
        ) AS S
        ON (T.Route_ID = S.Route_ID AND T.Sequence_NO = S.Sequence_NO AND T.Line_NO = S.Line_NO)
        WHEN MATCHED THEN
            UPDATE SET
                T.Route_ID          = @P_Route_ID,
                T.Process_CD        = @Process_CD,
                T.Process_NM        = @Process_NM,
                T.Sequence_NO       = @P_Sequence_NO,
                T.Required_YN       = @P_Required_YN,
                T.Inspection_YN     = @Inspection_YN,
                T.PreProcess_CD     = @PreProcess_CD,
                T.Line_NO           = @P_Line_NO,
                T.STD_Cycle_Time    = @STD_Cycle_Time,
                T.Rework_Allowed_YN = 'N',
                T.Rework_Process_CD = NULL,
                T.Use_YN            = @P_Use_YN,
                T.Description       = @P_Description,
                T.Modified_By       = @P_User_ID,
                T.Modified_DT       = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (RouteD_ID, Route_ID, Process_CD, Process_NM, Sequence_NO, Required_YN, Inspection_YN, PreProcess_CD, Line_NO, STD_Cycle_Time, Rework_Allowed_YN, Rework_Process_CD, Use_YN, Description, Created_By, Created_DT)
            VALUES (@RouteD_ID, @P_Route_ID, @Process_CD, @Process_NM, @P_Sequence_NO, @P_Required_YN, @Inspection_YN, @PreProcess_CD, @P_Line_NO, @STD_Cycle_Time, 'N', NULL, @P_Use_YN, @P_Description, @P_User_ID, SYSUTCDATETIME());

        SELECT 'OK' AS RESULT, N'라우팅 공정 순서가 저장되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 라우팅 상세 삭제 (USP_DEL_ROUTE_DETAIL)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_DEL_ROUTE_DETAIL', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_DEL_ROUTE_DETAIL;
GO
CREATE OR ALTER PROCEDURE dbo.USP_DEL_ROUTE_DETAIL
    @P_Route_ID     VARCHAR(20),
    @P_Sequence_NO  INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DELETE FROM dbo.TB_PROCESS_ROUTE_DETAIL
        WHERE  Route_ID = @P_Route_ID AND Sequence_NO = @P_Sequence_NO;

        SELECT 'OK' AS RESULT, N'공정 순서가 삭제되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 검사 규격 저장 (USP_SET_INSPECTION_SPEC)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_INSPECTION_SPEC', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_INSPECTION_SPEC;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_INSPECTION_SPEC
    @P_Inspection_Spec_ID  VARCHAR(10),
    @P_Inspection_Item_ID VARCHAR(10),
    @P_Model_CD           VARCHAR(20),
    @P_Process_ID         VARCHAR(20),
    @P_Revision_NO        VARCHAR(10),
    @P_Lower_Limit        VARCHAR(10),
    @P_Upper_Limit        VARCHAR(10),
    @P_Target_Value       VARCHAR(10),
    @P_Judgment_CD        VARCHAR(10),
    @P_Effective_From_DT  DATETIME2(0),
    @P_Effective_To_DT    DATETIME2(0),
    @P_Use_YN             CHAR(1),
    @P_Description        VARCHAR(50),
    @P_User_ID            VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @P_Effective_From_DT IS NULL
       OR (@P_Effective_To_DT IS NOT NULL AND @P_Effective_To_DT <= @P_Effective_From_DT)
    BEGIN
        SELECT 'NG' AS RESULT, N'검사 규격 적용 기간이 유효하지 않습니다.' AS ERR_MSG;
        RETURN;
    END

    IF (@P_Lower_Limit IS NOT NULL AND TRY_CONVERT(DECIMAL(18, 6), @P_Lower_Limit) IS NULL)
       OR (@P_Upper_Limit IS NOT NULL AND TRY_CONVERT(DECIMAL(18, 6), @P_Upper_Limit) IS NULL)
    BEGIN
        SELECT 'NG' AS RESULT, N'검사 규격의 하한과 상한은 수치여야 합니다.' AS ERR_MSG;
        RETURN;
    END

    IF @P_Lower_Limit IS NOT NULL
       AND @P_Upper_Limit IS NOT NULL
       AND TRY_CONVERT(DECIMAL(18, 6), @P_Lower_Limit)
           > TRY_CONVERT(DECIMAL(18, 6), @P_Upper_Limit)
    BEGIN
        SELECT 'NG' AS RESULT, N'검사 규격의 하한은 상한보다 클 수 없습니다.' AS ERR_MSG;
        RETURN;
    END

    IF @P_Use_YN NOT IN ('Y', 'N')
    BEGIN
        SELECT 'NG' AS RESULT, N'사용 여부 값이 유효하지 않습니다.' AS ERR_MSG;
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        IF EXISTS (
            SELECT 1
              FROM dbo.TB_INSPECTION_SPEC WITH (UPDLOCK, HOLDLOCK)
             WHERE Model_CD = @P_Model_CD
               AND Process_ID = @P_Process_ID
               AND Inspection_Item_ID = @P_Inspection_Item_ID
               AND Revision_NO = @P_Revision_NO
               AND Inspection_Spec_ID <> @P_Inspection_Spec_ID
               AND (Effective_To_DT IS NULL OR Effective_To_DT >= @P_Effective_From_DT)
               AND (@P_Effective_To_DT IS NULL OR Effective_From_DT <= @P_Effective_To_DT)
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, N'같은 모델·공정·검사항목·개정의 적용 기간이 겹칩니다.' AS ERR_MSG;
            RETURN;
        END

        MERGE dbo.TB_INSPECTION_SPEC WITH (HOLDLOCK) AS T
        USING (SELECT @P_Inspection_Spec_ID AS Inspection_Spec_ID) AS S
           ON T.Inspection_Spec_ID = S.Inspection_Spec_ID
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_Item_ID = @P_Inspection_Item_ID,
                Model_CD = @P_Model_CD,
                Process_ID = @P_Process_ID,
                Revision_NO = @P_Revision_NO,
                Lower_Limit = @P_Lower_Limit,
                Upper_Limit = @P_Upper_Limit,
                Target_Value = @P_Target_Value,
                Judgment_CD = @P_Judgment_CD,
                Effective_From_DT = @P_Effective_From_DT,
                Effective_To_DT = @P_Effective_To_DT,
                Use_YN = @P_Use_YN,
                Description = @P_Description,
                Modified_By = @P_User_ID,
                Modified_DT = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (
                Inspection_Spec_ID, Inspection_Item_ID, Model_CD, Process_ID,
                Revision_NO, Lower_Limit, Upper_Limit, Target_Value, Judgment_CD,
                Effective_From_DT, Effective_To_DT, Use_YN, Description,
                Created_By, Created_DT
            )
            VALUES (
                @P_Inspection_Spec_ID, @P_Inspection_Item_ID, @P_Model_CD, @P_Process_ID,
                @P_Revision_NO, @P_Lower_Limit, @P_Upper_Limit, @P_Target_Value, @P_Judgment_CD,
                @P_Effective_From_DT, @P_Effective_To_DT, @P_Use_YN, @P_Description,
                @P_User_ID, SYSUTCDATETIME()
            );

        COMMIT TRANSACTION;
        SELECT 'OK' AS RESULT, N'검사 규격이 저장되었습니다.' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 검사 규격 조회 (USP_GET_INSPECTION_SPEC)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_INSPECTION_SPEC', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_INSPECTION_SPEC;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_INSPECTION_SPEC
    @P_Keyword    VARCHAR(50),
    @P_Model_CD   VARCHAR(20),
    @P_Process_ID VARCHAR(20),
    @P_Use_YN     CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Keyword VARCHAR(50) = NULLIF(LTRIM(RTRIM(@P_Keyword)), '');
    SELECT Inspection_Spec_ID, Inspection_Item_ID, Model_CD, Process_ID,
           Revision_NO, Lower_Limit, Upper_Limit, Target_Value, Judgment_CD,
           Effective_From_DT, Effective_To_DT, Use_YN, Description
      FROM dbo.TB_INSPECTION_SPEC
     WHERE (@Keyword IS NULL OR Inspection_Spec_ID LIKE '%' + @Keyword + '%'
            OR Inspection_Item_ID LIKE '%' + @Keyword + '%')
       AND (NULLIF(@P_Model_CD, '') IS NULL OR Model_CD = @P_Model_CD)
       AND (NULLIF(@P_Process_ID, '') IS NULL OR Process_ID = @P_Process_ID)
       AND (NULLIF(@P_Use_YN, '') IS NULL OR Use_YN = @P_Use_YN)
     ORDER BY Model_CD, Process_ID, Inspection_Item_ID, Revision_NO, Effective_From_DT;
END;
GO

-------------------------------------------------------------------------------
-- 작업자 등록/수정 (USP_SET_USER)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_WORKER', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_WORKER;
GO
CREATE PROCEDURE dbo.USP_SET_WORKER
    @P_Login_ID            VARCHAR(20),
    @P_Worker_ID           VARCHAR(20),
    @P_Worker_NM           VARCHAR(30),
    @P_User_PWD            VARCHAR(20),
    @P_Dept_CD             VARCHAR(30),
    @P_Position_CD         VARCHAR(30),
    @P_Permission_CD       VARCHAR(10),
    @P_Use_YN              CHAR(1),
    @P_Description         VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        MERGE INTO dbo.TB_WORKER WITH (HOLDLOCK) AS T
        USING (SELECT @P_Worker_ID AS User_ID) AS S
        ON (T.User_ID = S.User_ID)
        WHEN MATCHED THEN
            UPDATE SET 
                User_ID         = @P_Worker_ID,
                User_NM         = @P_Worker_NM,
                User_PWD        = @P_User_PWD,
                Dept_CD         = @P_Dept_CD,
                Position_CD     = @P_Position_CD,
                Permission_CD   = @P_Permission_CD,
                Description     = @P_Description,
                Use_YN          = @P_Use_YN,
                Modified_By     = @P_Login_ID,
                Modified_DT     = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (User_ID, User_NM, User_PWD, Dept_CD, Position_CD, Permission_CD, Description, Use_YN, Created_By, Created_DT)
            VALUES (@P_Worker_ID, @P_Worker_NM, @P_User_PWD, @P_Dept_CD, @P_Position_CD, @P_Permission_CD, @P_Description, @P_Use_YN, @P_Login_ID, SYSUTCDATETIME());
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 작업자 조회 (USP_GET_WORKER)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_WORKER', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_WORKER;
GO
CREATE PROCEDURE dbo.USP_GET_WORKER
    @P_Worker_ID           VARCHAR(20),
    @P_Worker_NM           VARCHAR(30),
    @P_Dept_CD             VARCHAR(30),
    @P_Position_CD         VARCHAR(30),
    @P_Permission_CD       VARCHAR(10),
    @P_Use_YN              CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT User_ID, User_NM, User_PWD, Dept_CD, Position_CD, Permission_CD, Use_YN, Description
          FROM dbo.TB_WORKER
         WHERE (User_ID = @P_Worker_ID OR @P_Worker_ID IS NULL)
           AND (User_NM LIKE CONCAT(N'%', @P_Worker_NM, N'%') OR @P_Worker_NM IS NULL)
           AND (Dept_CD = @P_Dept_CD OR @P_Dept_CD IS NULL)
           AND (Position_CD = @P_Position_CD OR @P_Position_CD IS NULL)
           AND (Permission_CD = @P_Permission_CD OR @P_Permission_CD IS NULL)
           AND (Use_YN = @P_Use_YN OR @P_Use_YN IS NULL)
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 로그인 이력 등록 (USP_SET_LOGIN_HISTORY)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_LOGIN_HISTORY', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_LOGIN_HISTORY;
GO
CREATE PROCEDURE dbo.USP_SET_LOGIN_HISTORY
    @P_Login_ID         VARCHAR(20),
    @P_Client_IP        VARCHAR(45),
    @P_QR_YN            CHAR(1),
    @P_Description      VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        INSERT INTO dbo.TB_LOGIN_HISTORY (Login_ID, Client_IP, QR_YN, Description, Created_By, Created_DT)
        VALUES (@P_Login_ID, @P_Client_IP, @P_QR_YN, @P_Description, 'SYSTEM', SYSUTCDATETIME());
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 로그인 이력 조회 (USP_GET_LOGIN_HISTORY)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_LOGIN_HISTORY', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_LOGIN_HISTORY;
GO
CREATE PROCEDURE dbo.USP_GET_LOGIN_HISTORY
    @P_Login_ID         VARCHAR(20),
    @P_QR_YN            CHAR(1),
    @P_Login_DT         DATETIME2(0)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT Login_ID, Client_IP, QR_YN, Description, Created_DT
          FROM dbo.TB_LOGIN_HISTORY
         WHERE (Login_ID = @P_Login_ID OR @P_Login_ID IS NULL)
           AND (QR_YN = @P_QR_YN OR @P_QR_YN IS NULL)
           AND ((Created_DT >= @P_Login_DT AND Created_DT < DATEADD(DAY, 1, @P_Login_DT)) OR @P_Login_DT IS NULL)
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 로그인 (USP_WORKER_LOGIN)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_WORKER_LOGIN', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_WORKER_LOGIN;
GO
CREATE PROCEDURE dbo.USP_WORKER_LOGIN
    @P_Login_ID   VARCHAR(20),
    @P_Password   VARCHAR(20),
    @P_Client_IP  VARCHAR(45),
    @P_QR_YN      CHAR(1)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        DECLARE @User_ID VARCHAR(20) = NULL;

        IF @P_QR_YN IS NULL OR @P_QR_YN NOT IN ('Y', 'N')
            THROW 50001, '올바르지 않은 로그인 방식입니다.', 1;

        IF @P_QR_YN = 'Y'
            THROW 50002, 'QR 로그인 기능은 아직 사용할 수 없습니다.', 1;
            --SELECT @@User_ID = User_ID
            --FROM dbo.TB_WORKER
            --WHERE User_ID = @P_Login_ID
            --  AND Use_YN = 'Y';
        ELSE
        BEGIN
            SELECT @User_ID = User_ID
            FROM dbo.TB_WORKER
            WHERE User_ID = @P_Login_ID 
              AND User_PWD = @P_Password
              AND Use_YN = 'Y'
        END

        IF @User_ID IS NULL
        BEGIN
            RETURN;
        END
        
        --INSERT INTO dbo.TB_LOGIN_HISTORY (Login_ID, Client_IP, QR_YN)
        --VALUES (@P_Login_ID, @P_Client_IP, @P_QR_YN);
        EXEC dbo.USP_SET_LOGIN_HISTORY
            @P_Login_ID     = @User_ID,
            @P_Client_IP    = @P_Client_IP,
            @P_QR_YN        = @P_QR_YN;

        SELECT  'OK' AS RESULT,
                User_ID, User_NM, Position_CD, Permission_CD, @P_Client_IP AS Client_IP
        FROM    dbo.TB_WORKER
        WHERE   User_ID = @User_ID AND Use_YN = 'Y';
        
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 다국어 (USP_GET_LANG_DICT)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_LANG_DICT', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_LANG_DICT;
GO
CREATE PROCEDURE dbo.USP_GET_LANG_DICT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        SELECT  Msg_ID, Category, Text_KO, Text_EN, Text_VI, Text_ETC
        FROM    dbo.TB_LANG_DICT
        WHERE   Use_YN = 'Y';
    END TRY
    BEGIN CATCH
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-- ============================================================================
-- 설비 검사 데이터(설비 인터페이스) 수신 전용 프로시저
-- ============================================================================

-------------------------------------------------------------------------------
-- 저항 검사 수신 (USP_SET_RESISTANCE_TEST)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_RESISTANCE_TEST', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_RESISTANCE_TEST;
GO
CREATE PROCEDURE dbo.USP_SET_RESISTANCE_TEST
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Resistance       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Resistance');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        -- 1) 검사 테이블 저장
        MERGE INTO dbo.TB_RESISTANCE_TEST WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET 
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Resistance      = ISNULL(@P_Resistance, Resistance),
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Resistance, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Resistance, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        -- 2) 제품 마스터 업데이트 (Stator Barcode 및 공정 진행 정보)
        SET @JsonInput = (
            SELECT 
                @P_Inspection_ID AS Inspection_ID,
                @P_Product_ID AS Product_ID,
                @P_Process_ID AS Process_ID,
                @P_Resistance AS Resistance,
                @P_Stator_Barcode AS Stator_Barcode
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        );
        --PRINT (SELECT @JsonInput AS GeneratedJson);

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        EXEC USP_GetError;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 저항 검사 조회 (USP_GET_RESISTANCE_TEST)
-------------------------------------------------------------------------------
--IF OBJECT_ID('dbo.USP_GET_RESISTANCE_TEST', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_RESISTANCE_TEST;
--GO
--CREATE PROCEDURE dbo.USP_GET_RESISTANCE_TEST
--    @P_Product_ID       VARCHAR(20),
--    @P_Inspection_ID    VARCHAR(20) = NULL,
--    @P_WO_NO            VARCHAR(20) = NULL,     -- PRODUCT_MASTER 에 존재
--    @P_Lot_NO           VARCHAR(10) = NULL,     -- PRODUCT_MASTER 에 존재
--    @P_Stator_Barcode   VARCHAR(30) = NULL,     -- PRODUCT_MASTER 에 존재
--    @P_PCB_Barcode      VARCHAR(30) = NULL,     -- PRODUCT_MASTER 에 존재
--    @P_Product_Label    VARCHAR(30) = NULL,     -- PRODUCT_MASTER 에 존재
--    @P_Housing_SN       VARCHAR(30) = NULL,     -- PRODUCT_MASTER 에 존재
--    @P_Impeller_SN      VARCHAR(30) = NULL,     -- PRODUCT_MASTER 에 존재
--    @P_Start_DT         VARCHAR(10) = NULL,
--    @P_End_DT           VARCHAR(10) = NULL,
--    @P_Worker_ID        VARCHAR(10) = NULL,
--    @P_Result_CD        VARCHAR(5)  = NULL,
--    @P_Error_CD         VARCHAR(5)  = NULL
--AS
--BEGIN
--    SET NOCOUNT ON;
--    BEGIN TRY
--        SELECT PM.Inspection_ID, PM.Product_ID, PM.Stator_Barcode, PM.PCB_Barcode, PM.Product_Label, PM.Housing_SN, PM.Impeller_SN, PM.Process_State,
--               RT.Process_ID, RT.Resistance, RT.Start_DT, RT.End_DT, RT.PCheck, RT.Result_CD, RT.Error_CD, RT.Use_YN,
--               (SELECT COUNT(a.Product_ID) FROM dbo.TB_RESISTANCE_TEST a WHERE RT.Product_ID = PM.Product_ID) AS NCount
--          FROM dbo.TB_PRODUCT_MASTER PM
--         INNER JOIN dbo.TB_RESISTANCE_TEST RT ON PM.PRODUCT_ID = RT.PRODUCT_ID
--         WHERE (PM.PRODUCT_ID = @P_Product_ID OR @P_Product_ID IS NULL)
--           AND (PM.INSPECTION_ID = @P_Inspection_ID OR @P_Inspection_ID IS NULL)
--           AND (PM.WO_NO = @P_WO_NO OR @P_WO_NO IS NULL)
--           AND (PM.LOT_NO = @P_Lot_NO OR @P_Lot_NO IS NULL)
--           AND (PM.STATOR_BARCODE = @P_Stator_Barcode OR @P_Stator_Barcode IS NULL)
--           AND (PM.PCB_BARCODE = @P_PCB_Barcode OR @P_PCB_Barcode IS NULL)
--           AND (PM.PRODUCT_LABEL = @P_Product_Label OR @P_Product_Label IS NULL)
--           AND (PM.HOUSING_SN = @P_Housing_SN OR @P_Housing_SN IS NULL)
--           AND (PM.IMPELLER_SN = @P_Impeller_SN OR @P_Impeller_SN IS NULL)
--           AND (RT.Start_DT >= @P_Start_DT OR @P_Start_DT IS NULL)
--           AND (RT.Start_DT < DATEADD(DAY, 1, @P_End_DT) OR @P_End_DT IS NULL)
--           AND (RT.Created_By = @P_Worker_ID OR @P_Worker_ID IS NULL)
--           AND (RT.RESULT_CD = @P_Result_CD OR @P_Result_CD IS NULL)
--           AND (RT.ERROR_CD = @P_Error_CD OR @P_Error_CD IS NULL);
--    END TRY
--    BEGIN CATCH
--        EXEC USP_GetError;
--        THROW;
--    END CATCH
--END;
--GO

-------------------------------------------------------------------------------
-- 오일 주입 수신 (USP_SET_OIL_INJECTION)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_OIL_INJECTION', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_OIL_INJECTION;
GO
CREATE PROCEDURE dbo.USP_SET_OIL_INJECTION
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Oil_Weight       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Oil_Weight');
        DECLARE @P_Bearing_Hight    VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Bearing_Hight');
        DECLARE @P_Oil_Cap_Hight    VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Oil_Cap_Hight');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_OIL_INJECTION WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Oil_Weight      = @P_Oil_Weight,
                Bearing_Hight   = @P_Bearing_Hight,
                Oil_Cap_Hight   = @P_Oil_Cap_Hight,
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Oil_Weight, Bearing_Hight, Oil_Cap_Hight, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Oil_Weight, @P_Bearing_Hight, @P_Oil_Cap_Hight, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 열 융착 수신 (USP_SET_THERMAL_STICKING)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_THERMAL_STICKING', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_THERMAL_STICKING;
GO
CREATE PROCEDURE dbo.USP_SET_THERMAL_STICKING
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Welding_Time     VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Welding_Time');
        DECLARE @P_Welding_TEMP     VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Welding_TEMP');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_THERMAL_STICKING WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Welding_Time    = @P_Welding_Time,
                Welding_TEMP    = @P_Welding_TEMP,
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Welding_Time, Welding_TEMP, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Welding_Time, @P_Welding_TEMP, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 코일 납땜 수신 (USP_SET_COIL_SOLDERING)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_COIL_SOLDERING', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_COIL_SOLDERING;
GO
CREATE PROCEDURE dbo.USP_SET_COIL_SOLDERING
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Soldering        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Soldering');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_COIL_SOLDERING WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Soldering       = @P_Soldering,
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Soldering, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Soldering, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 납땜 AOI 수신 (USP_SET_SOLDER_AOI)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_SOLDER_AOI', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_SOLDER_AOI;
GO
CREATE PROCEDURE dbo.USP_SET_SOLDER_AOI
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Soldering        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Soldering');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_SOLDER_AOI WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Soldering       = @P_Soldering,
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Soldering, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Soldering, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 몰드 납땜 수신 (USP_SET_MOLD_SOLDERING)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_MOLD_SOLDERING', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_MOLD_SOLDERING;
GO
CREATE PROCEDURE dbo.USP_SET_MOLD_SOLDERING
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Soldering        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Soldering');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_MOLD_SOLDERING WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Soldering       = @P_Soldering,
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Soldering, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Soldering, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 밸런싱 수신 (USP_SET_BALANCING)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_BALANCING', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_BALANCING;
GO
CREATE PROCEDURE dbo.USP_SET_BALANCING
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Balance_Amount   VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Balance_Amount');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_BALANCING WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Balance_Amount       = @P_Balance_Amount,
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Balance_Amount, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Balance_Amount, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- EOL 검사 수신 (USP_SET_EOL_TEST)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_EOL_TEST', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_EOL_TEST;
GO
CREATE PROCEDURE dbo.USP_SET_EOL_TEST
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Voltage          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Voltage');
        DECLARE @P_ICurrent         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.ICurrent');
        DECLARE @P_RPM              VARCHAR(10) = JSON_VALUE(@JsonInput, '$.RPM');
        DECLARE @P_Thermistor_R     VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Thermistor_R');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_EOL_TEST WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Voltage         = @P_Voltage,
                ICurrent        = @P_ICurrent,
                RPM             = @P_RPM,
                Thermistor_R    = @P_Thermistor_R,
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Voltage, ICurrent, RPM, Thermistor_R, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Voltage, @P_ICurrent, @P_RPM, @P_Thermistor_R, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- NVH 검사 수신 (USP_SET_NVH_TEST)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_NVH_TEST', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_NVH_TEST;
GO
CREATE PROCEDURE dbo.USP_SET_NVH_TEST
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_NVH_TEST WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 핀 휘어짐 검사 수신 (USP_SET_PIN_BENT_TEST)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_PIN_BENT_TEST', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_PIN_BENT_TEST;
GO
CREATE PROCEDURE dbo.USP_SET_PIN_BENT_TEST
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_PIN_BENT_TEST WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 포장 수신 (USP_SET_PACKING)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_PACKING', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_PACKING;
GO
CREATE PROCEDURE dbo.USP_SET_PACKING
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
            THROW 54002, N'잘못된 JSON 형식입니다.', 1;

        DECLARE @P_User_ID          VARCHAR(10) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Inspection_ID    VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_Product_ID       VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_ID       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_ID');
        DECLARE @P_Process_CD       VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State    VARCHAR(10) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'COMPLATED');   -- APPROVE, PRDUCTING, COMPLATED
        DECLARE @P_Product_QTY      VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Product_QTY');
        DECLARE @P_Packing_Weight   VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Packing_Weight');
        DECLARE @P_Result_CD        VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD         VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');

        MERGE INTO dbo.TB_PACKING WITH (HOLDLOCK) AS T
        USING (SELECT @P_Product_ID AS Product_ID) AS S
        ON (T.Product_ID = S.Product_ID)
        WHEN MATCHED THEN
            UPDATE SET
                Inspection_ID   = ISNULL(@P_Inspection_ID, Inspection_ID),
                --Product_ID      = ISNULL(@P_Product_ID, Product_ID),
                Process_ID      = ISNULL(@P_Process_CD, Process_ID),
                Product_QTY     = @P_Product_QTY,
                Packing_Weight  = @P_Packing_Weight,
                --NCount          = ISNULL(@P_NCount, NCount), -- count 로 업데이트
                --Start_DT        = ISNULL(@P_Start_DT, Start_DT),
                End_DT          = SYSUTCDATETIME(),
                --PCheck          = ISNULL(@P_PCheck, PCheck),
                Result_CD       = ISNULL(@P_Result_CD, Result_CD),
                Error_CD        = ISNULL(@P_Error_CD, Error_CD),
                Use_YN          = ISNULL(@P_Use_YN, 'Y'),
                Modified_By     = @P_User_ID,
                Modified_DT     = SYSUTCDATETIME()
         WHEN NOT MATCHED THEN
            INSERT (Inspection_ID, Product_ID, Process_ID, Product_QTY, Packing_Weight, NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@P_Inspection_ID, @P_Product_ID, @P_Process_ID, @P_Product_QTY, @P_Packing_Weight, '', '', SYSUTCDATETIME(), '', @P_Result_CD, @P_Error_CD, @P_Use_YN, @P_User_ID, SYSUTCDATETIME());

        EXEC dbo.USP_SET_PRODUCT_MASTER @JsonInput = @JsonInput;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 공정 검사 사전 상태체크 (USP_CHECK_PROCESS)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_CHECK_PROCESS', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_CHECK_PROCESS;
GO
CREATE OR ALTER PROCEDURE dbo.USP_CHECK_PROCESS
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        IF ISJSON(@JsonInput) = 0
        BEGIN
            SELECT 'NG' AS RESULT, '54001' AS ECODE,
                   CAST(NULL AS VARCHAR(20)) AS Product_ID,
                   CAST(NULL AS VARCHAR(30)) AS Process_CD,
                   CAST(NULL AS VARCHAR(20)) AS WO_NO,
                   CAST(NULL AS VARCHAR(20)) AS Lot_NO,
                   N'잘못된 JSON 형식입니다.' AS MESSAGE;
            RETURN;
        END

        DECLARE @P_User_ID VARCHAR(20) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Product_ID VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Process_CD VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @WO_NO VARCHAR(20) = JSON_VALUE(@JsonInput, '$.WO_NO');
        DECLARE @Lot_NO VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Lot_NO');
        DECLARE @Model_CD VARCHAR(20);
        DECLARE @Route_ID VARCHAR(20);
        DECLARE @Work_Order_Status VARCHAR(10);
        DECLARE @Lot_Status VARCHAR(10);
        DECLARE @Current_DT DATETIME2(0) = SYSUTCDATETIME();
        DECLARE @Requested_Sequence INT;
        DECLARE @Previous_Process_CD VARCHAR(10);
        DECLARE @Last_Process_CD VARCHAR(30);
        DECLARE @Last_Result_CD VARCHAR(5);
        DECLARE @Last_Sequence INT = 0;
        DECLARE @Missing_Process_CD VARCHAR(10);
        DECLARE @Message NVARCHAR(4000);

        IF NULLIF(LTRIM(RTRIM(@P_User_ID)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(@P_Product_ID)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(@P_Process_CD)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(@WO_NO)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(@Lot_NO)), '') IS NULL
        BEGIN
            SELECT 'NG' AS RESULT, '54006' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   N'작업자, 제품, 작업지시, LOT 및 공정 정보가 필요합니다.' AS MESSAGE;
            RETURN;
        END

        SELECT @Model_CD = W.Model_CD, @Work_Order_Status = W.Status_CD
          FROM dbo.TB_WORK_ORDER AS W
         WHERE W.WO_NO = @WO_NO AND W.Use_YN = 'Y';

        IF @Model_CD IS NULL OR ISNULL(@Work_Order_Status, '') <> 'PRD'
        BEGIN
            SELECT 'NG' AS RESULT, '54007' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   N'생산 중(PRD) 상태의 활성 작업지시가 필요합니다.' AS MESSAGE;
            RETURN;
        END

        IF EXISTS (
            SELECT 1
              FROM dbo.TB_PRODUCT_MASTER AS P
             WHERE P.Product_ID = @P_Product_ID
               AND P.Use_YN = 'Y'
               AND (P.WO_NO <> @WO_NO OR P.Lot_NO <> @Lot_NO)
        )
        OR EXISTS (
            SELECT 1
              FROM dbo.TB_PROCESS_EXECUTION AS E
             WHERE E.Product_ID = @P_Product_ID
               AND E.Use_YN = 'Y'
               AND (E.WO_NO <> @WO_NO OR E.Lot_NO <> @Lot_NO)
        )
        BEGIN
            SELECT 'NG' AS RESULT, '54018' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   N'제품 식별자가 다른 작업지시 또는 LOT에 이미 등록되어 있습니다.' AS MESSAGE;
            RETURN;
        END

        SELECT @Lot_Status = L.Status_CD
          FROM dbo.TB_LOT_MASTER AS L
         WHERE L.Lot_NO = @Lot_NO AND L.WO_NO = @WO_NO AND L.Use_YN = 'Y';

        IF ISNULL(@Lot_Status, '') <> 'PRD'
        BEGIN
            SELECT 'NG' AS RESULT, '54008' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   N'작업지시와 연결된 생산 중(PRD) 상태의 활성 LOT이 필요합니다.' AS MESSAGE;
            RETURN;
        END

        SELECT TOP (1) @Route_ID = R.Route_ID
          FROM dbo.TB_PROCESS_ROUTE AS R
         WHERE R.Model_CD = @Model_CD
           AND R.Status_CD = 'APP'
           AND R.Use_YN = 'Y'
           AND R.Effective_From_DT <= @Current_DT
           AND (R.Effective_To_DT IS NULL OR R.Effective_To_DT >= @Current_DT)
         ORDER BY R.Effective_From_DT DESC, R.Route_ID;

        IF @Route_ID IS NULL
        BEGIN
            SELECT 'NG' AS RESULT, '54009' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   N'모델에 적용 가능한 활성 공정 라우팅이 없습니다.' AS MESSAGE;
            RETURN;
        END

        SELECT TOP (1)
               @Last_Process_CD = E.Process_ID,
               @Last_Result_CD = E.Result_CD
          FROM dbo.TB_PROCESS_EXECUTION AS E
         WHERE E.Product_ID = @P_Product_ID
           AND E.WO_NO = @WO_NO
           AND E.Lot_NO = @Lot_NO
           AND E.Use_YN = 'Y'
         ORDER BY E.End_DT DESC, E.Execution_ID DESC;

        IF @Last_Process_CD IS NULL
        BEGIN
            SELECT TOP (1)
                   @Last_Process_CD = P.Process_ID,
                   @Last_Result_CD = P.Result_CD
              FROM dbo.TB_PRODUCT_MASTER AS P
             WHERE P.Product_ID = @P_Product_ID
               AND P.WO_NO = @WO_NO
               AND P.Lot_NO = @Lot_NO
               AND P.Use_YN = 'Y'
             ORDER BY P.Modified_DT DESC, P.Created_DT DESC;
        END

        IF @Last_Result_CD = 'NG'
        BEGIN
            SELECT 'NG' AS RESULT, '54010' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   N'이전 공정의 불량 판정이 처리되기 전에는 다음 공정을 진행할 수 없습니다.' AS MESSAGE;
            RETURN;
        END

        IF @Last_Process_CD IS NOT NULL
        BEGIN
            SELECT @Last_Sequence = MAX(D.Sequence_NO)
              FROM dbo.TB_PROCESS_ROUTE_DETAIL AS D
             WHERE D.Route_ID = @Route_ID
               AND D.Process_CD = @Last_Process_CD
               AND D.Use_YN = 'Y';

            IF @Last_Sequence IS NULL
            BEGIN
                SELECT 'NG' AS RESULT, '54011' AS ECODE, @P_Product_ID AS Product_ID,
                       @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                       N'제품의 마지막 공정이 현재 라우팅에 존재하지 않습니다.' AS MESSAGE;
                RETURN;
            END
        END

        SELECT TOP (1)
               @Requested_Sequence = D.Sequence_NO,
               @Previous_Process_CD = D.PreProcess_CD
          FROM dbo.TB_PROCESS_ROUTE_DETAIL AS D
         WHERE D.Route_ID = @Route_ID
           AND D.Process_CD = @P_Process_CD
           AND D.Use_YN = 'Y'
           AND D.Sequence_NO > @Last_Sequence
         ORDER BY D.Sequence_NO;

        IF @Requested_Sequence IS NULL
        BEGIN
            SELECT 'NG' AS RESULT, '54012' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   N'요청한 공정이 현재 라우팅의 다음 공정 순서가 아닙니다.' AS MESSAGE;
            RETURN;
        END

        SELECT TOP (1) @Missing_Process_CD = D.Process_CD
          FROM dbo.TB_PROCESS_ROUTE_DETAIL AS D
         WHERE D.Route_ID = @Route_ID
           AND D.Use_YN = 'Y'
           AND D.Required_YN = 'Y'
           AND D.Sequence_NO < @Requested_Sequence
           AND NOT EXISTS (
               SELECT 1
                 FROM dbo.TB_PROCESS_EXECUTION AS E
                WHERE E.Product_ID = @P_Product_ID
                  AND E.WO_NO = @WO_NO
                  AND E.Lot_NO = @Lot_NO
                  AND E.Process_ID = D.Process_CD
                  AND E.Result_CD = 'OK'
                  AND E.Use_YN = 'Y'
           )
         ORDER BY D.Sequence_NO;

        IF @Missing_Process_CD IS NOT NULL
        BEGIN
            SET @Message = N'필수 선행 공정(' + @Missing_Process_CD + N')을 먼저 완료해야 합니다.';
            SELECT 'NG' AS RESULT, '54013' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   @Message AS MESSAGE;
            RETURN;
        END

        IF @Previous_Process_CD IS NOT NULL
           AND NOT EXISTS (
               SELECT 1
                 FROM dbo.TB_PROCESS_EXECUTION AS E
                WHERE E.Product_ID = @P_Product_ID
                  AND E.WO_NO = @WO_NO
                  AND E.Lot_NO = @Lot_NO
                  AND E.Process_ID = @Previous_Process_CD
                  AND E.Result_CD = 'OK'
                  AND E.Use_YN = 'Y'
           )
        BEGIN
            SET @Message = N'선행 공정(' + @Previous_Process_CD + N')을 먼저 완료해야 합니다.';
            SELECT 'NG' AS RESULT, '54014' AS ECODE, @P_Product_ID AS Product_ID,
                   @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
                   @Message AS MESSAGE;
            RETURN;
        END

        SELECT 'OK' AS RESULT, NULL AS ECODE, @P_Product_ID AS Product_ID,
               @P_Process_CD AS Process_CD, @WO_NO AS WO_NO, @Lot_NO AS Lot_NO,
               N'공정 작업이 가능합니다.' AS MESSAGE;
    END TRY
    BEGIN CATCH
        SELECT 'NG' AS RESULT, CONVERT(VARCHAR(20), ERROR_NUMBER()) AS ECODE,
               JSON_VALUE(@JsonInput, '$.Product_ID') AS Product_ID,
               JSON_VALUE(@JsonInput, '$.Process_CD') AS Process_CD,
               JSON_VALUE(@JsonInput, '$.WO_NO') AS WO_NO,
               JSON_VALUE(@JsonInput, '$.Lot_NO') AS Lot_NO,
               N'공정 가능 여부를 확인하는 중 오류가 발생했습니다.' AS MESSAGE;
    END CATCH
END;
GO

-------------------------------------------------------------------------------
-- 공정 검사 결과 저장 (USP_SET_PROCESS_RESULT)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_SET_PROCESS_RESULT', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_SET_PROCESS_RESULT;
GO
CREATE OR ALTER PROCEDURE dbo.USP_SET_PROCESS_RESULT
    @JsonInput NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        IF ISJSON(@JsonInput) = 0
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54002' AS ECODE, N'잘못된 JSON 형식입니다.' AS MESSAGE;
            RETURN;
        END

        DECLARE @P_User_ID VARCHAR(20) = JSON_VALUE(@JsonInput, '$.User_ID');
        DECLARE @P_Product_ID VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Product_ID');
        DECLARE @P_Inspection_ID VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Inspection_ID');
        DECLARE @P_WO_NO VARCHAR(20) = JSON_VALUE(@JsonInput, '$.WO_NO');
        DECLARE @P_Lot_NO VARCHAR(20) = JSON_VALUE(@JsonInput, '$.Lot_NO');
        DECLARE @P_Process_CD VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Process_CD');
        DECLARE @P_Process_State VARCHAR(5) = ISNULL(JSON_VALUE(@JsonInput, '$.Process_State'), 'DONE');
        DECLARE @P_Result_CD VARCHAR(5) = JSON_VALUE(@JsonInput, '$.Result_CD');
        DECLARE @P_Error_CD VARCHAR(10) = JSON_VALUE(@JsonInput, '$.Error_CD');
        DECLARE @P_Stator_Barcode   VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Stator_Barcode');
        DECLARE @P_PCB_Barcode      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.PCB_Barcode');
        DECLARE @P_Product_Label    VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Product_Label');
        DECLARE @P_Housing_SN       VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Housing_SN');
        DECLARE @P_Impeller_SN      VARCHAR(30) = JSON_VALUE(@JsonInput, '$.Impeller_SN');
        DECLARE @P_Use_YN           CHAR(1)     = ISNULL(JSON_VALUE(@JsonInput, '$.Use_YN'), 'Y');
        DECLARE @Request_ID_Text NVARCHAR(4000) = JSON_VALUE(@JsonInput, '$.Request_ID');
        DECLARE @Request_ID UNIQUEIDENTIFIER = TRY_CONVERT(UNIQUEIDENTIFIER, @Request_ID_Text);
        DECLARE @Request_Hash VARBINARY(32) =
            HASHBYTES('SHA2_256', CONVERT(VARBINARY(MAX), @JsonInput));
        DECLARE @Existing_Request_Hash VARBINARY(32);
        DECLARE @Execution_ID BIGINT;
        DECLARE @Existing_Execution_ID BIGINT;
        DECLARE @Inspection_ID VARCHAR(20);
        DECLARE @Start_DT DATETIME2(3);
        DECLARE @Finished_DT DATETIME2(3) = SYSUTCDATETIME();
        DECLARE @Start_Text NVARCHAR(100) = JSON_VALUE(@JsonInput, '$.Started_At');
        DECLARE @Finish_Text NVARCHAR(100) = JSON_VALUE(@JsonInput, '$.Finished_At');
        DECLARE @Start_Offset DATETIMEOFFSET(3) =
            TRY_CONVERT(DATETIMEOFFSET(3), @Start_Text, 127);
        DECLARE @Finish_Offset DATETIMEOFFSET(3) =
            TRY_CONVERT(DATETIMEOFFSET(3), @Finish_Text, 127);
        DECLARE @Check_Result VARCHAR(2);
        DECLARE @Check_ECODE VARCHAR(20);
        DECLARE @Check_Message NVARCHAR(4000);
        DECLARE @Previous_Inspection_ID VARCHAR(20);
        DECLARE @Process_ID VARCHAR(30);
        DECLARE @Legacy_JsonInput NVARCHAR(MAX);
        DECLARE @Now DATETIME2(3) = SYSUTCDATETIME();
        DECLARE @Execution_State TABLE (
            RESULT VARCHAR(2),
            ECODE VARCHAR(20),
            Product_ID VARCHAR(20),
            Process_CD VARCHAR(30),
            WO_NO VARCHAR(20),
            Lot_NO VARCHAR(20),
            MESSAGE NVARCHAR(4000)
        );
        IF NULLIF(LTRIM(RTRIM(@P_User_ID)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(@P_Product_ID)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(@P_WO_NO)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(@P_Lot_NO)), '') IS NULL
           OR NULLIF(LTRIM(RTRIM(@P_Process_CD)), '') IS NULL
           OR @P_Result_CD IS NULL
           OR @P_Result_CD NOT IN ('OK', 'NG')
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54006' AS ECODE,
                   N'작업자, 제품, 작업지시, LOT, 공정 및 유효한 판정 결과가 필요합니다.' AS MESSAGE;
            RETURN;
        END

        IF @Request_ID_Text IS NULL OR LEN(@Request_ID_Text) <> 36 OR @Request_ID IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54003' AS ECODE, N'요청 ID 형식이 유효하지 않습니다.' AS MESSAGE;
            RETURN;
        END

        IF @P_Result_CD = 'NG' AND NULLIF(LTRIM(RTRIM(@P_Error_CD)), '') IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54015' AS ECODE, N'불량 판정에는 불량 코드가 필요합니다.' AS MESSAGE;
            RETURN;
        END

        SET @Start_DT = CASE
            WHEN @Start_Offset IS NOT NULL
                THEN CONVERT(DATETIME2(3), SWITCHOFFSET(@Start_Offset, '+00:00'))
            ELSE TRY_CONVERT(DATETIME2(3), @Start_Text, 126)
        END;
        SET @Finished_DT = CASE
            WHEN @Finish_Offset IS NOT NULL
                THEN CONVERT(DATETIME2(3), SWITCHOFFSET(@Finish_Offset, '+00:00'))
            WHEN @Finish_Text IS NOT NULL
                THEN TRY_CONVERT(DATETIME2(3), @Finish_Text, 126)
            ELSE @Now
        END;
        SET @Start_DT = ISNULL(@Start_DT, @Now);

        IF (@Start_Text IS NOT NULL AND TRY_CONVERT(DATETIMEOFFSET(3), @Start_Text, 127) IS NULL
            AND TRY_CONVERT(DATETIME2(3), @Start_Text, 126) IS NULL)
           OR (@Finish_Text IS NOT NULL AND @Finished_DT IS NULL)
           OR @Finished_DT < @Start_DT
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54005' AS ECODE,
                   N'공정 시작·완료 시각 형식 또는 기간이 유효하지 않습니다.' AS MESSAGE;
            RETURN;
        END

        SELECT @Existing_Execution_ID = E.Execution_ID,
               @Existing_Request_Hash = E.Request_Hash
          FROM dbo.TB_PROCESS_EXECUTION AS E WITH (UPDLOCK, HOLDLOCK)
         WHERE E.Request_ID = @Request_ID;

        IF @Existing_Execution_ID IS NOT NULL
        BEGIN
            IF @Existing_Request_Hash = @Request_Hash
            BEGIN
                COMMIT TRANSACTION;
                SELECT 'OK' AS RESULT, E.Product_ID, E.Process_ID AS Process_CD,
                       E.WO_NO, E.Lot_NO, E.Execution_ID,
                       N'이미 처리된 요청입니다.' AS MESSAGE
                  FROM dbo.TB_PROCESS_EXECUTION AS E
                 WHERE E.Execution_ID = @Existing_Execution_ID;
                RETURN;
            END

            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54004' AS ECODE,
                   N'동일한 요청 ID에 다른 요청 내용이 제출되었습니다.' AS MESSAGE;
            RETURN;
        END

        SELECT TOP (1) @Previous_Inspection_ID = P.Inspection_ID
          FROM dbo.TB_PRODUCT_MASTER AS P WITH (UPDLOCK, HOLDLOCK)
         WHERE P.Product_ID = @P_Product_ID
           AND P.Use_YN = 'Y'
         ORDER BY P.Modified_DT DESC, P.Created_DT DESC;

        IF EXISTS (
            SELECT 1
              FROM dbo.TB_PRODUCT_MASTER AS P
             WHERE P.Product_ID = @P_Product_ID
               AND P.Use_YN = 'Y'
               AND (P.WO_NO <> @P_WO_NO OR P.Lot_NO <> @P_Lot_NO)
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54018' AS ECODE,
                   N'제품 식별자가 다른 작업지시 또는 LOT에 이미 등록되어 있습니다.' AS MESSAGE;
            RETURN;
        END

        SELECT TOP (1) @Process_ID = P.Process_ID
          FROM dbo.TB_PROCESS AS P
         WHERE P.Process_CD = @P_Process_CD
           AND P.Use_YN = 'Y'
         ORDER BY P.Process_ID;

        IF @Process_ID IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54017' AS ECODE,
                   N'공정 코드에 해당하는 활성 공정 기준정보가 없습니다.' AS MESSAGE;
            RETURN;
        END

        INSERT INTO @Execution_State
        EXEC dbo.USP_CHECK_PROCESS @JsonInput = @JsonInput;

        SELECT TOP (1)
               @Check_Result = C.RESULT,
               @Check_ECODE = C.ECODE,
               @Check_Message = C.MESSAGE
          FROM @Execution_State AS C;

        IF @Check_Result <> 'OK'
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, @Check_ECODE AS ECODE, @Check_Message AS MESSAGE;
            RETURN;
        END

        SET @Inspection_ID = COALESCE(
            @Previous_Inspection_ID,
            @P_Inspection_ID,
            LEFT(REPLACE(CONVERT(VARCHAR(36), @Request_ID), '-', ''), 20)
        );

        IF @P_Result_CD = 'NG'
           AND NOT EXISTS (
               SELECT 1
                 FROM dbo.TB_DEFECT_CODE AS D
                WHERE D.Defect_CD = @P_Error_CD
                  AND D.Use_YN = 'Y'
           )
        BEGIN
            ROLLBACK TRANSACTION;
            SELECT 'NG' AS RESULT, '54016' AS ECODE,
                   N'사용 가능한 불량 코드가 아닙니다.' AS MESSAGE;
            RETURN;
        END

        IF @Previous_Inspection_ID IS NULL
        BEGIN
            INSERT INTO dbo.TB_PRODUCT_MASTER (
                    Inspection_ID, Product_ID, WO_NO, Lot_NO, Process_ID,
                    Stator_Barcode, PCB_Barcode, Product_Label, Housing_SN,
                    Impeller_SN, Process_State, Result_CD, Error_CD, Use_YN,
                    Created_By, Created_DT
                )
            VALUES (
                @Inspection_ID, @P_Product_ID, @P_WO_NO, @P_Lot_NO, @P_Process_CD,
                @P_Stator_Barcode, @P_PCB_Barcode, @P_Product_Label, @P_Housing_SN,
                @P_Impeller_SN, @P_Process_State, @P_Result_CD, @P_Error_CD, @P_Use_YN,
                @P_User_ID, @Now
            );
        END
        ELSE
        BEGIN
            UPDATE dbo.TB_PRODUCT_MASTER
               SET Process_ID = @P_Process_CD,
                   Process_State = @P_Process_State,
                   Result_CD = @P_Result_CD,
                   Error_CD = @P_Error_CD,
                   Stator_Barcode = COALESCE(@P_Stator_Barcode, Stator_Barcode),
                   PCB_Barcode = COALESCE(@P_PCB_Barcode, PCB_Barcode),
                   Product_Label = COALESCE(@P_Product_Label, Product_Label),
                   Housing_SN = COALESCE(@P_Housing_SN, Housing_SN),
                   Impeller_SN = COALESCE(@P_Impeller_SN, Impeller_SN),
                   Modified_By = @P_User_ID,
                   Modified_DT = @Now
             WHERE Product_ID = @P_Product_ID
               AND Inspection_ID = @Inspection_ID;
        END

        INSERT INTO dbo.TB_PROCESS_EXECUTION (
            Request_ID, Request_Hash, Inspection_ID, Product_ID, WO_NO, Lot_NO,
            Process_ID, Equipment_ID, Worker_ID, Start_DT, End_DT, Result_CD,
            Error_CD, Created_By
        )
        VALUES (
            @Request_ID, @Request_Hash, @Inspection_ID, @P_Product_ID, @P_WO_NO, @P_Lot_NO,
            @P_Process_CD, JSON_VALUE(@JsonInput, '$.Equipment_ID'), @P_User_ID,
            @Start_DT, @Finished_DT, @P_Result_CD, @P_Error_CD, @P_User_ID
        );

        SET @Execution_ID = CONVERT(BIGINT, SCOPE_IDENTITY());

        SET @Legacy_JsonInput = JSON_MODIFY(
            JSON_MODIFY(@JsonInput, '$.Inspection_ID', @Inspection_ID),
            '$.Process_ID',
            @Process_ID
        );

        IF @P_Process_CD = '100'
            EXEC dbo.USP_SET_RESISTANCE_TEST @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '200'
            EXEC dbo.USP_SET_OIL_INJECTION @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '300'
            EXEC dbo.USP_SET_THERMAL_STICKING @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '330'
            EXEC dbo.USP_SET_MOLD_SOLDERING @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '400'
            EXEC dbo.USP_SET_COIL_SOLDERING @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '530'
            EXEC dbo.USP_SET_BALANCING @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '800'
            EXEC dbo.USP_SET_SOLDER_AOI @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '1100'
            EXEC dbo.USP_SET_EOL_TEST @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '1200'
            EXEC dbo.USP_SET_NVH_TEST @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '1300'
            EXEC dbo.USP_SET_PIN_BENT_TEST @JsonInput = @Legacy_JsonInput;
        ELSE IF @P_Process_CD = '1500'
            EXEC dbo.USP_SET_PACKING @JsonInput = @Legacy_JsonInput;

        INSERT INTO dbo.TB_INSPECTION_RESULT (
            Execution_ID,
            Inspection_Item_ID,
            Raw_Value,
            Numeric_Value,
            Unit,
            Judgment_CD,
            Defect_CD,
            Measured_By,
            Created_By
        )
        SELECT
            @Execution_ID,
            Measurements.Inspection_Item_ID,
            Measurements.Raw_Value,
            Measurements.Numeric_Value,
            Measurements.Unit,
            Measurements.Judgment_CD,
            Measurements.Defect_CD,
            @P_User_ID,
            @P_User_ID
          FROM OPENJSON(@JsonInput, '$.Measurements')
          WITH (
              Inspection_Item_ID VARCHAR(10) '$.Inspection_Item_ID',
              Raw_Value NVARCHAR(256) '$.Raw_Value',
              Numeric_Value DECIMAL(19,6) '$.Numeric_Value',
              Unit NVARCHAR(20) '$.Unit',
              Judgment_CD VARCHAR(5) '$.Judgment_CD',
              Defect_CD VARCHAR(10) '$.Defect_CD'
          ) AS Measurements
         WHERE Measurements.Inspection_Item_ID IS NOT NULL
           AND Measurements.Raw_Value IS NOT NULL;

        INSERT INTO dbo.TB_AUDIT_HISTORY (
            Request_ID,
            User_ID,
            Action_CD,
            Entity_Type,
            Entity_ID,
            After_JSON
        )
        VALUES (
            @Request_ID, @P_User_ID,
            'CREATE',
            'PROCESS_EXECUTION',
            CONVERT(NVARCHAR(200), @Execution_ID),
            @JsonInput
        );

        COMMIT TRANSACTION;
        SELECT 'OK' AS RESULT, @P_Product_ID AS Product_ID,
               @P_Process_CD AS Process_CD, @P_WO_NO AS WO_NO,
               @P_Lot_NO AS Lot_NO, @Execution_ID AS Execution_ID,
               N'공정 실적 저장 완료' AS MESSAGE;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;


-------------------------------------------------------------------------------
-- 제품 식별자 기반 전 공정 이력 추적 프로시저 (USP_GET_PRODUCT_TRACE)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_PRODUCT_TRACE', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_PRODUCT_TRACE;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_PRODUCT_TRACE
    @P_Keyword      VARCHAR(50) = '',   -- Product_ID, Stator_Barcode, PCB_Barcode, Product_Label, Housing_SN, Impeller_SN, WO_NO, Lot_NO 통합검색
    @P_Process_ID   VARCHAR(30) = '',
    @P_Result_CD    VARCHAR(10) = '',
    @P_Start_DT     VARCHAR(10) = '',
    @P_End_DT       VARCHAR(10) = ''
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @CleanKey VARCHAR(50) = LTRIM(RTRIM(ISNULL(@P_Keyword, '')));

    -- 1) 마스터 목록 조회 (바코드/시리얼 통합 검색 지원)
    SELECT TOP 200
        PM.Product_ID,
        PM.WO_NO,
        PM.Lot_NO,
        W.Model_CD,
        M.Model_NM,
        PM.Process_ID,
        ISNULL(P.Process_NM, PM.Process_ID) AS Process_NM,
        PM.Process_State,
        PM.Result_CD,
        PM.Error_CD,
        PM.Stator_Barcode,
        PM.PCB_Barcode,
        PM.Product_Label,
        PM.Housing_SN,
        PM.Impeller_SN,
        CONVERT(VARCHAR(19), PM.Created_DT, 120) AS Created_DT,
        CONVERT(VARCHAR(19), ISNULL(PM.Modified_DT, PM.Created_DT), 120) AS Updated_DT
    FROM dbo.TB_PRODUCT_MASTER PM
    LEFT JOIN dbo.TB_WORK_ORDER W ON PM.WO_NO = W.WO_NO
    LEFT JOIN dbo.TB_MODEL M ON W.Model_CD = M.Model_CD
    LEFT JOIN dbo.TB_PROCESS P ON PM.Process_ID = P.Process_CD OR PM.Process_ID = P.Process_ID
    WHERE PM.Use_YN = 'Y'
      AND (@CleanKey = '' OR (
            PM.Product_ID     LIKE '%' + @CleanKey + '%' OR
            PM.WO_NO          LIKE '%' + @CleanKey + '%' OR
            PM.Lot_NO         LIKE '%' + @CleanKey + '%' OR
            PM.Stator_Barcode LIKE '%' + @CleanKey + '%' OR
            PM.PCB_Barcode    LIKE '%' + @CleanKey + '%' OR
            PM.Product_Label  LIKE '%' + @CleanKey + '%' OR
            PM.Housing_SN     LIKE '%' + @CleanKey + '%' OR
            PM.Impeller_SN    LIKE '%' + @CleanKey + '%'
      ))
      AND (@P_Process_ID = '' OR PM.Process_ID = @P_Process_ID)
      AND (@P_Result_CD  = '' OR PM.Result_CD  = @P_Result_CD)
      AND (@P_Start_DT   = '' OR CONVERT(VARCHAR(10), PM.Created_DT, 120) >= @P_Start_DT)
      AND (@P_End_DT     = '' OR CONVERT(VARCHAR(10), PM.Created_DT, 120) <= @P_End_DT)
    ORDER BY ISNULL(PM.Modified_DT, PM.Created_DT) DESC;
END;
GO

-------------------------------------------------------------------------------
-- 단일 Product_ID에 대한 11개 공정 상세 측정 이력 통합 조회 (USP_GET_PRODUCT_HISTORY_DETAIL)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_PRODUCT_HISTORY_DETAIL', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_PRODUCT_HISTORY_DETAIL;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_PRODUCT_HISTORY_DETAIL
    @P_Product_ID VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    WITH UnifiedHistory AS (
        -- 1. 저항 검사 (100)
        SELECT '100' AS Process_CD, N'저항 검사' AS Process_NM, 1 AS Seq,
               Inspection_ID, Product_ID,
               CONCAT(N'저항값: ', Resistance, N' Ω') AS Measure_Summary,
               Result_CD, Error_CD, Start_DT, End_DT, Created_By, Created_DT
        FROM dbo.TB_RESISTANCE_TEST WHERE Product_ID = @P_Product_ID AND Use_YN = 'Y'

        UNION ALL
        -- 2. 오일 주입 (200)
        SELECT '200', N'오일 주입', 2,
               Inspection_ID, Product_ID,
               CONCAT(N'오일무게: ', Oil_Weight, N' ㎎ | 베어링높이: ', Bearing_Hight, N' ㎜ | 캡높이: ', Oil_Cap_Hight, N' ㎜'),
               Result_CD, Error_CD, Start_DT, End_DT, Created_By, Created_DT
        FROM dbo.TB_OIL_INJECTION WHERE Product_ID = @P_Product_ID AND Use_YN = 'Y'

        UNION ALL
        -- 3. 열 융착 (300)
        SELECT  '300', N'열 융착', 3,
                TS.Inspection_ID, TS.Product_ID,
                CONCAT(N'PCB: ', PM.PCB_Barcode, N' | 접합시간: ', TS.Welding_Time, N'초 | 접합온도: ', TS.Welding_TEMP, N'℃'),
                TS.Result_CD, TS.Error_CD, TS.Start_DT, TS.End_DT, TS.Created_By, TS.Created_DT
          FROM  dbo.TB_THERMAL_STICKING AS TS
          LEFT JOIN dbo.TB_PRODUCT_MASTER AS PM ON TS.Product_ID = PM.Product_ID
         WHERE  TS.Product_ID = @P_Product_ID AND TS.Use_YN = 'Y'

        UNION ALL
        -- 4. 몰드 납땜 (330)
        SELECT  '330', N'몰드 납땜', 4,
                MS.Inspection_ID, MS.Product_ID,
                CONCAT(N'PCB: ', PM.PCB_Barcode, N' | 납땜판정: ', MS.Soldering),
                MS.Result_CD, MS.Error_CD, Start_DT, End_DT, MS.Created_By, MS.Created_DT
          FROM  dbo.TB_MOLD_SOLDERING AS MS
          LEFT JOIN dbo.TB_PRODUCT_MASTER AS PM ON MS.Product_ID = PM.Product_ID
         WHERE  MS.Product_ID = @P_Product_ID AND MS.Use_YN = 'Y'

        UNION ALL
        -- 5. 코일 납땜 (400)
        SELECT '400', N'코일 납땜', 5,
               Inspection_ID, Product_ID,
               CONCAT(N'납땜판정: ', Soldering),
               Result_CD, Error_CD, Start_DT, End_DT, Created_By, Created_DT
        FROM dbo.TB_COIL_SOLDERING WHERE Product_ID = @P_Product_ID AND Use_YN = 'Y'

        UNION ALL
        -- 6. 밸런싱 (530)
        SELECT  '530', N'밸런싱', 6,
                B.Inspection_ID, B.Product_ID,
                CONCAT(N'Impeller SN: ', PM.Impeller_SN, N' | 밸런싱값: ', B.Balance_Amount),
                B.Result_CD, B.Error_CD, B.Start_DT, B.End_DT, B.Created_By, B.Created_DT
          FROM  dbo.TB_BALANCING AS B
          LEFT JOIN dbo.TB_PRODUCT_MASTER AS PM ON B.Product_ID = PM.Product_ID
         WHERE  B.Product_ID = @P_Product_ID AND B.Use_YN = 'Y'

        UNION ALL
        -- 7. 납땜 AOI (800)
        SELECT  '800', N'납땜 AOI', 7,
                SA.Inspection_ID, SA.Product_ID,
                CONCAT(N'Housing SN: ', PM.Housing_SN, N' | AOI판정: ', SA.Soldering),
                SA.Result_CD, SA.Error_CD, SA.Start_DT, SA.End_DT, SA.Created_By, SA.Created_DT
          FROM  dbo.TB_SOLDER_AOI AS SA
        LEFT JOIN dbo.TB_PRODUCT_MASTER AS PM ON SA.Product_ID = PM.Product_ID
         WHERE  SA.Product_ID = @P_Product_ID AND SA.Use_YN = 'Y'

        UNION ALL
        -- 8. EOL 검사 (1100)
        SELECT '1100', N'EOL 검사', 8,
               Inspection_ID, Product_ID,
               CONCAT(N'전압: ', Voltage, N'㎷ | 전류: ', ICurrent, N'㎷ | RPM: ', RPM, N' | 써미스터: ', Thermistor_R, N'Ω'),
               Result_CD, Error_CD, Start_DT, End_DT, Created_By, Created_DT
        FROM dbo.TB_EOL_TEST WHERE Product_ID = @P_Product_ID AND Use_YN = 'Y'

        UNION ALL
        -- 9. NVH 검사 (1200)
        SELECT '1200', N'NVH 검사', 9,
               Inspection_ID, Product_ID,
               N'소음/진동(NVH) 검사 수행',
               Result_CD, Error_CD, Start_DT, End_DT, Created_By, Created_DT
        FROM dbo.TB_NVH_TEST WHERE Product_ID = @P_Product_ID AND Use_YN = 'Y'

        UNION ALL
        -- 10. 핀 휘어짐 검사 (1300)
        SELECT '1300', N'핀 휘어짐 검사', 10,
               Inspection_ID, Product_ID,
               N'커넥터 핀 휘어짐 비전 검사',
               Result_CD, Error_CD, Start_DT, End_DT, Created_By, Created_DT
        FROM dbo.TB_PIN_BENT_TEST WHERE Product_ID = @P_Product_ID AND Use_YN = 'Y'

        UNION ALL
        -- 11. 포장 (1500)
        SELECT '1500', N'포장', 11,
               Inspection_ID, Product_ID,
               CONCAT(N'포장수량: ', Product_QTY, N' EA | 포장중량: ', Packing_Weight, N' kg'),
               Result_CD, Error_CD, Start_DT, End_DT, Created_By, Created_DT
        FROM dbo.TB_PACKING WHERE Product_ID = @P_Product_ID AND Use_YN = 'Y'
    )
    SELECT 
        Process_CD,
        Process_NM,
        Seq,
        Inspection_ID,
        Product_ID,
        Measure_Summary,
        ISNULL(Result_CD, '-') AS Result_CD,
        ISNULL(Error_CD, '-')  AS Error_CD,
        Start_DT,
        End_DT,
        Created_By,
        CONVERT(VARCHAR(19), Created_DT, 120) AS Created_DT
    FROM UnifiedHistory
    ORDER BY Seq ASC, Created_DT ASC;
END;
GO

-- ============================================================================
-- 대시보드
-- ============================================================================

-------------------------------------------------------------------------------
-- 실시간 생산 현황 대시보드 집계 프로시저 (USP_GET_DASHBOARD_SUMMARY)
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.USP_GET_DASHBOARD_SUMMARY', 'P') IS NOT NULL DROP PROCEDURE dbo.USP_GET_DASHBOARD_SUMMARY;
GO
CREATE OR ALTER PROCEDURE dbo.USP_GET_DASHBOARD_SUMMARY
    @P_Base_Date    DATE = NULL,        -- 기준일자 (미입력 시 오늘 날짜)
    @P_WO_NO        VARCHAR(20) = NULL  -- 선택된 작업지시번호 (NULL이면 전체 집계)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; -- 대시보드 조회 시 잠금(Lock) 대기 방지

    IF @P_Base_Date IS NULL
        SET @P_Base_Date = CAST(SYSUTCDATETIME() AS DATE);

    DECLARE @TargetWO VARCHAR(20) = NULLIF(LTRIM(RTRIM(@P_WO_NO)), '');

    -- Case A: 특정 작업지시(@P_WO_NO)가 선택된 경우
    IF @TargetWO IS NOT NULL
    BEGIN
        -- Result Set 1: KPI
        SELECT  ISNULL(WO.Plan_QTY, 0)                                          AS Total_Plan_QTY,
                ISNULL(SUM(CASE WHEN PM.Result_CD = 'OK' THEN 1 ELSE 0 END), 0) AS Total_Good_QTY,
                ISNULL(SUM(CASE WHEN PM.Result_CD = 'NG' THEN 1 ELSE 0 END), 0) AS Total_Defect_QTY,
                ISNULL(SUM(CASE WHEN ISNULL(PM.Result_CD, '') = '' THEN 1 ELSE 0 END), 0) AS Total_WIP_QTY,
                CASE WHEN WO.Status_CD IN ('CFM', 'PRD') THEN 1 ELSE 0 END      AS Active_WO_Cnt
          FROM  dbo.TB_WORK_ORDER WO
          LEFT JOIN dbo.TB_PRODUCT_MASTER PM ON WO.WO_NO = PM.WO_NO AND PM.Use_YN = 'Y'
         WHERE WO.WO_NO = @TargetWO AND WO.Use_YN = 'Y'
         GROUP BY WO.Plan_QTY, WO.Status_CD;

        -- Result Set 2: 공정별 양품/불량 현황 (임시테이블 없이 직접 집계)
        WITH TARGET_PRODUCTS AS (
            SELECT Product_ID FROM dbo.TB_PRODUCT_MASTER WHERE WO_NO = @TargetWO AND Use_YN = 'Y'
        ),
        PROC_COUNTS AS (
            SELECT Process_ID, Result_CD FROM dbo.TB_RESISTANCE_TEST  H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_OIL_INJECTION    H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_THERMAL_STICKING H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_MOLD_SOLDERING   H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_COIL_SOLDERING   H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_BALANCING        H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_SOLDER_AOI       H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_EOL_TEST         H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_NVH_TEST         H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_PIN_BENT_TEST    H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_PACKING          H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y'
        )
        SELECT  P.Process_CD,
                P.Process_NM,
                ISNULL(SUM(CASE WHEN C.Result_CD = 'OK' THEN 1 ELSE 0 END), 0) AS OK_Cnt,
                ISNULL(SUM(CASE WHEN C.Result_CD = 'NG' THEN 1 ELSE 0 END), 0) AS NG_Cnt
          FROM  dbo.TB_PROCESS P
          LEFT JOIN PROC_COUNTS C ON (C.Process_ID = P.Process_CD OR C.Process_ID = P.Process_ID)
         WHERE  P.Use_YN = 'Y'
         GROUP BY P.Process_CD, P.Process_NM, P.Sequence_NO
         ORDER BY P.Sequence_NO ASC;

        -- Result Set 3: 불량 유형별 점유율 Top 5 (불량 건만 필터링하여 초고속 집계)
        WITH TARGET_PRODUCTS AS (
            SELECT Product_ID FROM dbo.TB_PRODUCT_MASTER WHERE WO_NO = @TargetWO AND Use_YN = 'Y'
        ),
        NG_LIST AS (
            SELECT Error_CD FROM dbo.TB_RESISTANCE_TEST  H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_OIL_INJECTION    H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_THERMAL_STICKING H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_MOLD_SOLDERING   H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_COIL_SOLDERING   H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_BALANCING        H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_SOLDER_AOI       H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_EOL_TEST         H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_NVH_TEST         H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_PIN_BENT_TEST    H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
            UNION ALL SELECT Error_CD FROM dbo.TB_PACKING          H INNER JOIN TARGET_PRODUCTS T ON H.Product_ID = T.Product_ID WHERE H.Use_YN = 'Y' AND H.Result_CD = 'NG' AND ISNULL(H.Error_CD, '') <> ''
        )
        SELECT TOP 5
                N.Error_CD,
                ISNULL(DC.Defect_NM, N.Error_CD) AS Defect_NM,
                COUNT(*)                         AS Defect_Cnt
          FROM NG_LIST N
          LEFT JOIN dbo.TB_DEFECT_CODE DC ON N.Error_CD = DC.Defect_CD
         GROUP BY N.Error_CD, DC.Defect_NM
         ORDER BY Defect_Cnt DESC;
    END
    -- Case B: 전체 현황 조회 (@P_WO_NO IS NULL)
    ELSE
    BEGIN
        -- Result Set 1: KPI
        SELECT  ISNULL(SUM(WO.Plan_QTY), 0)                                     AS Total_Plan_QTY,
                ISNULL(SUM(PM.Good_QTY), 0)                                     AS Total_Good_QTY,
                ISNULL(SUM(PM.Defect_QTY), 0)                                   AS Total_Defect_QTY,
                ISNULL(SUM(PM.WIP_QTY), 0)                                      AS Total_WIP_QTY,
                COUNT(DISTINCT CASE WHEN WO.Status_CD IN ('CFM', 'PRD') THEN WO.WO_NO END) AS Active_WO_Cnt
          FROM  dbo.TB_WORK_ORDER WO
          LEFT JOIN (
            SELECT  WO_NO,
                    SUM(CASE WHEN Result_CD = 'OK' THEN 1 ELSE 0 END)           AS Good_QTY,
                    SUM(CASE WHEN Result_CD = 'NG' THEN 1 ELSE 0 END)           AS Defect_QTY,
                    SUM(CASE WHEN ISNULL(Result_CD, '') = '' THEN 1 ELSE 0 END) AS WIP_QTY
              FROM  dbo.TB_PRODUCT_MASTER
             WHERE  Use_YN = 'Y'
             GROUP  BY WO_NO
          ) PM ON WO.WO_NO = PM.WO_NO
        WHERE WO.Use_YN = 'Y'
          AND WO.Status_CD IN ('CFM', 'PRD', 'CC')
          AND @P_Base_Date BETWEEN CAST(WO.Start_Plan_DT AS DATE) AND CAST(WO.End_Plan_DT AS DATE);

        -- Result Set 2: 공정별 양품/불량 현황
        WITH PROC_COUNTS AS (
            SELECT Process_ID, Result_CD FROM dbo.TB_RESISTANCE_TEST  WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_OIL_INJECTION    WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_THERMAL_STICKING WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_MOLD_SOLDERING   WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_COIL_SOLDERING   WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_BALANCING        WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_SOLDER_AOI       WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_EOL_TEST         WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_NVH_TEST         WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_PIN_BENT_TEST    WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
            UNION ALL SELECT Process_ID, Result_CD FROM dbo.TB_PACKING          WHERE Use_YN = 'Y' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        )
        SELECT  P.Process_CD,
                P.Process_NM,
                ISNULL(SUM(CASE WHEN C.Result_CD = 'OK' THEN 1 ELSE 0 END), 0) AS OK_Cnt,
                ISNULL(SUM(CASE WHEN C.Result_CD = 'NG' THEN 1 ELSE 0 END), 0) AS NG_Cnt
          FROM  dbo.TB_PROCESS P
         LEFT JOIN PROC_COUNTS C ON (C.Process_ID = P.Process_CD OR C.Process_ID = P.Process_ID)
         WHERE P.Use_YN = 'Y'
         GROUP BY P.Process_CD, P.Process_NM, P.Sequence_NO
         ORDER BY P.Sequence_NO ASC;

        -- Result Set 3: 불량 유형별 점유율 Top 5
        WITH NG_LIST AS (
        SELECT Error_CD FROM dbo.TB_RESISTANCE_TEST  WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_OIL_INJECTION    WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_THERMAL_STICKING WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_MOLD_SOLDERING   WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_COIL_SOLDERING   WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_BALANCING        WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_SOLDER_AOI       WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_EOL_TEST         WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_NVH_TEST         WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_PIN_BENT_TEST    WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        UNION ALL SELECT Error_CD FROM dbo.TB_PACKING          WHERE Use_YN = 'Y' AND Result_CD = 'NG' AND ISNULL(Error_CD, '') <> '' AND CAST(ISNULL(Modified_DT, Created_DT) AS DATE) = @P_Base_Date
        )
        SELECT  TOP 5
                N.Error_CD,
                ISNULL(DC.Defect_NM, N.Error_CD) AS Defect_NM,
                COUNT(*)                         AS Defect_Cnt
          FROM  NG_LIST N
          LEFT JOIN dbo.TB_DEFECT_CODE DC ON N.Error_CD = DC.Defect_CD
         GROUP BY N.Error_CD, DC.Defect_NM
         ORDER BY Defect_Cnt DESC;
    END

    -- Result Set 4: 작업지시별 실시간 진척 현황 (공통)
    SELECT  WO.WO_NO                                                        AS WO_NO,
            WO.Model_CD                                                     AS Model_CD,
            ISNULL(M.Model_NM, WO.Model_CD)                                 AS Model_NM,
            WO.Plan_QTY                                                     AS Plan_QTY,
            ISNULL(PM.Good_QTY, 0)                                          AS Good_QTY,
            ISNULL(PM.Defect_QTY, 0)                                        AS Defect_QTY,
            WO.Status_CD                                                    AS Status_CD,
            ISNULL(C_STA.Name, WO.Status_CD)                                AS Status_NM,
            CONVERT(VARCHAR(10), WO.End_Plan_DT, 120)                       AS End_Plan_DT
      FROM  dbo.TB_WORK_ORDER WO
      LEFT JOIN dbo.TB_MODEL M ON WO.Model_CD = M.Model_CD
      LEFT JOIN dbo.TB_COMM_CODE C_STA ON C_STA.Group_CD = 'STA001' AND C_STA.Code = WO.Status_CD
      LEFT JOIN (
        SELECT  WO_NO,
                SUM(CASE WHEN Result_CD = 'OK' THEN 1 ELSE 0 END) AS Good_QTY,
                SUM(CASE WHEN Result_CD = 'NG' THEN 1 ELSE 0 END) AS Defect_QTY
          FROM  dbo.TB_PRODUCT_MASTER
         WHERE  Use_YN = 'Y'
         GROUP BY WO_NO
        ) PM ON WO.WO_NO = PM.WO_NO
     WHERE  WO.Use_YN = 'Y'
       AND  WO.Status_CD IN ('PRD', 'CFM', 'CC')
     ORDER BY
        CASE WO.Status_CD WHEN 'PRD' THEN 1 WHEN 'CFM' THEN 2 ELSE 3 END ASC,
        WO.End_Plan_DT ASC,
        WO.WO_NO ASC;
END;
GO