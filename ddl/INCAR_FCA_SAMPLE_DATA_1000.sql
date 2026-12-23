-- ============================================================================
-- Database: DB_INCAR_FCA (Microsoft SQL Server 2022)
-- Description: AMOMES production scenario sample data (1,000 products)
-- Scope: Development and validation databases only
-- ============================================================================

USE [DB_INCAR_FCA];
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @Batch_ID VARCHAR(20) = 'SAMP-1000';
    DECLARE @Today DATETIME2(0) = SYSUTCDATETIME();
    DECLARE @Day_Start DATETIME2(0) = CONVERT(DATETIME2(0), CONVERT(DATE, @Today));
    DECLARE @Available_Seconds INT = CASE
        WHEN DATEDIFF(SECOND, @Day_Start, @Today) > 1440
            THEN DATEDIFF(SECOND, @Day_Start, @Today) - 1440
        ELSE 0
    END;
    DECLARE @Plan_Start DATETIME2(0) = DATEADD(DAY, -2, @Today);
    DECLARE @Plan_End DATETIME2(0) = DATEADD(DAY, 2, @Today);

    -- -----------------------------------------------------------------------
    -- 1. Recreate only this sample batch.
    -- -----------------------------------------------------------------------
    DELETE FROM dbo.TB_AUDIT_HISTORY
     WHERE Request_ID IN (
         SELECT Request_ID
           FROM dbo.TB_PROCESS_EXECUTION
          WHERE Product_ID LIKE @Batch_ID + '-%'
            AND Request_ID IS NOT NULL
     );

    DELETE FROM dbo.TB_INSPECTION_RESULT
     WHERE Execution_ID IN (
         SELECT Execution_ID
           FROM dbo.TB_PROCESS_EXECUTION
          WHERE Product_ID LIKE @Batch_ID + '-%'
     );

    DELETE FROM dbo.TB_PROCESS_EXECUTION
     WHERE Product_ID LIKE @Batch_ID + '-%';

    DELETE FROM dbo.TB_RESISTANCE_TEST WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_OIL_INJECTION WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_THERMAL_STICKING WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_MOLD_SOLDERING WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_COIL_SOLDERING WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_BALANCING WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_SOLDER_AOI WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_EOL_TEST WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_NVH_TEST WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_PIN_BENT_TEST WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_PACKING WHERE Product_ID LIKE @Batch_ID + '-%';

    DELETE FROM dbo.TB_PRODUCT_MASTER WHERE Product_ID LIKE @Batch_ID + '-%';
    DELETE FROM dbo.TB_DOWNTIME WHERE WO_NO LIKE 'WO-' + @Batch_ID + '-%';
    DELETE FROM dbo.TB_LOT_MASTER WHERE Lot_NO LIKE 'LOT-' + @Batch_ID + '-%';
    DELETE FROM dbo.TB_WORK_ORDER WHERE WO_NO LIKE 'WO-' + @Batch_ID + '-%';

    -- -----------------------------------------------------------------------
    -- 2. Sample master data required by the production scenario.
    -- -----------------------------------------------------------------------
    MERGE dbo.TB_PROCESS_ROUTE_DETAIL AS Target
    USING (
        VALUES
            ('PR-FCAA-R01', '100',  1,  'Y', NULL,    'LINE-A', 'Y'),
            ('PR-FCAA-R01', '200',  2,  'Y', '100',   'LINE-A', 'Y'),
            ('PR-FCAA-R01', '300',  3,  'Y', '200',   'LINE-A', 'Y'),
            ('PR-FCAA-R01', '330',  4,  'Y', '300',   'LINE-A', 'Y'),
            ('PR-FCAA-R01', '400',  5,  'Y', '330',   'LINE-A', 'Y'),
            ('PR-FCAA-R01', '530',  6,  'Y', '400',   'LINE-A', 'Y'),
            ('PR-FCAA-R01', '800',  7,  'Y', '530',   'LINE-A', 'Y'),
            ('PR-FCAA-R01', '1100', 8,  'Y', '800',   'LINE-A', 'Y'),
            ('PR-FCAA-R01', '1200', 9,  'Y', '1100',  'LINE-A', 'Y'),
            ('PR-FCAA-R01', '1300', 10, 'Y', '1200',  'LINE-A', 'Y'),
            ('PR-FCAA-R01', '1500', 11, 'Y', '1300',  'LINE-A', 'Y'),
            ('PR-FCAB-R01', '100',  1,  'Y', NULL,    'LINE-B', 'Y'),
            ('PR-FCAB-R01', '200',  2,  'Y', '100',   'LINE-B', 'Y'),
            ('PR-FCAB-R01', '300',  3,  'Y', '200',   'LINE-B', 'Y'),
            ('PR-FCAB-R01', '330',  4,  'Y', '300',   'LINE-B', 'Y'),
            ('PR-FCAB-R01', '400',  5,  'Y', '330',   'LINE-B', 'Y'),
            ('PR-FCAB-R01', '530',  6,  'Y', '400',   'LINE-B', 'Y'),
            ('PR-FCAB-R01', '800',  7,  'Y', '530',   'LINE-B', 'Y'),
            ('PR-FCAB-R01', '1100', 8,  'Y', '800',   'LINE-B', 'Y'),
            ('PR-FCAB-R01', '1200', 9,  'Y', '1100',  'LINE-B', 'Y'),
            ('PR-FCAB-R01', '1300', 10, 'Y', '1200',  'LINE-B', 'Y'),
            ('PR-FCAB-R01', '1500', 11, 'Y', '1300',  'LINE-B', 'Y')
    ) AS Source (
        Route_ID, Process_CD, Sequence_NO, Required_YN,
        PreProcess_CD, Line_NO, Use_YN
    )
    ON Target.Route_ID = Source.Route_ID
       AND Target.Sequence_NO = Source.Sequence_NO
       AND Target.Line_NO = Source.Line_NO
    WHEN MATCHED THEN
        UPDATE SET
            Process_CD = Source.Process_CD,
            Required_YN = Source.Required_YN,
            PreProcess_CD = Source.PreProcess_CD,
            Inspection_YN = 'Y',
            STD_Cycle_Time = 10,
            Rework_Allowed_YN = 'Y',
            Use_YN = Source.Use_YN,
            Modified_By = 'SAMPLE',
            Modified_DT = @Today
    WHEN NOT MATCHED THEN
        INSERT (
            RouteD_ID, Route_ID, Process_CD, Process_NM, Sequence_NO,
            Required_YN, Inspection_YN, PreProcess_CD, Line_NO,
            STD_Cycle_Time, Rework_Allowed_YN, Use_YN,
            Created_By, Created_DT
        )
        VALUES (
            CONCAT('RD-', LEFT(Source.Route_ID, 8), '-', RIGHT('00' + CAST(Source.Sequence_NO AS VARCHAR(2)), 2)),
            Source.Route_ID,
            Source.Process_CD,
            CASE Source.Process_CD
                WHEN '100' THEN N'Resistance Test'
                WHEN '200' THEN N'Oil Injection'
                WHEN '300' THEN N'Thermal Sticking'
                WHEN '330' THEN N'Mold Soldering'
                WHEN '400' THEN N'Coil Soldering'
                WHEN '530' THEN N'Balancing'
                WHEN '800' THEN N'Solder AOI'
                WHEN '1100' THEN N'EOL Test'
                WHEN '1200' THEN N'NVH Test'
                WHEN '1300' THEN N'PIN Bent Test'
                ELSE N'Packing'
            END,
            Source.Sequence_NO,
            Source.Required_YN,
            'Y',
            Source.PreProcess_CD,
            Source.Line_NO,
            10,
            'Y',
            Source.Use_YN,
            'SAMPLE',
            @Today
        );

    MERGE dbo.TB_INSPECTION_ITEM AS Target
    USING (
        VALUES
            ('I-RESIST', 'RESIST', N'저항값', 'Resistance', 'NUMERIC', 'OHM', 2),
            ('I-OIL', 'OILWG', N'오일 무게', 'Oil_Weight', 'NUMERIC', 'MG', 1),
            ('I-WELD', 'WELD', N'접합 조건', 'Welding', 'NUMERIC', 'SEC', 1),
            ('I-MOLD', 'MOLD', N'몰드 납땜', 'Soldering', 'TEXT', 'CODE', 0),
            ('I-COIL', 'COIL', N'코일 납땜', 'Soldering', 'TEXT', 'CODE', 0),
            ('I-BALANCE', 'BALANCE', N'밸런싱값', 'Balance_Amount', 'NUMERIC', 'MG', 2),
            ('I-AOI', 'AOI', N'AOI 판정', 'Soldering', 'TEXT', 'CODE', 0),
            ('I-EOL', 'EOL', N'EOL 전기값', 'EOL_Result', 'NUMERIC', 'VOLT', 2),
            ('I-NVH', 'NVH', N'NVH 판정', 'NVH_Result', 'TEXT', 'CODE', 0),
            ('I-PIN', 'PINBENT', N'핀 휘어짐', 'Pin_Bent', 'TEXT', 'CODE', 0),
            ('I-PACK', 'PACK', N'포장 수량', 'Product_QTY', 'NUMERIC', 'EA', 0)
    ) AS Source (
        Inspection_Item_ID, Inspection_Item_CD, Inspection_Item_NM,
        Attribute_NM, Data_Type_CD, UOM_CD, Decimal_Place
    )
    ON Target.Inspection_Item_ID = Source.Inspection_Item_ID
    WHEN MATCHED THEN
        UPDATE SET
            Inspection_Item_CD = Source.Inspection_Item_CD,
            Inspection_Item_NM = Source.Inspection_Item_NM,
            Attribute_NM = Source.Attribute_NM,
            Data_Type_CD = Source.Data_Type_CD,
            UOM_CD = Source.UOM_CD,
            Decimal_Place = Source.Decimal_Place,
            Use_YN = 'Y',
            Modified_By = 'SAMPLE',
            Modified_DT = @Today
    WHEN NOT MATCHED THEN
        INSERT (
            Inspection_Item_ID, Inspection_Item_CD, Inspection_Item_NM,
            Attribute_NM, Data_Type_CD, UOM_CD, Decimal_Place,
            Use_YN, Created_By, Created_DT
        )
        VALUES (
            Source.Inspection_Item_ID, Source.Inspection_Item_CD,
            Source.Inspection_Item_NM, Source.Attribute_NM,
            Source.Data_Type_CD, Source.UOM_CD, Source.Decimal_Place,
            'Y', 'SAMPLE', @Today
        );

    MERGE dbo.TB_INSPECTION_SPEC AS Target
    USING (
        SELECT
            CONCAT('S-', Model_CD, RIGHT(Process_ID, 4)) AS Inspection_Spec_ID,
            Item_ID,
            Model_CD,
            Process_ID,
            Lower_Limit,
            Upper_Limit,
            Target_Value
        FROM (
            VALUES
                ('FCAA', 'I-RESIST', 'FCA0100', '1.70', '2.30', '2.00'),
                ('FCAA', 'I-OIL', 'FCA0200', '120.0', '130.0', '125.0'),
                ('FCAA', 'I-WELD', 'FCA0300', '4.0', '5.0', '4.5'),
                ('FCAA', 'I-MOLD', 'FCA0330', NULL, NULL, 'OK'),
                ('FCAA', 'I-COIL', 'FCA0400', NULL, NULL, 'OK'),
                ('FCAA', 'I-BALANCE', 'FCA0530', '0.0', '5.0', '2.0'),
                ('FCAA', 'I-AOI', 'FCA0800', NULL, NULL, 'OK'),
                ('FCAA', 'I-EOL', 'FCA1100', '12.0', '12.5', '12.2'),
                ('FCAA', 'I-NVH', 'FCA1200', NULL, NULL, 'OK'),
                ('FCAA', 'I-PIN', 'FCA1300', NULL, NULL, 'OK'),
                ('FCAA', 'I-PACK', 'FCA1500', '1.0', '1.0', '1.0'),
                ('FCAB', 'I-RESIST', 'FCA0100', '1.75', '2.35', '2.05'),
                ('FCAB', 'I-OIL', 'FCA0200', '121.0', '131.0', '126.0'),
                ('FCAB', 'I-WELD', 'FCA0300', '4.0', '5.0', '4.5'),
                ('FCAB', 'I-MOLD', 'FCA0330', NULL, NULL, 'OK'),
                ('FCAB', 'I-COIL', 'FCA0400', NULL, NULL, 'OK'),
                ('FCAB', 'I-BALANCE', 'FCA0530', '0.0', '5.0', '2.0'),
                ('FCAB', 'I-AOI', 'FCA0800', NULL, NULL, 'OK'),
                ('FCAB', 'I-EOL', 'FCA1100', '12.0', '12.5', '12.2'),
                ('FCAB', 'I-NVH', 'FCA1200', NULL, NULL, 'OK'),
                ('FCAB', 'I-PIN', 'FCA1300', NULL, NULL, 'OK'),
                ('FCAB', 'I-PACK', 'FCA1500', '1.0', '1.0', '1.0')
        ) AS V (
            Model_CD, Item_ID, Process_ID, Lower_Limit, Upper_Limit, Target_Value
        )
    ) AS Source (
        Inspection_Spec_ID, Inspection_Item_ID, Model_CD, Process_ID,
        Lower_Limit, Upper_Limit, Target_Value
    )
    ON Target.Inspection_Spec_ID = Source.Inspection_Spec_ID
    WHEN MATCHED THEN
        UPDATE SET
            Inspection_Item_ID = Source.Inspection_Item_ID,
            Model_CD = Source.Model_CD,
            Process_ID = Source.Process_ID,
            Lower_Limit = Source.Lower_Limit,
            Upper_Limit = Source.Upper_Limit,
            Target_Value = Source.Target_Value,
            Judgment_CD = 'JDG001',
            Effective_From_DT = '2026-10-01',
            Effective_To_DT = NULL,
            Use_YN = 'Y',
            Modified_By = 'SAMPLE',
            Modified_DT = @Today
    WHEN NOT MATCHED THEN
        INSERT (
            Inspection_Spec_ID, Inspection_Item_ID, Model_CD, Process_ID,
            Revision_NO, Lower_Limit, Upper_Limit, Target_Value,
            Judgment_CD, Effective_From_DT, Effective_To_DT, Use_YN,
            Created_By, Created_DT
        )
        VALUES (
            Source.Inspection_Spec_ID, Source.Inspection_Item_ID,
            Source.Model_CD, Source.Process_ID, 'R01',
            Source.Lower_Limit, Source.Upper_Limit, Source.Target_Value,
            'JDG001', '2026-10-01', NULL, 'Y', 'SAMPLE', @Today
        );

    MERGE dbo.TB_DEFECT_CODE AS Target
    USING (
        VALUES
            ('DEF01', N'저항 규격 이탈', 'ELEC', '100',  'MAJ'),
            ('DEF02', N'납땜 AOI 불량', 'SOLD', '800',  'CRI'),
            ('DEF03', N'밸런싱 초과', 'MECH', '530',  'MAJ'),
            ('DEF04', N'EOL 전류/RPM 이상', 'FUNC', '1100', 'CRI'),
            ('DEF05', N'NVH 소음/진동 불량', 'NOIS', '1200', 'MIN')
    ) AS Source (Defect_CD, Defect_NM, Defect_Type_CD, Process_CD, Severity_CD)
    ON Target.Defect_CD = Source.Defect_CD
    WHEN MATCHED THEN
        UPDATE SET
            Defect_NM = Source.Defect_NM,
            Defect_Type_CD = Source.Defect_Type_CD,
            Process_CD = Source.Process_CD,
            Severity_CD = Source.Severity_CD,
            Use_YN = 'Y',
            Modified_By = 'SAMPLE',
            Modified_DT = @Today
    WHEN NOT MATCHED THEN
        INSERT (
            Defect_CD, Defect_NM, Defect_Type_CD, Process_CD,
            Severity_CD, Use_YN, Created_By, Created_DT
        )
        VALUES (
            Source.Defect_CD, Source.Defect_NM, Source.Defect_Type_CD,
            Source.Process_CD, Source.Severity_CD, 'Y', 'SAMPLE', @Today
        );

    -- -----------------------------------------------------------------------
    -- 3. Work orders and lots.
    -- -----------------------------------------------------------------------
    INSERT INTO dbo.TB_WORK_ORDER (
        WO_NO, Model_CD, Source_Type_CD, Ext_Order_NO,
        Plan_QTY, Shift_Type_CD, Start_Plan_DT, End_Plan_DT, Plan_Time,
        Approve_DT, Release_DT,
        Status_CD, Good_QTY, Defect_QTY, Completion_QTY,
        Use_YN, Created_By, Created_DT, Description
    )
    SELECT
        CONCAT('WO-', @Batch_ID, '-', RIGHT('0000' + CAST(N.Number AS VARCHAR(4)), 4)),
        CASE WHEN N.Number % 2 = 1 THEN 'FCAA' ELSE 'FCAB' END,
        'MANUAL',
        CONCAT('ORD-', @Batch_ID, '-', RIGHT('0000' + CAST(N.Number AS VARCHAR(4)), 4)),
        CASE WHEN N.Number IN (7, 8) THEN 200 ELSE 100 END,
        CASE WHEN N.Number % 2 = 1 THEN 'DAY' ELSE 'NIGHT' END,
        CASE WHEN N.Number % 2 = 1
            THEN DATEADD(HOUR, 9, CONVERT(DATETIME2(0), CONVERT(DATE, DATEADD(DAY, N.Number - 8, @Today))))
            ELSE DATEADD(HOUR, 21, CONVERT(DATETIME2(0), CONVERT(DATE, DATEADD(DAY, N.Number - 8, @Today))))
        END,
        CASE WHEN N.Number % 2 = 1
            THEN DATEADD(HOUR, 18, CONVERT(DATETIME2(0), CONVERT(DATE, DATEADD(DAY, N.Number - 8, @Today))))
            ELSE DATEADD(HOUR, 7, DATEADD(DAY, 1, CONVERT(DATETIME2(0), CONVERT(DATE, DATEADD(DAY, N.Number - 8, @Today)))))
        END,
        CASE WHEN N.Number % 2 = 1 THEN 540 ELSE 600 END,
        CASE WHEN N.Number <= 9 THEN DATEADD(HOUR, -12, @Today) ELSE NULL END,
        CASE WHEN N.Number <= 8 THEN DATEADD(HOUR, -10, @Today) ELSE NULL END,
        CASE
            WHEN N.Number <= 6 THEN 'CC'
            WHEN N.Number <= 8 THEN 'PRD'
            WHEN N.Number = 9 THEN 'CFM'
            ELSE 'REG'
        END,
        CASE
            WHEN N.Number <= 6 THEN 90
            WHEN N.Number IN (7, 8) THEN 90
            ELSE 0
        END,
        CASE
            WHEN N.Number <= 6 THEN 10
            WHEN N.Number IN (7, 8) THEN 10
            ELSE 0
        END,
        CASE
            WHEN N.Number <= 6 THEN 100
            WHEN N.Number IN (7, 8) THEN 100
            ELSE 0
        END,
        'Y',
        'SAMPLE',
        @Today,
        N'1000건 생산 시나리오 샘플'
      FROM (
          VALUES (1), (2), (3), (4), (5), (6), (7), (8), (9), (10)
      ) AS N(Number);

    INSERT INTO dbo.TB_LOT_MASTER (
        Lot_NO, WO_NO, Plan_QTY, Start_DT, End_DT,
        Good_QTY, Defect_QTY, Completion_QTY, Status_CD,
        Use_YN, Created_By, Created_DT, Description
    )
    SELECT
        W.Lot_NO,
        W.WO_NO,
        100,
        CASE WHEN W.Number % 2 = 1
            THEN DATEADD(HOUR, 9, CONVERT(DATETIME2(0), CONVERT(DATE, DATEADD(DAY, W.Number - 8, @Today))))
            ELSE DATEADD(HOUR, 21, CONVERT(DATETIME2(0), CONVERT(DATE, DATEADD(DAY, W.Number - 8, @Today))))
        END,
        CASE WHEN W.Number % 2 = 1
            THEN DATEADD(HOUR, 18, CONVERT(DATETIME2(0), CONVERT(DATE, DATEADD(DAY, W.Number - 8, @Today))))
            ELSE DATEADD(HOUR, 7, DATEADD(DAY, 1, CONVERT(DATETIME2(0), CONVERT(DATE, DATEADD(DAY, W.Number - 8, @Today)))))
        END,
        CASE
            WHEN W.Number <= 6 THEN 90
            WHEN W.Number IN (7, 8) THEN 90
            ELSE 0
        END,
        CASE
            WHEN W.Number <= 6 THEN 10
            WHEN W.Number IN (7, 8) THEN 10
            ELSE 0
        END,
        CASE
            WHEN W.Number <= 6 THEN 100
            WHEN W.Number IN (7, 8) THEN 100
            ELSE 0
        END,
        CASE
            WHEN W.Number <= 6 THEN 'CC'
            WHEN W.Number <= 8 THEN 'PRD'
            ELSE 'CFM'
        END,
        'Y',
        'SAMPLE',
        @Today,
        N'1000건 생산 시나리오 샘플'
      FROM (
          VALUES
              ('LOT-SAMP-1000-0001', 'WO-SAMP-1000-0001', 1),
              ('LOT-SAMP-1000-0002', 'WO-SAMP-1000-0002', 2),
              ('LOT-SAMP-1000-0003', 'WO-SAMP-1000-0003', 3),
              ('LOT-SAMP-1000-0004', 'WO-SAMP-1000-0004', 4),
              ('LOT-SAMP-1000-0005', 'WO-SAMP-1000-0005', 5),
              ('LOT-SAMP-1000-0006', 'WO-SAMP-1000-0006', 6),
              ('LOT-SAMP-1000-0701', 'WO-SAMP-1000-0007', 7),
              ('LOT-SAMP-1000-0702', 'WO-SAMP-1000-0007', 7),
              ('LOT-SAMP-1000-0801', 'WO-SAMP-1000-0008', 8),
              ('LOT-SAMP-1000-0802', 'WO-SAMP-1000-0008', 8),
              ('LOT-SAMP-1000-0009', 'WO-SAMP-1000-0009', 9)
      ) AS W(Lot_NO, WO_NO, Number);

    DECLARE @Sample_WO_NO VARCHAR(20);
    DECLARE @Sample_Route_ID VARCHAR(20);
    DECLARE Sample_Work_Order_Cursor CURSOR LOCAL FAST_FORWARD FOR
        SELECT WO.WO_NO, R.Route_ID
          FROM dbo.TB_WORK_ORDER WO
          OUTER APPLY (
              SELECT TOP (1) PR.Route_ID
                FROM dbo.TB_PROCESS_ROUTE PR
               WHERE PR.Model_CD = WO.Model_CD
                 AND PR.Use_YN = 'Y'
                 AND PR.Effective_From_DT <= WO.End_Plan_DT
                 AND (PR.Effective_To_DT IS NULL OR PR.Effective_To_DT >= WO.Start_Plan_DT)
               ORDER BY PR.Effective_From_DT DESC, PR.Route_ID
          ) R
         WHERE WO.WO_NO LIKE 'WO-' + @Batch_ID + '-%'
           AND WO.Status_CD IN ('CFM', 'PRD', 'CC');

    OPEN Sample_Work_Order_Cursor;
    FETCH NEXT FROM Sample_Work_Order_Cursor INTO @Sample_WO_NO, @Sample_Route_ID;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        EXEC dbo.USP_EXPAND_WORK_ORDER_DOWNTIME
            @P_WO_NO = @Sample_WO_NO,
            @P_Route_ID = @Sample_Route_ID,
            @P_Login_ID = 'SAMPLE';
        FETCH NEXT FROM Sample_Work_Order_Cursor INTO @Sample_WO_NO, @Sample_Route_ID;
    END;
    CLOSE Sample_Work_Order_Cursor;
    DEALLOCATE Sample_Work_Order_Cursor;

    -- -----------------------------------------------------------------------
    -- 4. 1,000 products:
    --    1-800 : completed (720 OK, 80 NG)
    --    801-1000 : in progress (WIP)
    -- -----------------------------------------------------------------------
    CREATE TABLE #Products (
        Product_NO INT NOT NULL PRIMARY KEY,
        Product_ID VARCHAR(20) NOT NULL,
        WO_NO VARCHAR(20) NOT NULL,
        Lot_NO VARCHAR(20) NOT NULL,
        Model_CD VARCHAR(20) NOT NULL,
        Current_Step INT NOT NULL,
        Final_Result_CD VARCHAR(5) NULL,
        Final_Error_CD VARCHAR(10) NULL,
        Process_State VARCHAR(5) NOT NULL,
        Start_DT DATETIME2(3) NOT NULL,
        End_DT DATETIME2(3) NULL
    );

    WITH Numbers AS (
        SELECT TOP (1000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS Number
          FROM sys.all_objects AS A
          CROSS JOIN sys.all_objects AS B
    )
    INSERT INTO #Products (
        Product_NO, Product_ID, WO_NO, Lot_NO, Model_CD,
        Current_Step, Final_Result_CD, Final_Error_CD,
        Process_State, Start_DT, End_DT
    )
    SELECT
        N.Number,
        CONCAT(@Batch_ID, '-', RIGHT('0000' + CAST(N.Number AS VARCHAR(4)), 4)),
        CASE
            WHEN N.Number <= 600 THEN CONCAT('WO-', @Batch_ID, '-', RIGHT('0000' + CAST(CEILING(N.Number / 100.0) AS VARCHAR(4)), 4))
            WHEN N.Number <= 700 THEN CONCAT('WO-', @Batch_ID, '-0007')
            WHEN N.Number <= 800 THEN CONCAT('WO-', @Batch_ID, '-0008')
            WHEN N.Number <= 900 THEN CONCAT('WO-', @Batch_ID, '-0007')
            ELSE CONCAT('WO-', @Batch_ID, '-0008')
        END,
        CASE
            WHEN N.Number <= 600 THEN CONCAT('LOT-', @Batch_ID, '-', RIGHT('0000' + CAST(CEILING(N.Number / 100.0) AS VARCHAR(4)), 4))
            WHEN N.Number <= 700 THEN CONCAT('LOT-', @Batch_ID, '-0701')
            WHEN N.Number <= 800 THEN CONCAT('LOT-', @Batch_ID, '-0801')
            WHEN N.Number <= 900 THEN CONCAT('LOT-', @Batch_ID, '-0702')
            ELSE CONCAT('LOT-', @Batch_ID, '-0802')
        END,
        CASE WHEN N.Number % 2 = 1 THEN 'FCAA' ELSE 'FCAB' END,
        CASE
            WHEN N.Number <= 800 THEN
                CASE
                    WHEN N.Number % 10 = 0 THEN
                        CASE D.Defect_CD
                            WHEN 'DEF01' THEN 1
                            WHEN 'DEF02' THEN 7
                            WHEN 'DEF03' THEN 6
                            WHEN 'DEF04' THEN 8
                            WHEN 'DEF05' THEN 9
                        END
                    ELSE 11
                END
            WHEN N.Number <= 900 THEN 2 + (N.Number % 4)
            ELSE 6 + (N.Number % 3)
        END,
        CASE
            WHEN N.Number <= 800 AND N.Number % 10 = 0 THEN 'NG'
            WHEN N.Number <= 800 THEN 'OK'
            ELSE NULL
        END,
        CASE
            WHEN N.Number <= 800 AND N.Number % 10 = 0 THEN
                D.Defect_CD
            ELSE NULL
        END,
        CASE WHEN N.Number <= 800 THEN 'DONE' ELSE 'RUN' END,
        W.Start_DT,
        CASE
            WHEN N.Number <= 800
                THEN DATEADD(SECOND, 110, W.Start_DT)
            ELSE NULL
        END
      FROM Numbers AS N
      CROSS APPLY (VALUES (
          CASE
              WHEN ((N.Number / 10 - 1) % 10) < 3 THEN 'DEF01'
              WHEN ((N.Number / 10 - 1) % 10) < 5 THEN 'DEF02'
              WHEN ((N.Number / 10 - 1) % 10) < 7 THEN 'DEF03'
              WHEN ((N.Number / 10 - 1) % 10) < 9 THEN 'DEF04'
              ELSE 'DEF05'
          END
      )) AS D(Defect_CD)
      CROSS APPLY (VALUES (
          CASE
              WHEN N.Number <= 600 THEN CEILING(N.Number / 100.0)
              WHEN N.Number <= 700 THEN 7
              WHEN N.Number <= 800 THEN 8
              WHEN N.Number <= 900 THEN 7
              ELSE 8
          END,
          CASE
              WHEN N.Number <= 600 THEN (N.Number - 1) % 100
              WHEN N.Number <= 700 THEN N.Number - 601
              WHEN N.Number <= 800 THEN N.Number - 701
              WHEN N.Number <= 900 THEN N.Number - 701
              ELSE N.Number - 901
          END
      )) AS S(Work_Order_NO, Product_Offset)
      CROSS APPLY (VALUES (
          DATEADD(
              SECOND,
              10 * S.Product_Offset,
              DATEADD(
                  HOUR,
                  CASE WHEN S.Work_Order_NO % 2 = 1 THEN 9 ELSE 21 END,
                  CONVERT(
                      DATETIME2(0),
                      CONVERT(
                          DATE,
                          DATEADD(DAY, S.Work_Order_NO - 8, @Today)
                      )
                  )
              )
          )
      )) AS W(Start_DT);

    INSERT INTO dbo.TB_PRODUCT_MASTER (
        Inspection_ID, Product_ID, WO_NO, Lot_NO,
        Stator_Barcode, PCB_Barcode, Product_Label,
        Housing_SN, Impeller_SN, Process_ID, Process_State,
        Result_CD, Error_CD, Use_YN, Created_By, Created_DT, Modified_DT
    )
    SELECT
        CONCAT(
            'I',
            RIGHT('0000' + CAST(P.Product_NO AS VARCHAR(4)), 4),
            '-',
            PM.Process_CD
        ),
        P.Product_ID,
        P.WO_NO,
        P.Lot_NO,
        CONCAT('ST-', RIGHT('0000' + CAST(P.Product_NO AS VARCHAR(4)), 4)),
        CASE WHEN P.Current_Step >= 3 THEN CONCAT('PCB-', RIGHT('0000' + CAST(P.Product_NO AS VARCHAR(4)), 4)) ELSE NULL END,
        CASE WHEN P.Current_Step >= 11 THEN CONCAT('LBL-', RIGHT('0000' + CAST(P.Product_NO AS VARCHAR(4)), 4)) ELSE NULL END,
        CASE WHEN P.Current_Step >= 7 THEN CONCAT('HSG-', RIGHT('0000' + CAST(P.Product_NO AS VARCHAR(4)), 4)) ELSE NULL END,
        CASE WHEN P.Current_Step >= 6 THEN CONCAT('IMP-', RIGHT('0000' + CAST(P.Product_NO AS VARCHAR(4)), 4)) ELSE NULL END,
        PM.Process_CD,
        P.Process_State,
        P.Final_Result_CD,
        P.Final_Error_CD,
        'Y',
        'SAMPLE',
        P.Start_DT,
        ISNULL(P.End_DT, P.Start_DT)
      FROM #Products AS P
      CROSS APPLY (
          SELECT Process_CD
            FROM (
                VALUES
                    (1, '100'), (2, '200'), (3, '300'), (4, '330'),
                    (5, '400'), (6, '530'), (7, '800'), (8, '1100'),
                    (9, '1200'), (10, '1300'), (11, '1500')
            ) AS Process_Map(Sequence_NO, Process_CD)
           WHERE Sequence_NO = P.Current_Step
      ) AS PM;

    CREATE TABLE #Process_Map (
        Sequence_NO INT NOT NULL PRIMARY KEY,
        Process_ID VARCHAR(10) NOT NULL,
        Process_CD VARCHAR(10) NOT NULL,
        Inspection_Item_ID VARCHAR(10) NOT NULL,
        Raw_Value VARCHAR(20) NOT NULL,
        Numeric_Value DECIMAL(19,6) NULL,
        Unit VARCHAR(20) NOT NULL
    );

    INSERT INTO #Process_Map (
        Sequence_NO, Process_ID, Process_CD, Inspection_Item_ID,
        Raw_Value, Numeric_Value, Unit
    )
    VALUES
        (1, 'FCA0100', '100', 'I-RESIST', '2.00', 2.00, 'OHM'),
        (2, 'FCA0200', '200', 'I-OIL', '125.0', 125.00, 'MG'),
        (3, 'FCA0300', '300', 'I-WELD', '4.50', 4.50, 'SEC'),
        (4, 'FCA0330', '330', 'I-MOLD', 'OK', NULL, 'CODE'),
        (5, 'FCA0400', '400', 'I-COIL', 'OK', NULL, 'CODE'),
        (6, 'FCA0530', '530', 'I-BALANCE', '2.00', 2.00, 'MG'),
        (7, 'FCA0800', '800', 'I-AOI', 'OK', NULL, 'CODE'),
        (8, 'FCA1100', '1100', 'I-EOL', '12.20', 12.20, 'VOLT'),
        (9, 'FCA1200', '1200', 'I-NVH', 'OK', NULL, 'CODE'),
        (10, 'FCA1300', '1300', 'I-PIN', 'OK', NULL, 'CODE'),
        (11, 'FCA1500', '1500', 'I-PACK', '1', 1.00, 'EA');

    -- -----------------------------------------------------------------------
    -- 5. Common process execution history and inspection results.
    -- -----------------------------------------------------------------------
    INSERT INTO dbo.TB_PROCESS_EXECUTION (
        Request_ID, Inspection_ID, Product_ID, WO_NO, Lot_NO,
        Process_ID, Equipment_ID, Worker_ID, Start_DT, End_DT,
        Result_CD, Error_CD, Attempt_NO, Use_YN, Created_By, Created_DT
    )
    SELECT
        NEWID(),
        CONCAT('I', RIGHT('0000' + CAST(P.Product_NO AS VARCHAR(4)), 4), '-', M.Process_CD),
        P.Product_ID,
        P.WO_NO,
        P.Lot_NO,
        M.Process_CD,
        CONCAT('EQP-', RIGHT('000' + CAST(M.Sequence_NO AS VARCHAR(3)), 3)),
        CONCAT('OP-', RIGHT('00' + CAST((P.Product_NO % 4) + 1 AS VARCHAR(2)), 2)),
        T.Start_DT,
        CASE
            WHEN M.Sequence_NO = P.Current_Step AND P.Process_State = 'RUN'
                THEN NULL
            ELSE T.End_DT
        END,
        CASE
            WHEN M.Sequence_NO = P.Current_Step AND P.Process_State = 'RUN' THEN NULL
            WHEN M.Sequence_NO = P.Current_Step AND P.Final_Result_CD = 'NG' THEN 'NG'
            ELSE 'OK'
        END,
        CASE
            WHEN M.Sequence_NO = P.Current_Step THEN P.Final_Error_CD
            ELSE NULL
        END,
        1,
        'Y',
        'SAMPLE',
        T.Start_DT
      FROM #Products AS P
      JOIN #Process_Map AS M ON M.Sequence_NO <= P.Current_Step
      CROSS APPLY (VALUES (
          DATEADD(SECOND, (M.Sequence_NO - 1) * 10, P.Start_DT),
          DATEADD(SECOND, M.Sequence_NO * 10, P.Start_DT)
      )) AS T(Start_DT, End_DT);

    INSERT INTO dbo.TB_INSPECTION_RESULT (
        Execution_ID, Inspection_Item_ID, Raw_Value, Numeric_Value,
        Unit, Judgment_CD, Defect_CD, Measured_By, Measured_DT,
        Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Execution_ID,
        M.Inspection_Item_ID,
        CASE
            WHEN E.Result_CD = 'NG' AND M.Process_CD = '100' THEN '4.85'
            WHEN E.Result_CD = 'NG' AND M.Process_CD = '530' THEN '14.80'
            WHEN E.Result_CD = 'NG' AND M.Process_CD = '800' THEN 'NG'
            WHEN E.Result_CD = 'NG' AND M.Process_CD = '1100' THEN '11.80'
            WHEN E.Result_CD = 'NG' AND M.Process_CD = '1200' THEN 'NG'
            ELSE M.Raw_Value
        END,
        CASE
            WHEN E.Result_CD = 'NG' AND M.Process_CD = '100' THEN 4.85
            WHEN E.Result_CD = 'NG' AND M.Process_CD = '530' THEN 14.80
            WHEN E.Result_CD = 'NG' AND M.Process_CD = '1100' THEN 11.80
            ELSE M.Numeric_Value
        END,
        M.Unit,
        E.Result_CD,
        E.Error_CD,
        E.Worker_ID,
        E.End_DT,
        'Y',
        'SAMPLE',
        E.End_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
      JOIN #Process_Map AS M ON M.Process_CD = E.Process_ID
     WHERE E.Product_ID LIKE @Batch_ID + '-%'
       AND E.Result_CD IS NOT NULL;

    -- -----------------------------------------------------------------------
    -- 6. Legacy process tables retained for the existing dashboard and trace
    --    views. The common execution history remains the authoritative record.
    -- -----------------------------------------------------------------------
    INSERT INTO dbo.TB_RESISTANCE_TEST (
        Inspection_ID, Product_ID, Process_ID, Resistance, NCount,
        Start_DT, End_DT, PCheck, Result_CD, Error_CD,
        Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        CASE WHEN E.Result_CD = 'NG' THEN '4.85' ELSE '2.00' END,
        '1', CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108), 'OK',
        E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '100';

    INSERT INTO dbo.TB_OIL_INJECTION (
        Inspection_ID, Product_ID, Process_ID, Oil_Weight,
        Bearing_Hight, Oil_Cap_Hight, NCount, Start_DT, End_DT,
        PCheck, Result_CD, Error_CD, Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        '125.0', '8.12', '2.05', '1',
        CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108),
        'OK', E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '200';

    INSERT INTO dbo.TB_THERMAL_STICKING (
        Inspection_ID, Product_ID, Process_ID, Welding_Time,
        Welding_TEMP, NCount, Start_DT, End_DT, PCheck,
        Result_CD, Error_CD, Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        '4.5', '245.0', '1',
        CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108),
        'OK', E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '300';

    INSERT INTO dbo.TB_MOLD_SOLDERING (
        Inspection_ID, Product_ID, Process_ID, Soldering, NCount,
        Start_DT, End_DT, PCheck, Result_CD, Error_CD,
        Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        'OK', '1', CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108), 'OK',
        E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '330';

    INSERT INTO dbo.TB_COIL_SOLDERING (
        Inspection_ID, Product_ID, Process_ID, Soldering, NCount,
        Start_DT, End_DT, PCheck, Result_CD, Error_CD,
        Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        'OK', '1', CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108), 'OK',
        E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '400';

    INSERT INTO dbo.TB_BALANCING (
        Inspection_ID, Product_ID, Process_ID, Balance_Amount,
        NCount, Start_DT, End_DT, PCheck, Result_CD, Error_CD,
        Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        CASE WHEN E.Result_CD = 'NG' THEN '14.80' ELSE '2.00' END,
        '1', CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108), 'OK',
        E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '530';

    INSERT INTO dbo.TB_SOLDER_AOI (
        Inspection_ID, Product_ID, Process_ID, Soldering, NCount,
        Start_DT, End_DT, PCheck, Result_CD, Error_CD,
        Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        CASE WHEN E.Result_CD = 'NG' THEN 'NG' ELSE 'OK' END,
        '1', CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108), 'OK',
        E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '800';

    INSERT INTO dbo.TB_EOL_TEST (
        Inspection_ID, Product_ID, Process_ID, Voltage, ICurrent,
        RPM, Thermistor_R, NCount, Start_DT, End_DT, PCheck,
        Result_CD, Error_CD, Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        '12.20',
        CASE WHEN E.Result_CD = 'NG' THEN '2150' ELSE '1420' END,
        CASE WHEN E.Result_CD = 'NG' THEN '1950' ELSE '3450' END,
        '10000', '1',
        CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108),
        'OK', E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '1100';

    INSERT INTO dbo.TB_NVH_TEST (
        Inspection_ID, Product_ID, Process_ID, NCount,
        Start_DT, End_DT, PCheck, Result_CD, Error_CD,
        Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID, '1',
        CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108),
        'OK', E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '1200';

    INSERT INTO dbo.TB_PIN_BENT_TEST (
        Inspection_ID, Product_ID, Process_ID, NCount,
        Start_DT, End_DT, PCheck, Result_CD, Error_CD,
        Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID, '1',
        CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108),
        'OK', E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '1300';

    INSERT INTO dbo.TB_PACKING (
        Inspection_ID, Product_ID, Process_ID, Product_QTY,
        Packing_Weight, NCount, Start_DT, End_DT, PCheck,
        Result_CD, Error_CD, Use_YN, Created_By, Created_DT
    )
    SELECT
        E.Inspection_ID, E.Product_ID, E.Process_ID,
        '1', '0.48', '1',
        CONVERT(VARCHAR(8), E.Start_DT, 108),
        CONVERT(VARCHAR(8), E.End_DT, 108),
        'OK', E.Result_CD, E.Error_CD, 'Y', 'SAMPLE', E.Created_DT
      FROM dbo.TB_PROCESS_EXECUTION AS E
     WHERE E.Product_ID LIKE @Batch_ID + '-%' AND E.Process_ID = '1500';

    -- -----------------------------------------------------------------------
    -- 7. Validate the generated scenario before commit.
    -- -----------------------------------------------------------------------
    IF (SELECT COUNT(*) FROM dbo.TB_PRODUCT_MASTER WHERE Product_ID LIKE @Batch_ID + '-%') <> 1000
        THROW 60001, N'샘플 제품 데이터가 1000건이 아닙니다.', 1;

    IF (SELECT COUNT(*) FROM dbo.TB_PRODUCT_MASTER WHERE Product_ID LIKE @Batch_ID + '-%' AND Result_CD = 'OK') <> 720
        THROW 60002, N'양품 데이터가 720건이 아닙니다.', 1;

    IF (SELECT COUNT(*) FROM dbo.TB_PRODUCT_MASTER WHERE Product_ID LIKE @Batch_ID + '-%' AND Result_CD = 'NG') <> 80
        THROW 60003, N'불량 데이터가 80건이 아닙니다.', 1;

    IF (SELECT COUNT(*) FROM dbo.TB_PRODUCT_MASTER WHERE Product_ID LIKE @Batch_ID + '-%' AND Result_CD IS NULL) <> 200
        THROW 60004, N'재공 데이터가 200건이 아닙니다.', 1;

    IF (SELECT COUNT(DISTINCT Error_CD) FROM dbo.TB_PRODUCT_MASTER
         WHERE Product_ID LIKE @Batch_ID + '-%' AND Result_CD = 'NG') <> 5
        THROW 60007, N'샘플 불량 유형이 5가지가 아닙니다.', 1;

    IF EXISTS (
        SELECT 1
          FROM dbo.TB_PRODUCT_MASTER AS P
          LEFT JOIN dbo.TB_DEFECT_CODE AS D ON D.Defect_CD = P.Error_CD
         WHERE P.Product_ID LIKE @Batch_ID + '-%' AND P.Result_CD = 'NG'
           AND (D.Defect_CD IS NULL OR D.Process_CD <> P.Process_ID)
    )
        THROW 60008, N'샘플 불량 코드와 공정이 일치하지 않습니다.', 1;

    IF EXISTS (
        SELECT 1
          FROM dbo.TB_PROCESS_EXECUTION AS E
          JOIN #Products AS P ON P.Product_ID = E.Product_ID
         WHERE E.Result_CD = 'NG'
           AND EXISTS (
               SELECT 1
                 FROM dbo.TB_PROCESS_EXECUTION AS Later
                WHERE Later.Product_ID = E.Product_ID
                  AND Later.Created_DT > E.Created_DT
           )
    )
        THROW 60005, N'불량 이후 공정 실행 이력이 존재합니다.', 1;

    IF EXISTS (
        SELECT 1
          FROM dbo.TB_PROCESS_EXECUTION AS E
          JOIN #Products AS P ON P.Product_ID = E.Product_ID
         WHERE E.Result_CD IS NULL
           AND E.End_DT IS NOT NULL
    )
        THROW 60006, N'재공 공정의 완료 시각이 잘못되었습니다.', 1;

    DROP TABLE #Process_Map;
    DROP TABLE #Products;

    COMMIT TRANSACTION;

    PRINT N'AMOMES 1000건 생산 시나리오 샘플 데이터 생성 완료';
END TRY
BEGIN CATCH
    IF OBJECT_ID('tempdb..#Process_Map') IS NOT NULL DROP TABLE #Process_Map;
    IF OBJECT_ID('tempdb..#Products') IS NOT NULL DROP TABLE #Products;

    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
