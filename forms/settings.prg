*------------------------------------------------------------
* Application settings
*------------------------------------------------------------

DEFINE CLASS LedgerFoxSettingsForm AS Form
    Caption = "Settings"
    Width = 560
    Height = 400
    BorderStyle = 2
    MaxButton = .F.
    BackColor = RGB(246, 239, 224)

    ADD OBJECT lblTitle AS Label WITH Caption = "Settings", Left = 18, Top = 14, Width = 220, Height = 28, FontName = "Tahoma", FontSize = 16, FontBold = .T., BackStyle = 0
    ADD OBJECT lblCompany AS Label WITH Caption = "Company Name", Left = 46, Top = 76, Width = 120, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtCompany AS TextBox WITH Left = 176, Top = 72, Width = 300, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblCurrency AS Label WITH Caption = "Currency Symbol", Left = 46, Top = 112, Width = 120, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtCurrency AS TextBox WITH Left = 176, Top = 108, Width = 70, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblTheme AS Label WITH Caption = "Theme Color", Left = 46, Top = 148, Width = 120, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT cboTheme AS ComboBox WITH Left = 176, Top = 144, Width = 160, Height = 24, Style = 2, FontName = "Tahoma", FontSize = 8
    ADD OBJECT chkAutoBackup AS CheckBox WITH Caption = "Enable auto backup on startup", Left = 176, Top = 182, Width = 230, Height = 22, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT chkRequireLogin AS CheckBox WITH Caption = "Require local login", Left = 176, Top = 210, Width = 230, Height = 22, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT lblFooter AS Label WITH Caption = "Report Footer", Left = 46, Top = 252, Width = 120, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtFooter AS TextBox WITH Left = 176, Top = 248, Width = 300, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdSave AS CommandButton WITH Caption = "\<Save Settings", Left = 176, Top = 310, Width = 118, Height = 30, FontName = "Tahoma", FontSize = 8

    PROCEDURE Init
        THIS.cboTheme.AddItem("Burnt Orange")
        THIS.cboTheme.AddItem("Graphite")
        THIS.cboTheme.AddItem("Classic Blue")
        THIS.txtCompany.Value = goApp.cCompanyName
        THIS.txtCurrency.Value = goApp.cCurrencySymbol
        THIS.cboTheme.Value = goApp.cThemeColor
        THIS.chkAutoBackup.Value = goApp.lAutoBackup
        THIS.chkRequireLogin.Value = goApp.lRequireLogin
        THIS.txtFooter.Value = goApp.cReportFooter
    ENDPROC

    PROCEDURE cmdSave.Click
        IF EMPTY(ALLTRIM(THISFORM.txtCompany.Value))
            MESSAGEBOX("Company name is required.", 48, "LedgerFox")
            RETURN
        ENDIF

        goApp.SaveSetting("company_name", ALLTRIM(THISFORM.txtCompany.Value))
        goApp.SaveSetting("currency_symbol", ALLTRIM(THISFORM.txtCurrency.Value))
        goApp.SaveSetting("theme_color", ALLTRIM(THISFORM.cboTheme.Value))
        goApp.SaveSetting("auto_backup", IIF(THISFORM.chkAutoBackup.Value, "Y", "N"))
        goApp.SaveSetting("require_login", IIF(THISFORM.chkRequireLogin.Value, "Y", "N"))
        goApp.SaveSetting("report_footer", ALLTRIM(THISFORM.txtFooter.Value))

        goApp.LoadSettings()
        goApp.LogEvent("INFO", "Settings updated")
        MESSAGEBOX("Settings saved.", 64, "LedgerFox")
    ENDPROC
ENDDEFINE

