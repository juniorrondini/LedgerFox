*------------------------------------------------------------
* Source-driven report preview and printing
* Avoids binary FRX dependencies so the portfolio remains readable.
*------------------------------------------------------------

DEFINE CLASS LedgerFoxReportService AS Custom
    FUNCTION BuildReport(tcReport)
        DO CASE
        CASE tcReport == "cashflow"
            RETURN THIS.CashFlowReport()
        CASE tcReport == "monthly"
            RETURN THIS.MonthlySummary()
        CASE tcReport == "receivables"
            RETURN THIS.OpenItems("income")
        CASE tcReport == "payables"
            RETURN THIS.OpenItems("expense")
        CASE tcReport == "statement"
            RETURN THIS.CustomerStatement()
        CASE tcReport == "expenses"
            RETURN THIS.ExpenseByCategory()
        CASE tcReport == "customers"
            RETURN THIS.CustomerList()
        OTHERWISE
            RETURN "Unknown report."
        ENDCASE
    ENDFUNC

    PROCEDURE ShowPreview(tcReport)
        LOCAL loPreview
        loPreview = CREATEOBJECT("LedgerFoxReportPreviewForm")
        loPreview.edtPreview.Value = THIS.BuildReport(tcReport)
        loPreview.Show(1)
    ENDPROC

    PROCEDURE PrintReport(tcReport)
        LOCAL lcText
        lcText = THIS.BuildReport(tcReport)
        SET PRINTER ON
        ? lcText
        SET PRINTER OFF
        MESSAGEBOX("Report sent to printer.", 64, "LedgerFox")
    ENDPROC

    FUNCTION Header(tcTitle)
        LOCAL lcHeader
        lcHeader = goApp.cCompanyName + CHR(13)
        lcHeader = lcHeader + "LedgerFox - " + tcTitle + CHR(13)
        lcHeader = lcHeader + REPLICATE("-", 76) + CHR(13)
        lcHeader = lcHeader + "Generated: " + DTOC(DATE()) + " " + TIME() + CHR(13) + CHR(13)
        RETURN lcHeader
    ENDFUNC

    FUNCTION Footer
        RETURN CHR(13) + REPLICATE("-", 76) + CHR(13) + goApp.cReportFooter
    ENDFUNC

    FUNCTION CashFlowReport
        LOCAL lcText, lnIncome, lnExpense
        STORE 0 TO lnIncome, lnExpense
        lcText = THIS.Header("Cash Flow Report")

        SELECT transactions
        SCAN FOR paid
            IF tran_type == "income"
                lnIncome = lnIncome + amount
            ELSE
                lnExpense = lnExpense + amount
            ENDIF
            lcText = lcText + PADR(DTOC(due_date), 12) + PADR(UPPER(tran_type), 10) + ;
                PADR(descript, 36) + goApp.Money(amount) + CHR(13)
        ENDSCAN

        lcText = lcText + CHR(13) + "Total Income:   " + goApp.Money(lnIncome) + CHR(13)
        lcText = lcText + "Total Expenses: " + goApp.Money(lnExpense) + CHR(13)
        lcText = lcText + "Net Cash Flow:  " + goApp.Money(lnIncome - lnExpense) + CHR(13)
        RETURN lcText + THIS.Footer()
    ENDFUNC

    FUNCTION MonthlySummary
        LOCAL lcText, lnIncome, lnExpense
        STORE 0 TO lnIncome, lnExpense
        lcText = THIS.Header("Monthly Summary")

        SELECT transactions
        SCAN FOR MONTH(due_date) = MONTH(DATE()) AND YEAR(due_date) = YEAR(DATE())
            IF tran_type == "income"
                lnIncome = lnIncome + amount
            ELSE
                lnExpense = lnExpense + amount
            ENDIF
        ENDSCAN

        lcText = lcText + "Month: " + CMONTH(DATE()) + " " + TRANSFORM(YEAR(DATE())) + CHR(13) + CHR(13)
        lcText = lcText + "Income:   " + goApp.Money(lnIncome) + CHR(13)
        lcText = lcText + "Expenses: " + goApp.Money(lnExpense) + CHR(13)
        lcText = lcText + "Net:      " + goApp.Money(lnIncome - lnExpense) + CHR(13)
        RETURN lcText + THIS.Footer()
    ENDFUNC

    FUNCTION OpenItems(tcType)
        LOCAL lcTitle, lcText, lnTotal
        lnTotal = 0
        lcTitle = IIF(tcType == "income", "Receivables Report", "Payables Report")
        lcText = THIS.Header(lcTitle)

        SELECT transactions
        SCAN FOR tran_type == tcType AND !paid
            lnTotal = lnTotal + amount
            lcText = lcText + PADR(DTOC(due_date), 12) + PADR(descript, 42) + goApp.Money(amount) + CHR(13)
        ENDSCAN

        lcText = lcText + CHR(13) + "Open Total: " + goApp.Money(lnTotal) + CHR(13)
        RETURN lcText + THIS.Footer()
    ENDFUNC

    FUNCTION CustomerStatement
        LOCAL lcText, lcCustomer, lnTotal
        lnTotal = 0
        lcText = THIS.Header("Customer Statement")

        SELECT customers
        SCAN
            lcCustomer = customer_id
            lcText = lcText + CHR(13) + name + " - " + company + CHR(13)
            SELECT transactions
            SCAN FOR customer_id == lcCustomer
                lnTotal = lnTotal + IIF(tran_type == "income", amount, -amount)
                lcText = lcText + "  " + DTOC(due_date) + "  " + PADR(descript, 38) + goApp.Money(amount) + CHR(13)
            ENDSCAN
            SELECT customers
        ENDSCAN

        lcText = lcText + CHR(13) + "Statement Total: " + goApp.Money(lnTotal) + CHR(13)
        RETURN lcText + THIS.Footer()
    ENDFUNC

    FUNCTION ExpenseByCategory
        LOCAL lcText, lnTotal, lcCategory
        lcText = THIS.Header("Expense by Category")

        SELECT categories
        SCAN FOR tran_type == "expense" AND active
            lcCategory = name
            lnTotal = 0
            SELECT transactions
            SCAN FOR tran_type == "expense" AND category == lcCategory
                lnTotal = lnTotal + amount
            ENDSCAN
            IF lnTotal > 0
                lcText = lcText + PADR(lcCategory, 34) + goApp.Money(lnTotal) + CHR(13)
            ENDIF
            SELECT categories
        ENDSCAN

        RETURN lcText + THIS.Footer()
    ENDFUNC

    FUNCTION CustomerList
        LOCAL lcText
        lcText = THIS.Header("Customer List")
        SELECT customers
        SCAN
            lcText = lcText + PADR(name, 24) + PADR(company, 28) + phone + CHR(13)
        ENDSCAN
        RETURN lcText + THIS.Footer()
    ENDFUNC
ENDDEFINE

DEFINE CLASS LedgerFoxReportPreviewForm AS Form
    Caption = "LedgerFox Report Preview"
    Width = 720
    Height = 560
    AutoCenter = .T.
    BorderStyle = 2
    BackColor = RGB(246, 239, 224)

    ADD OBJECT edtPreview AS EditBox WITH ;
        Left = 18, Top = 18, Width = 680, Height = 468, ;
        ReadOnly = .T., FontName = "Consolas", FontSize = 9, ;
        BackColor = RGB(255,255,255)

    ADD OBJECT cmdPrint AS CommandButton WITH Caption = "\<Print", Left = 504, Top = 506, Width = 88, Height = 30, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdClose AS CommandButton WITH Caption = "\<Close", Left = 610, Top = 506, Width = 88, Height = 30, FontName = "Tahoma", FontSize = 8

    PROCEDURE cmdPrint.Click
        SET PRINTER ON
        ? THISFORM.edtPreview.Value
        SET PRINTER OFF
    ENDPROC

    PROCEDURE cmdClose.Click
        THISFORM.Release()
    ENDPROC
ENDDEFINE

