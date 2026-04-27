*------------------------------------------------------------
* Backup, restore and CSV export module
*------------------------------------------------------------

DEFINE CLASS LedgerFoxBackupForm AS Form
    Caption = "Backup"
    Width = 560
    Height = 350
    BorderStyle = 2
    MaxButton = .F.
    BackColor = RGB(246, 239, 224)

    ADD OBJECT lblTitle AS Label WITH Caption = "Database Maintenance", Left = 18, Top = 14, Width = 300, Height = 28, FontName = "Tahoma", FontSize = 16, FontBold = .T., BackStyle = 0
    ADD OBJECT lblInfo AS Label WITH Caption = "Backup and export operations copy DBF data files without changing source records.", Left = 22, Top = 62, Width = 500, Height = 36, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT cmdBackup AS CommandButton WITH Caption = "\<Backup Database", Left = 62, Top = 120, Width = 150, Height = 34, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdRestore AS CommandButton WITH Caption = "\<Restore Database", Left = 62, Top = 168, Width = 150, Height = 34, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdExport AS CommandButton WITH Caption = "Export \<CSV", Left = 62, Top = 216, Width = 150, Height = 34, FontName = "Tahoma", FontSize = 8
    ADD OBJECT edtLog AS EditBox WITH Left = 240, Top = 118, Width = 280, Height = 162, ReadOnly = .T., FontName = "Consolas", FontSize = 8

    PROCEDURE AddLog(tcText)
        THIS.edtLog.Value = THIS.edtLog.Value + DTOC(DATE()) + " " + TIME() + "  " + tcText + CHR(13)
    ENDPROC

    PROCEDURE cmdBackup.Click
        LOCAL lcStamp, lcDest
        lcStamp = STRTRAN(DTOC(DATE()), "/", "") + "_" + STRTRAN(TIME(), ":", "")
        lcDest = goApp.cBackupPath + lcStamp + "\"

        IF !DIRECTORY(lcDest)
            MD (lcDest)
        ENDIF

        COPY FILE (goApp.cDataPath + "*.dbf") TO (lcDest)
        COPY FILE (goApp.cDataPath + "*.cdx") TO (lcDest)
        COPY FILE (goApp.cDataPath + "*.fpt") TO (lcDest)

        goApp.LogEvent("INFO", "Backup created: " + lcDest)
        THISFORM.AddLog("Backup created: " + lcDest)
    ENDPROC

    PROCEDURE cmdRestore.Click
        LOCAL lcSource
        IF !goApp.RequireAdmin()
            RETURN
        ENDIF

        lcSource = GETDIR(goApp.cBackupPath, "Select a LedgerFox backup folder")
        IF EMPTY(lcSource)
            RETURN
        ENDIF

        IF MESSAGEBOX("Restore selected backup? Current DBF files will be replaced.", 36, "LedgerFox") <> 6
            RETURN
        ENDIF

        CLOSE TABLES ALL
        COPY FILE (ADDBS(lcSource) + "*.dbf") TO (goApp.cDataPath)
        COPY FILE (ADDBS(lcSource) + "*.cdx") TO (goApp.cDataPath)
        COPY FILE (ADDBS(lcSource) + "*.fpt") TO (goApp.cDataPath)
        goApp.OpenTables()
        goApp.LogEvent("WARN", "Database restored from: " + lcSource)
        THISFORM.AddLog("Restored from: " + lcSource)
    ENDPROC

    PROCEDURE cmdExport.Click
        LOCAL lcDest
        lcDest = GETDIR(goApp.cRootPath, "Select export folder")
        IF EMPTY(lcDest)
            RETURN
        ENDIF

        SELECT customers
        COPY TO (ADDBS(lcDest) + "customers.csv") TYPE CSV
        SELECT transactions
        COPY TO (ADDBS(lcDest) + "transactions.csv") TYPE CSV
        SELECT categories
        COPY TO (ADDBS(lcDest) + "categories.csv") TYPE CSV

        goApp.LogEvent("INFO", "CSV export completed")
        THISFORM.AddLog("CSV export completed: " + lcDest)
    ENDPROC
ENDDEFINE

