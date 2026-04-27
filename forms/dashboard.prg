*------------------------------------------------------------
* Dashboard summary
*------------------------------------------------------------

DEFINE CLASS LedgerFoxDashboardForm AS Form
    Caption = "Dashboard"
    Width = 780
    Height = 510
    BorderStyle = 2
    MaxButton = .F.
    BackColor = RGB(246, 239, 224)

    ADD OBJECT lblTitle AS Label WITH ;
        Caption = "Financial Dashboard", Left = 18, Top = 14, Width = 320, Height = 28, ;
        FontName = "Tahoma", FontSize = 16, FontBold = .T., BackStyle = 0, ;
        ForeColor = RGB(54, 55, 59)

    ADD OBJECT lblBalance AS Label WITH Left = 26, Top = 70, Width = 220, Height = 50, FontName = "Tahoma", FontSize = 11, FontBold = .T., BackColor = RGB(255,255,255), BorderStyle = 1
    ADD OBJECT lblReceivable AS Label WITH Left = 270, Top = 70, Width = 220, Height = 50, FontName = "Tahoma", FontSize = 11, FontBold = .T., BackColor = RGB(255,255,255), BorderStyle = 1
    ADD OBJECT lblPayable AS Label WITH Left = 514, Top = 70, Width = 220, Height = 50, FontName = "Tahoma", FontSize = 11, FontBold = .T., BackColor = RGB(255,255,255), BorderStyle = 1
    ADD OBJECT lblIncome AS Label WITH Left = 26, Top = 138, Width = 220, Height = 50, FontName = "Tahoma", FontSize = 11, FontBold = .T., BackColor = RGB(255,255,255), BorderStyle = 1
    ADD OBJECT lblExpense AS Label WITH Left = 270, Top = 138, Width = 220, Height = 50, FontName = "Tahoma", FontSize = 11, FontBold = .T., BackColor = RGB(255,255,255), BorderStyle = 1

    ADD OBJECT lblRecent AS Label WITH ;
        Caption = "Recent Transactions", Left = 26, Top = 220, Width = 220, Height = 22, ;
        FontName = "Tahoma", FontSize = 10, FontBold = .T., BackStyle = 0

    ADD OBJECT grdRecent AS Grid WITH ;
        Left = 26, Top = 246, Width = 708, Height = 210, ;
        RecordSource = "transactions", ReadOnly = .T., DeleteMark = .F.

    ADD OBJECT cmdRefresh AS CommandButton WITH ;
        Caption = "\<Refresh", Left = 636, Top = 466, Width = 98, Height = 28, ;
        FontName = "Tahoma", FontSize = 8

    PROCEDURE Init
        THIS.RefreshDashboard()
    ENDPROC

    PROCEDURE RefreshDashboard
        LOCAL lnBalance, lnReceivable, lnPayable, lnIncome, lnExpense
        STORE 0 TO lnBalance, lnReceivable, lnPayable, lnIncome, lnExpense

        SELECT transactions
        SCAN
            IF paid
                lnBalance = lnBalance + IIF(tran_type == "income", amount, -amount)
            ELSE
                IF tran_type == "income"
                    lnReceivable = lnReceivable + amount
                ELSE
                    lnPayable = lnPayable + amount
                ENDIF
            ENDIF

            IF MONTH(due_date) == MONTH(DATE()) AND YEAR(due_date) == YEAR(DATE())
                IF tran_type == "income"
                    lnIncome = lnIncome + amount
                ELSE
                    lnExpense = lnExpense + amount
                ENDIF
            ENDIF
        ENDSCAN

        THIS.lblBalance.Caption = " Current Balance" + CHR(13) + " " + goApp.Money(lnBalance)
        THIS.lblReceivable.Caption = " Receivable" + CHR(13) + " " + goApp.Money(lnReceivable)
        THIS.lblPayable.Caption = " Payable" + CHR(13) + " " + goApp.Money(lnPayable)
        THIS.lblIncome.Caption = " Monthly Income" + CHR(13) + " " + goApp.Money(lnIncome)
        THIS.lblExpense.Caption = " Monthly Expenses" + CHR(13) + " " + goApp.Money(lnExpense)

        THIS.grdRecent.RecordSource = ""
        SELECT tran_id, tran_type, descript, category, amount, due_date, paid ;
            FROM transactions ;
            ORDER BY due_date DESC ;
            INTO CURSOR curRecent READWRITE
        THIS.grdRecent.RecordSource = "curRecent"
        THIS.grdRecent.Refresh()
    ENDPROC

    PROCEDURE cmdRefresh.Click
        THISFORM.RefreshDashboard()
    ENDPROC
ENDDEFINE

