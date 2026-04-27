*------------------------------------------------------------
* Report selection form
*------------------------------------------------------------

DEFINE CLASS LedgerFoxReportsForm AS Form
    Caption = "Reports"
    Width = 620
    Height = 420
    BorderStyle = 2
    MaxButton = .F.
    BackColor = RGB(246, 239, 224)

    ADD OBJECT lblTitle AS Label WITH Caption = "Reports", Left = 18, Top = 14, Width = 220, Height = 28, FontName = "Tahoma", FontSize = 16, FontBold = .T., BackStyle = 0
    ADD OBJECT lstReports AS ListBox WITH Left = 44, Top = 70, Width = 240, Height = 230, FontName = "Tahoma", FontSize = 9
    ADD OBJECT lblInfo AS Label WITH Caption = "Select a report and preview it before printing.", Left = 320, Top = 76, Width = 240, Height = 38, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT cmdPreview AS CommandButton WITH Caption = "\<Preview", Left = 320, Top = 130, Width = 110, Height = 30, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdPrint AS CommandButton WITH Caption = "\<Print", Left = 438, Top = 130, Width = 90, Height = 30, FontName = "Tahoma", FontSize = 8

    PROCEDURE Init
        THIS.lstReports.AddItem("Cash flow report")
        THIS.lstReports.AddItem("Monthly summary")
        THIS.lstReports.AddItem("Receivables report")
        THIS.lstReports.AddItem("Payables report")
        THIS.lstReports.AddItem("Customer statement")
        THIS.lstReports.AddItem("Expense by category")
        THIS.lstReports.ListIndex = 1
    ENDPROC

    FUNCTION SelectedReport
        DO CASE
        CASE THIS.lstReports.ListIndex = 1
            RETURN "cashflow"
        CASE THIS.lstReports.ListIndex = 2
            RETURN "monthly"
        CASE THIS.lstReports.ListIndex = 3
            RETURN "receivables"
        CASE THIS.lstReports.ListIndex = 4
            RETURN "payables"
        CASE THIS.lstReports.ListIndex = 5
            RETURN "statement"
        CASE THIS.lstReports.ListIndex = 6
            RETURN "expenses"
        OTHERWISE
            RETURN "cashflow"
        ENDCASE
    ENDFUNC

    PROCEDURE cmdPreview.Click
        LOCAL loReport
        loReport = CREATEOBJECT("LedgerFoxReportService")
        loReport.ShowPreview(THISFORM.SelectedReport())
    ENDPROC

    PROCEDURE cmdPrint.Click
        LOCAL loReport
        loReport = CREATEOBJECT("LedgerFoxReportService")
        loReport.PrintReport(THISFORM.SelectedReport())
    ENDPROC
ENDDEFINE

