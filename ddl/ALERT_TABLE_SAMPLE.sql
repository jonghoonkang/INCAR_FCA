----------------------------------------------------------------
-- 기존없던 항목의 경우 기본값으로 'N/A' 로 설정하는 경우
----------------------------------------------------------------
IF COL_LENGTH('dbo.TB_EOL_TEST', 'Vehicle_SW_VER') IS NULL
BEGIN
    ALTER TABLE dbo.TB_EOL_TEST
    ADD Vehicle_SW_VER VARCHAR(30) NOT NULL CONSTRAINT DF_TB_EOL_TEST_Vehicle_SW_VER DEFAULT ('N/A');
END
GO

IF COL_LENGTH('dbo.TB_EOL_TEST', 'Vehicle_Vendor_HW_VER') IS NULL
BEGIN
    ALTER TABLE dbo.TB_EOL_TEST
    ADD Vehicle_Vendor_HW_VER VARCHAR(30) NOT NULL CONSTRAINT DF_TB_EOL_TEST_Vehicle_Vendor_HW_VER DEFAULT ('N/A');
END
GO

----------------------------------------------------------------
-- 기존없던 항목의 경우 기본값을 NULL 로 설정하는 경우
----------------------------------------------------------------
IF COL_LENGTH('dbo.TB_EOL_TEST', 'Vehicle_SW_VER') IS NULL
BEGIN
    ALTER TABLE dbo.TB_EOL_TEST
    ADD Vehicle_SW_VER VARCHAR(30) NULL;
END
GO

IF COL_LENGTH('dbo.TB_EOL_TEST', 'Vehicle_Vendor_HW_VER') IS NULL
BEGIN
    ALTER TABLE dbo.TB_EOL_TEST
    ADD Vehicle_Vendor_HW_VER VARCHAR(30) NULL;
END
GO