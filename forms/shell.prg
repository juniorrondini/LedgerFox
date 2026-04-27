*------------------------------------------------------------
* Main shell and navigation
*------------------------------------------------------------

DEFINE CLASS LedgerFoxShellForm AS Form
    Caption = "LedgerFox - Financial Manager"
    Width = 980
    Height = 640
    AutoCenter = .T.
    BackColor = RGB(236, 232, 222)
    MinButton = .T.
    MaxButton = .T.
    oChild = .NULL.

    ADD OBJECT shpHeader AS Shape WITH ;
        Left = 0, Top = 0, Width = 980, Height = 62, ;
        BackColor = RGB(54, 55, 59), BorderColor = RGB(54, 55, 59)

    ADD OBJECT lblBrand AS Label WITH ;
        Caption = "LedgerFox", Left = 20, Top = 12, Width = 220, Height = 30, ;
        FontName = "Tahoma", FontSize = 18, FontBold = .T., ;
        ForeColor = RGB(246, 239, 224), BackStyle = 0

    ADD OBJECT lblContext AS Label WITH ;
        Caption = "", Left = 680, Top = 20, Width = 270, Height = 18, ;
        FontName = "Tahoma", FontSize = 8, Alignment = 1, ;
        ForeColor = RGB(246, 239, 224), BackStyle = 0

    ADD OBJECT shpNav AS Shape WITH ;
        Left = 0, Top = 62, Width = 160, Height = 550, ;
        BackColor = RGB(218, 211, 197), BorderColor = RGB(180, 172, 156)

    ADD OBJECT cmdDashboard AS CommandButton WITH Caption = "\<Dashboard", Left = 16, Top = 86, Width = 128, Height = 30
    ADD OBJECT cmdCustomers AS CommandButton WITH Caption = "\<Customers", Left = 16, Top = 124, Width = 128, Height = 30
    ADD OBJECT cmdTransactions AS CommandButton WITH Caption = "\<Transactions", Left = 16, Top = 162, Width = 128, Height = 30
    ADD OBJECT cmdCategories AS CommandButton WITH Caption = "C\<ategories", Left = 16, Top = 200, Width = 128, Height = 30
    ADD OBJECT cmdReports AS CommandButton WITH Caption = "\<Reports", Left = 16, Top = 238, Width = 128, Height = 30
    ADD OBJECT cmdBackup AS CommandButton WITH Caption = "\<Backup", Left = 16, Top = 276, Width = 128, Height = 30
    ADD OBJECT cmdSettings AS CommandButton WITH Caption = "\<Settings", Left = 16, Top = 314, Width = 128, Height = 30
    ADD OBJECT cmdExit AS CommandButton WITH Caption = "E\<xit", Left = 16, Top = 540, Width = 128, Height = 30

    ADD OBJECT lblStatus AS Label WITH ;
        Caption = "", Left = 0, Top = 612, Width = 980, Height = 24, ;
        FontName = "Tahoma", FontSize = 8, ;
        BackColor = RGB(54, 55, 59), ForeColor = RGB(246, 239, 224)

    PROCEDURE Init
        LOCAL lcUser
        lcUser = IIF(EMPTY(goApp.cCurrentUser), "local", goApp.cCurrentUser + " / " + goApp.cCurrentRole)
        THIS.lblContext.Caption = goApp.cCompanyName + "  |  " + lcUser
        THIS.lblStatus.Caption = "  Ready - " + DTOC(DATE()) + " " + TIME()
        THIS.SetButtonFonts()
        THIS.OpenChild("LedgerFoxDashboardForm")
    ENDPROC

    PROCEDURE SetButtonFonts
        LOCAL lnI, loCtl
        FOR lnI = 1 TO THIS.ControlCount
            loCtl = THIS.Controls(lnI)
            IF UPPER(loCtl.BaseClass) == "COMMANDBUTTON"
                loCtl.FontName = "Tahoma"
                loCtl.FontSize = 8
            ENDIF
        ENDFOR
    ENDPROC

    PROCEDURE OpenChild(tcClass)
        IF VARTYPE(THIS.oChild) = "O" AND !ISNULL(THIS.oChild)
            THIS.oChild.Release()
        ENDIF

        THIS.oChild = CREATEOBJECT(tcClass)
        THIS.oChild.Left = THIS.Left + 172
        THIS.oChild.Top = THIS.Top + 94
        THIS.oChild.Show()
    ENDPROC

    PROCEDURE cmdDashboard.Click
        THISFORM.OpenChild("LedgerFoxDashboardForm")
    ENDPROC

    PROCEDURE cmdCustomers.Click
        THISFORM.OpenChild("LedgerFoxCustomersForm")
    ENDPROC

    PROCEDURE cmdTransactions.Click
        THISFORM.OpenChild("LedgerFoxTransactionsForm")
    ENDPROC

    PROCEDURE cmdCategories.Click
        THISFORM.OpenChild("LedgerFoxCategoriesForm")
    ENDPROC

    PROCEDURE cmdReports.Click
        THISFORM.OpenChild("LedgerFoxReportsForm")
    ENDPROC

    PROCEDURE cmdBackup.Click
        THISFORM.OpenChild("LedgerFoxBackupForm")
    ENDPROC

    PROCEDURE cmdSettings.Click
        THISFORM.OpenChild("LedgerFoxSettingsForm")
    ENDPROC

    PROCEDURE cmdExit.Click
        THISFORM.Release()
    ENDPROC

    PROCEDURE Destroy
        IF VARTYPE(THIS.oChild) = "O" AND !ISNULL(THIS.oChild)
            THIS.oChild.Release()
        ENDIF
        goApp.LogEvent("INFO", "Application closed")
        CLEAR EVENTS
    ENDPROC
ENDDEFINE

