-- ============================================================================
-- Database: DB_INCAR_FCA (Microsoft SQL Server 2022)
-- Description: Dashboard & Product Traceability Test Sample Data (120 Products)
-- ============================================================================

USE [DB_INCAR_FCA];
GO

SET NOCOUNT ON;

DECLARE @Today      DATETIME2(0) = SYSUTCDATETIME();
DECLARE @TodayStr   VARCHAR(8)   = CONVERT(VARCHAR(8), @Today, 112);
DECLARE @StartPlan  DATETIME2(0) = DATEADD(HOUR, -6, @Today);
DECLARE @EndPlan    DATETIME2(0) = DATEADD(HOUR, 12, @Today);

BEGIN TRANSACTION;
BEGIN TRY

    -- =========================================================================
    -- 1. 공통코드 (상태코드 STA001, 판정코드 RET001)
    -- =========================================================================
    MERGE dbo.TB_GROUP_COMM_CODE AS T
    USING (VALUES 
        ('STA001', N'작업지시상태'),
        ('RET001', N'검사판정결과')
    ) AS S (Group_CD, Group_NM)
    ON T.Group_CD = S.Group_CD
    WHEN NOT MATCHED THEN
        INSERT (Group_CD, Group_NM, Use_YN, Created_By, Created_DT)
        VALUES (S.Group_CD, S.Group_NM, 'Y', 'SYSTEM', @Today);

    MERGE dbo.TB_COMM_CODE AS T
    USING (VALUES 
        ('STA001', 'REG', N'등록',   1),
        ('STA001', 'CFM', N'확정',   2),
        ('STA001', 'PRD', N'생산중', 3),
        ('STA001', 'CC',  N'완료',   4),
        ('STA001', 'CN',  N'취소',   5),
        ('RET001', 'OK',  N'양품',   1),
        ('RET001', 'NG',  N'불량',   2)
    ) AS S (Group_CD, Code, Name, Disp_NO)
    ON T.Group_CD = S.Group_CD AND T.Code = S.Code
    WHEN NOT MATCHED THEN
        INSERT (Group_CD, Code, Name, Disp_NO, Use_YN, Created_By, Created_DT)
        VALUES (S.Group_CD, S.Code, S.Name, S.Disp_NO, 'Y', 'SYSTEM', @Today);

    -- =========================================================================
    -- 2. 모델 마스터 (2종)
    -- =========================================================================
    MERGE dbo.TB_MODEL AS T
    USING (VALUES 
        ('FCA-M100', N'FCA 액추에이터 Gen1', 'ACT', 'BLK', 'R01'),
        ('FCA-M200', N'FCA 쿨링팬 모터 Pro', 'FAN', 'SLV', 'R02')
    ) AS S (Model_CD, Model_NM, Model_Type, Color_CD, Model_Revision)
    ON T.Model_CD = S.Model_CD
    WHEN NOT MATCHED THEN
        INSERT (Model_CD, Model_NM, Model_Type, Color_CD, Model_Revision, Effective_From_DT, Use_YN, Created_By, Created_DT)
        VALUES (S.Model_CD, S.Model_NM, S.Model_Type, S.Color_CD, S.Model_Revision, DATEADD(DAY, -30, @Today), 'Y', 'SYSTEM', @Today);

    -- =========================================================================
    -- 3. 11개 표준 공정 마스터 (TB_PROCESS)
    -- =========================================================================
    MERGE dbo.TB_PROCESS AS T
    USING (VALUES 
        ('P100',  '100',  'TEST', N'저항 검사',       'TB_RESISTANCE_TEST',  1,  'Y', 12),
        ('P200',  '200',  'ASSY', N'오일 주입',       'TB_OIL_INJECTION',    2,  'Y', 15),
        ('P300',  '300',  'ASSY', N'열 융착',         'TB_THERMAL_STICKING', 3,  'Y', 18),
        ('P330',  '330',  'ASSY', N'몰드 납땜',       'TB_MOLD_SOLDERING',   4,  'Y', 20),
        ('P400',  '400',  'ASSY', N'코일 납땜',       'TB_COIL_SOLDERING',   5,  'Y', 20),
        ('P530',  '530',  'TEST', N'밸런싱',          'TB_BALANCING',        6,  'Y', 25),
        ('P800',  '800',  'TEST', N'납땜 AOI',        'TB_SOLDER_AOI',       7,  'Y', 14),
        ('P1100', '1100', 'TEST', N'EOL 검사',        'TB_EOL_TEST',         8,  'Y', 30),
        ('P1200', '1200', 'TEST', N'NVH 검사',        'TB_NVH_TEST',         9,  'Y', 22),
        ('P1300', '1300', 'TEST', N'핀 휘어짐 검사',  'TB_PIN_BENT_TEST',    10, 'Y', 10),
        ('P1500', '1500', 'PACK', N'포장',            'TB_PACKING',          11, 'Y', 15)
    ) AS S (Process_ID, Process_CD, Process_Type_CD, Process_NM, Use_Table_NM, Sequence_NO, Inspection_YN, STD_Cycle_Time)
    ON T.Process_ID = S.Process_ID
    WHEN NOT MATCHED THEN
        INSERT (Process_ID, Process_CD, Process_Type_CD, Process_NM, Use_Table_NM, Sequence_NO, Inspection_YN, STD_Cycle_Time, Use_YN, Created_By, Created_DT)
        VALUES (S.Process_ID, S.Process_CD, S.Process_Type_CD, S.Process_NM, S.Use_Table_NM, S.Sequence_NO, S.Inspection_YN, S.STD_Cycle_Time, 'Y', 'SYSTEM', @Today);

    -- =========================================================================
    -- 4. 불량 코드 5종 (TB_DEFECT_CODE)
    -- =========================================================================
    MERGE dbo.TB_DEFECT_CODE AS T
    USING (VALUES 
        ('DEF01', N'코일 저항 규격 이탈',   'ELEC', 'P100',  'MAJ'),
        ('DEF02', N'냉납 및 납땜 쇼트',     'SOLD', 'P800',  'CRI'),
        ('DEF03', N'임펠러 밸런싱 초과',    'MECH', 'P530',  'MAJ'),
        ('DEF04', N'EOL 전류/RPM 이상',     'FUNC', 'P1100', 'CRI'),
        ('DEF05', N'소음/진동(NVH) 불량',   'NOIS', 'P1200', 'MIN')
    ) AS S (Defect_CD, Defect_NM, Defect_Type_CD, Process_ID, Severity_CD)
    ON T.Defect_CD = S.Defect_CD
    WHEN NOT MATCHED THEN
        INSERT (Defect_CD, Defect_NM, Defect_Type_CD, Process_ID, Severity_CD, Use_YN, Created_By, Created_DT)
        VALUES (S.Defect_CD, S.Defect_NM, S.Defect_Type_CD, S.Process_ID, S.Severity_CD, 'Y', 'SYSTEM', @Today);

    -- =========================================================================
    -- 5. 작업지시 3건 & LOT 3건 생성
    -- =========================================================================
    DECLARE @WO1 VARCHAR(20) = 'WO-' + @TodayStr + '-0001';
    DECLARE @WO2 VARCHAR(20) = 'WO-' + @TodayStr + '-0002';
    DECLARE @WO3 VARCHAR(20) = 'WO-' + @TodayStr + '-0003';

    DECLARE @LOT1 VARCHAR(20) = 'LOT-' + @TodayStr + '-0001';
    DECLARE @LOT2 VARCHAR(20) = 'LOT-' + @TodayStr + '-0002';
    DECLARE @LOT3 VARCHAR(20) = 'LOT-' + @TodayStr + '-0003';

    DELETE FROM dbo.TB_WORK_ORDER WHERE WO_NO IN (@WO1, @WO2, @WO3);
    DELETE FROM dbo.TB_LOT_MASTER WHERE Lot_NO IN (@LOT1, @LOT2, @LOT3);

    INSERT INTO dbo.TB_WORK_ORDER (WO_NO, Model_CD, Source_Type_CD, Ext_Order_NO, Plan_QTY, Start_Plan_DT, End_Plan_DT, Approve_DT, Status_CD, Good_QTY, Defect_QTY, Completion_QTY, Use_YN, Created_By, Created_DT)
    VALUES 
        (@WO1, 'FCA-M100', 'MANUAL', 'ORD-2026-8801', 70, @StartPlan, @EndPlan, @StartPlan, 'PRD', 58, 7, 65, 'Y', 'admin', @StartPlan),
        (@WO2, 'FCA-M200', 'MANUAL', 'ORD-2026-8802', 50, @StartPlan, @EndPlan, @StartPlan, 'PRD', 37, 8, 45, 'Y', 'admin', @StartPlan),
        (@WO3, 'FCA-M100', 'MANUAL', 'ORD-2026-8803', 30, @StartPlan, DATEADD(DAY, 1, @EndPlan), @Today, 'CFM', 0, 0, 0, 'Y', 'admin', @Today);

    INSERT INTO dbo.TB_LOT_MASTER (Lot_NO, WO_NO, Plan_QTY, Start_DT, End_DT, Good_QTY, Defect_QTY, Completion_QTY, Status_CD, Use_YN, Created_By, Created_DT)
    VALUES 
        (@LOT1, @WO1, 70, @StartPlan, @EndPlan, 58, 7, 65, 'PRD', 'Y', 'admin', @StartPlan),
        (@LOT2, @WO2, 50, @StartPlan, @EndPlan, 37, 8, 45, 'PRD', 'Y', 'admin', @StartPlan),
        (@LOT3, @WO3, 30, @StartPlan, DATEADD(DAY, 1, @EndPlan), 0, 0, 0, 'REG', 'Y', 'admin', @Today);

    -- =========================================================================
    -- 6. 제품 120개 및 11개 공정 측정 이력 생성 (재검사 NCount=2 포함)
    -- =========================================================================
    DECLARE @i INT = 1;
    DECLARE @ProdID     VARCHAR(20);
    DECLARE @CurWO      VARCHAR(20);
    DECLARE @CurLot     VARCHAR(20);
    DECLARE @StatorBC   VARCHAR(30);
    DECLARE @PcbBC      VARCHAR(30);
    DECLARE @ProdLabel  VARCHAR(30);
    DECLARE @HousingSN  VARCHAR(30);
    DECLARE @ImpellerSN VARCHAR(30);
    DECLARE @BaseTime   DATETIME2(0);
    DECLARE @MaxStep    INT;
    DECLARE @FinalRes   VARCHAR(5);
    DECLARE @FinalErr   VARCHAR(5);
    DECLARE @FinalProc  VARCHAR(10);
    DECLARE @ProcState  VARCHAR(5);
    DECLARE @SeqStr     VARCHAR(4);
    DECLARE @InspID     VARCHAR(20);

    -- 기존 샘플 데이터 초기화
    DELETE FROM dbo.TB_PRODUCT_MASTER WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_RESISTANCE_TEST WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_OIL_INJECTION WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_THERMAL_STICKING WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_MOLD_SOLDERING WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_COIL_SOLDERING WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_BALANCING WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_SOLDER_AOI WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_EOL_TEST WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_NVH_TEST WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_PIN_BENT_TEST WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';
    DELETE FROM dbo.TB_PACKING WHERE Product_ID LIKE 'PRD-' + @TodayStr + '-%';

    WHILE @i <= 120
    BEGIN
        SET @SeqStr     = RIGHT('0000' + CAST(@i AS VARCHAR(4)), 4);
        SET @ProdID     = 'PRD-' + @TodayStr + '-' + @SeqStr;
        SET @CurWO      = CASE WHEN @i <= 70 THEN @WO1 ELSE @WO2 END;
        SET @CurLot     = CASE WHEN @i <= 70 THEN @LOT1 ELSE @LOT2 END;
        SET @StatorBC   = 'ST-' + @TodayStr + '-' + @SeqStr;
        SET @PcbBC      = 'PCB-' + @TodayStr + '-' + @SeqStr;
        SET @ProdLabel  = 'LBL-' + @TodayStr + '-' + @SeqStr;
        SET @HousingSN  = 'HSG-' + @TodayStr + '-' + @SeqStr;
        SET @ImpellerSN = 'IMP-' + @TodayStr + '-' + @SeqStr;
        SET @BaseTime   = DATEADD(MINUTE, -300 + (@i * 2), @Today);

        -- 시나리오 분기:
        -- 1~85번: 전 공정(11단계) 완주 양품(OK)
        -- 86~95번: EOL(8단계) 1차 NG 후 재검사(NCount=2) OK 통과 및 포장 완료
        -- 96~110번: 각 공정 불량(NG) 발생 제품 (15개)
        -- 111~120번: 현재 라인 진행중인 재공품(WIP) (10개)
        IF @i <= 95
        BEGIN
            SET @MaxStep   = 11;
            SET @FinalRes  = 'OK';
            SET @FinalErr  = NULL;
            SET @FinalProc = '1500';
            SET @ProcState = 'DONE';
        END
        ELSE IF @i <= 110
        BEGIN
            SET @FinalRes  = 'NG';
            SET @ProcState = 'HOLD';
            IF @i % 5 = 1      BEGIN SET @MaxStep = 1; SET @FinalProc = '100';  SET @FinalErr = 'DEF01'; END
            ELSE IF @i % 5 = 2 BEGIN SET @MaxStep = 7; SET @FinalProc = '800';  SET @FinalErr = 'DEF02'; END
            ELSE IF @i % 5 = 3 BEGIN SET @MaxStep = 6; SET @FinalProc = '530';  SET @FinalErr = 'DEF03'; END
            ELSE IF @i % 5 = 4 BEGIN SET @MaxStep = 8; SET @FinalProc = '1100'; SET @FinalErr = 'DEF04'; END
            ELSE               BEGIN SET @MaxStep = 9; SET @FinalProc = '1200'; SET @FinalErr = 'DEF05'; END
        END
        ELSE
        BEGIN
            SET @FinalRes  = NULL;
            SET @FinalErr  = NULL;
            SET @ProcState = 'RUN';
            SET @MaxStep   = (@i % 6) + 2; -- 2~7단계 진행중
            SET @FinalProc = CASE @MaxStep WHEN 2 THEN '200' WHEN 3 THEN '300' WHEN 4 THEN '330' WHEN 5 THEN '400' WHEN 6 THEN '530' ELSE '800' END;
        END

        -- Step 1: 저항 검사 (100)
        IF @MaxStep >= 1
        BEGIN
            SET @InspID = 'I100-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_RESISTANCE_TEST (Inspection_ID, Product_ID, Process_ID, Resistance, NCount, Start_DT, End_DT, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '100',
                    CASE WHEN @MaxStep = 1 AND @FinalRes = 'NG' THEN '4.85' ELSE CAST(ROUND(1.80 + (@i % 25) * 0.01, 2) AS VARCHAR(10)) END,
                    '1', CONVERT(VARCHAR(8), @BaseTime, 108), CONVERT(VARCHAR(8), DATEADD(SECOND, 12, @BaseTime), 108),
                    CASE WHEN @MaxStep = 1 AND @FinalRes = 'NG' THEN 'NG' ELSE 'OK' END,
                    CASE WHEN @MaxStep = 1 AND @FinalRes = 'NG' THEN 'DEF01' ELSE NULL END,
                    'Y', 'PLC_01', @BaseTime);
        END

        -- Step 2: 오일 주입 (200)
        IF @MaxStep >= 2
        BEGIN
            SET @InspID = 'I200-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_OIL_INJECTION (Inspection_ID, Product_ID, Process_ID, Oil_Weight, Bearing_Hight, Oil_Cap_Hight, NCount, Start_DT, End_DT, Result_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '200', '125.4', '8.12', '2.05', '1',
                    CONVERT(VARCHAR(8), DATEADD(MINUTE, 2, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 2, DATEADD(SECOND, 15, @BaseTime)), 108),
                    'OK', 'Y', 'PLC_02', DATEADD(MINUTE, 2, @BaseTime));
        END

        -- Step 3: 열 융착 (300)
        IF @MaxStep >= 3
        BEGIN
            SET @InspID = 'I300-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_THERMAL_STICKING (Inspection_ID, Product_ID, Process_ID, PCB_Barcode, Welding_Time, Welding_TEMP, NCount, Start_DT, End_DT, Result_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '300', @PcbBC, '4.5', '245.0', '1',
                    CONVERT(VARCHAR(8), DATEADD(MINUTE, 4, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 4, DATEADD(SECOND, 18, @BaseTime)), 108),
                    'OK', 'Y', 'PLC_03', DATEADD(MINUTE, 4, @BaseTime));
        END

        -- Step 4: 몰드 납땜 (330)
        IF @MaxStep >= 4
        BEGIN
            SET @InspID = 'I330-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_MOLD_SOLDERING (Inspection_ID, Product_ID, Process_ID, PCB_Barcode, Soldering, NCount, Start_DT, End_DT, Result_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '330', @PcbBC, 'OK', '1',
                    CONVERT(VARCHAR(8), DATEADD(MINUTE, 6, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 6, DATEADD(SECOND, 20, @BaseTime)), 108),
                    'OK', 'Y', 'PLC_04', DATEADD(MINUTE, 6, @BaseTime));
        END

        -- Step 5: 코일 납땜 (400)
        IF @MaxStep >= 5
        BEGIN
            SET @InspID = 'I400-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_COIL_SOLDERING (Inspection_ID, Product_ID, Process_ID, Soldering, NCount, Start_DT, End_DT, Result_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '400', 'OK', '1',
                    CONVERT(VARCHAR(8), DATEADD(MINUTE, 8, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 8, DATEADD(SECOND, 20, @BaseTime)), 108),
                    'OK', 'Y', 'PLC_05', DATEADD(MINUTE, 8, @BaseTime));
        END

        -- Step 6: 밸런싱 (530)
        IF @MaxStep >= 6
        BEGIN
            SET @InspID = 'I530-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_BALANCING (Inspection_ID, Product_ID, Process_ID, Impeller_SN, Balance_Amount, NCount, Start_DT, End_DT, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '530', @ImpellerSN,
                    CASE WHEN @MaxStep = 6 AND @FinalRes = 'NG' THEN '14.8' ELSE '2.1' END,
                    '1', CONVERT(VARCHAR(8), DATEADD(MINUTE, 10, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 10, DATEADD(SECOND, 25, @BaseTime)), 108),
                    CASE WHEN @MaxStep = 6 AND @FinalRes = 'NG' THEN 'NG' ELSE 'OK' END,
                    CASE WHEN @MaxStep = 6 AND @FinalRes = 'NG' THEN 'DEF03' ELSE NULL END,
                    'Y', 'PLC_06', DATEADD(MINUTE, 10, @BaseTime));
        END

        -- Step 7: 납땜 AOI (800)
        IF @MaxStep >= 7
        BEGIN
            SET @InspID = 'I800-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_SOLDER_AOI (Inspection_ID, Product_ID, Process_ID, Housing_SN, Soldering, NCount, Start_DT, End_DT, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '800', @HousingSN,
                    CASE WHEN @MaxStep = 7 AND @FinalRes = 'NG' THEN 'NG' ELSE 'OK' END,
                    '1', CONVERT(VARCHAR(8), DATEADD(MINUTE, 12, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 12, DATEADD(SECOND, 14, @BaseTime)), 108),
                    CASE WHEN @MaxStep = 7 AND @FinalRes = 'NG' THEN 'NG' ELSE 'OK' END,
                    CASE WHEN @MaxStep = 7 AND @FinalRes = 'NG' THEN 'DEF02' ELSE NULL END,
                    'Y', 'AOI_01', DATEADD(MINUTE, 12, @BaseTime));
        END

        -- Step 8: EOL 검사 (1100) - 86~95번 제품은 1차 NG + 2차 재검사(NCount=2) OK 기록!
        IF @MaxStep >= 8
        BEGIN
            IF @i BETWEEN 86 AND 95
            BEGIN
                -- 1차 불량 이력 (NCount = 1)
                INSERT INTO dbo.TB_EOL_TEST (Inspection_ID, Product_ID, Process_ID, Voltage, ICurrent, RPM, Thermistor_R, NCount, Start_DT, End_DT, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
                VALUES ('I1100-' + @SeqStr + '-1', @ProdID, '1100', '12010', '1980', '2100', '10020', '1',
                        CONVERT(VARCHAR(8), DATEADD(MINUTE, 14, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 14, DATEADD(SECOND, 30, @BaseTime)), 108),
                        'NG', 'DEF04', 'Y', 'EOL_01', DATEADD(MINUTE, 14, @BaseTime));

                -- 2차 재검사 합격 이력 (NCount = 2)
                SET @InspID = 'I1100-' + @SeqStr + '-2';
                INSERT INTO dbo.TB_EOL_TEST (Inspection_ID, Product_ID, Process_ID, Voltage, ICurrent, RPM, Thermistor_R, NCount, Start_DT, End_DT, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
                VALUES (@InspID, @ProdID, '1100', '12005', '1420', '3450', '9980', '2',
                        CONVERT(VARCHAR(8), DATEADD(MINUTE, 16, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 16, DATEADD(SECOND, 30, @BaseTime)), 108),
                        'OK', NULL, 'Y', 'EOL_01', DATEADD(MINUTE, 16, @BaseTime));
            END
            ELSE
            BEGIN
                SET @InspID = 'I1100-' + @SeqStr + '-1';
                INSERT INTO dbo.TB_EOL_TEST (Inspection_ID, Product_ID, Process_ID, Voltage, ICurrent, RPM, Thermistor_R, NCount, Start_DT, End_DT, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
                VALUES (@InspID, @ProdID, '1100', '12000',
                        CASE WHEN @MaxStep = 8 AND @FinalRes = 'NG' THEN '2150' ELSE '1410' END,
                        CASE WHEN @MaxStep = 8 AND @FinalRes = 'NG' THEN '1950' ELSE '3480' END,
                        '10000', '1',
                        CONVERT(VARCHAR(8), DATEADD(MINUTE, 14, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 14, DATEADD(SECOND, 30, @BaseTime)), 108),
                        CASE WHEN @MaxStep = 8 AND @FinalRes = 'NG' THEN 'NG' ELSE 'OK' END,
                        CASE WHEN @MaxStep = 8 AND @FinalRes = 'NG' THEN 'DEF04' ELSE NULL END,
                        'Y', 'EOL_01', DATEADD(MINUTE, 14, @BaseTime));
            END
        END

        -- Step 9: NVH 검사 (1200)
        IF @MaxStep >= 9
        BEGIN
            SET @InspID = 'I1200-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_NVH_TEST (Inspection_ID, Product_ID, Process_ID, NCount, Start_DT, End_DT, Result_CD, Error_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '1200', '1',
                    CONVERT(VARCHAR(8), DATEADD(MINUTE, 18, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 18, DATEADD(SECOND, 22, @BaseTime)), 108),
                    CASE WHEN @MaxStep = 9 AND @FinalRes = 'NG' THEN 'NG' ELSE 'OK' END,
                    CASE WHEN @MaxStep = 9 AND @FinalRes = 'NG' THEN 'DEF05' ELSE NULL END,
                    'Y', 'NVH_01', DATEADD(MINUTE, 18, @BaseTime));
        END

        -- Step 10: 핀 휘어짐 검사 (1300)
        IF @MaxStep >= 10
        BEGIN
            SET @InspID = 'I1300-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_PIN_BENT_TEST (Inspection_ID, Product_ID, Process_ID, NCount, Start_DT, End_DT, Result_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '1300', '1',
                    CONVERT(VARCHAR(8), DATEADD(MINUTE, 20, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 20, DATEADD(SECOND, 10, @BaseTime)), 108),
                    'OK', 'Y', 'VIS_01', DATEADD(MINUTE, 20, @BaseTime));
        END

        -- Step 11: 포장 (1500)
        IF @MaxStep >= 11
        BEGIN
            SET @InspID = 'I1500-' + @SeqStr + '-1';
            INSERT INTO dbo.TB_PACKING (Inspection_ID, Product_ID, Process_ID, Product_QTY, Packing_Weight, NCount, Start_DT, End_DT, Result_CD, Use_YN, Created_By, Created_DT)
            VALUES (@InspID, @ProdID, '1500', '1', '0.48', '1',
                    CONVERT(VARCHAR(8), DATEADD(MINUTE, 22, @BaseTime), 108), CONVERT(VARCHAR(8), DATEADD(MINUTE, 22, DATEADD(SECOND, 15, @BaseTime)), 108),
                    'OK', 'Y', 'PACK_01', DATEADD(MINUTE, 22, @BaseTime));
        END

        -- 제품 마스터 (TB_PRODUCT_MASTER) 등록
        INSERT INTO dbo.TB_PRODUCT_MASTER (
            Inspection_ID, Product_ID, WO_NO, Lot_NO,
            Stator_Barcode, PCB_Barcode, Product_Label, Housing_SN, Impeller_SN,
            Process_ID, Process_State, Result_CD, Error_CD, Use_YN, Created_By, Created_DT, Modified_DT
        ) VALUES (
            @InspID, @ProdID, @CurWO, @CurLot,
            @StatorBC,
            CASE WHEN @MaxStep >= 3 THEN @PcbBC ELSE NULL END,
            CASE WHEN @MaxStep >= 11 THEN @ProdLabel ELSE NULL END,
            CASE WHEN @MaxStep >= 7 THEN @HousingSN ELSE NULL END,
            CASE WHEN @MaxStep >= 6 THEN @ImpellerSN ELSE NULL END,
            @FinalProc, @ProcState, @FinalRes, @FinalErr, 'Y', 'admin', @BaseTime, DATEADD(MINUTE, @MaxStep * 2, @BaseTime)
        );

        SET @i = @i + 1;
    END

    COMMIT TRANSACTION;
    PRINT N'샘플 데이터 120건 및 재검사 이력 생성이 완료되었습니다.';

END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- 생성된 대시보드 데이터 즉시 확인
EXEC dbo.USP_GET_DASHBOARD_SUMMARY;
GO
