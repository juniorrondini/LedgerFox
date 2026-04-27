*------------------------------------------------------------
* Transaction CRUD module
*------------------------------------------------------------

DEFINE CLASS LedgerFoxTransactionsForm AS Form
    Caption = "Transactions"
    Width = 820
    Height = 540
    BorderStyle = 2
    MaxButton = .F.
    BackColor = RGB(246, 239, 224)
    cMode = "view"

    ADD OBJECT lblTitle AS Label WITH Caption = "Transactions", Left = 18, Top = 14, Width = 260, Height = 28, FontName = "Tahoma", FontSize = 16, FontBold = .T., BackStyle = 0
    ADD OBJECT cboFilterType AS ComboBox WITH Left = 500, Top = 18, Width = 110, Height = 24, Style = 2, FontName = "Tahoma", FontSize = 8
    ADD OBJECT spnMonth AS Spinner WITH Left = 620, Top = 18, Width = 54, Height = 24, KeyboardHighValue = 12, KeyboardLowValue = 1, SpinnerHighValue = 12, SpinnerLowValue = 1
    ADD OBJECT cmdFilter AS CommandButton WITH Caption = "\<Filter", Left = 686, Top = 17, Width = 86, Height = 26, FontName = "Tahoma", FontSize = 8

    ADD OBJECT grdTransactions AS Grid WITH Left = 18, Top = 58, Width = 754, Height = 220, ReadOnly = .T., DeleteMark = .F.

    ADD OBJECT lblType AS Label WITH Caption = "Type", Left = 24, Top = 302, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT cboType AS ComboBox WITH Left = 112, Top = 298, Width = 120, Height = 24, Style = 2, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblCategory AS Label WITH Caption = "Category", Left = 252, Top = 302, Width = 70, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtCategory AS TextBox WITH Left = 326, Top = 298, Width = 150, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblAmount AS Label WITH Caption = "Amount", Left = 496, Top = 302, Width = 60, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtAmount AS TextBox WITH Left = 560, Top = 298, Width = 120, Height = 24, InputMask = "9999999.99", FontName = "Tahoma", FontSize = 8

    ADD OBJECT lblDesc AS Label WITH Caption = "Description", Left = 24, Top = 336, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtDesc AS TextBox WITH Left = 112, Top = 332, Width = 364, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblDue AS Label WITH Caption = "Due Date", Left = 496, Top = 336, Width = 60, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtDueDate AS TextBox WITH Left = 560, Top = 332, Width = 120, Height = 24, Value = DATE(), FontName = "Tahoma", FontSize = 8

    ADD OBJECT lblCustomer AS Label WITH Caption = "Customer ID", Left = 24, Top = 370, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtCustomer AS TextBox WITH Left = 112, Top = 366, Width = 120, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT chkPaid AS CheckBox WITH Caption = "Paid", Left = 252, Top = 366, Width = 80, Height = 22, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT lblNotes AS Label WITH Caption = "Notes", Left = 24, Top = 404, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT edtNotes AS EditBox WITH Left = 112, Top = 400, Width = 568, Height = 48, FontName = "Tahoma", FontSize = 8

    ADD OBJECT cmdNew AS CommandButton WITH Caption = "\<New", Left = 24, Top = 482, Width = 78, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdEdit AS CommandButton WITH Caption = "\<Edit", Left = 110, Top = 482, Width = 78, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdSave AS CommandButton WITH Caption = "\<Save", Left = 196, Top = 482, Width = 78, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdDelete AS CommandButton WITH Caption = "\<Delete", Left = 282, Top = 482, Width = 78, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdPaid AS CommandButton WITH Caption = "\<Mark Paid", Left = 368, Top = 482, Width = 94, Height = 28, FontName = "Tahoma", FontSize = 8

    PROCEDURE Init
        THIS.cboType.AddItem("income")
        THIS.cboType.AddItem("expense")
        THIS.cboFilterType.AddItem("all")
        THIS.cboFilterType.AddItem("income")
        THIS.cboFilterType.AddItem("expense")
        THIS.cboFilterType.Value = "all"
        THIS.spnMonth.Value = MONTH(DATE())
        THIS.LoadGrid()
        THIS.BindCurrent()
    ENDPROC

    PROCEDURE LoadGrid
        LOCAL lcType, lnMonth
        lcType = ALLTRIM(THIS.cboFilterType.Value)
        lnMonth = THIS.spnMonth.Value

        THIS.grdTransactions.RecordSource = ""

        IF lcType == "all"
            SELECT tran_id, tran_type, descript, category, amount, due_date, paid, customer_id ;
                FROM transactions ;
                WHERE MONTH(due_date) = lnMonth AND YEAR(due_date) = YEAR(DATE()) ;
                ORDER BY due_date DESC ;
                INTO CURSOR curTransactions READWRITE
        ELSE
            SELECT tran_id, tran_type, descript, category, amount, due_date, paid, customer_id ;
                FROM transactions ;
                WHERE tran_type == lcType ;
                AND MONTH(due_date) = lnMonth AND YEAR(due_date) = YEAR(DATE()) ;
                ORDER BY due_date DESC ;
                INTO CURSOR curTransactions READWRITE
        ENDIF

        THIS.grdTransactions.RecordSource = "curTransactions"
        THIS.grdTransactions.Refresh()
    ENDPROC

    PROCEDURE BindCurrent
        IF USED("curTransactions") AND RECCOUNT("curTransactions") > 0
            SELECT curTransactions
            GO TOP
            THIS.LoadTransaction(curTransactions.tran_id)
        ELSE
            THIS.ClearFields()
        ENDIF
    ENDPROC

    PROCEDURE LoadTransaction(tcId)
        SELECT transactions
        LOCATE FOR tran_id == tcId
        IF FOUND()
            THIS.cboType.Value = tran_type
            THIS.txtCategory.Value = category
            THIS.txtAmount.Value = amount
            THIS.txtDesc.Value = descript
            THIS.txtDueDate.Value = due_date
            THIS.txtCustomer.Value = customer_id
            THIS.chkPaid.Value = paid
            THIS.edtNotes.Value = notes
        ENDIF
    ENDPROC

    PROCEDURE ClearFields
        THIS.cboType.Value = "income"
        THIS.txtCategory.Value = ""
        THIS.txtAmount.Value = 0
        THIS.txtDesc.Value = ""
        THIS.txtDueDate.Value = DATE()
        THIS.txtCustomer.Value = ""
        THIS.chkPaid.Value = .F.
        THIS.edtNotes.Value = ""
    ENDPROC

    PROCEDURE SaveTransaction
        LOCAL lcId, lnAmount, ldDue

        lnAmount = VAL(TRANSFORM(THIS.txtAmount.Value))
        IF lnAmount <= 0
            MESSAGEBOX("Amount must be greater than zero.", 48, "LedgerFox")
            THIS.txtAmount.SetFocus()
            RETURN
        ENDIF

        IF EMPTY(ALLTRIM(THIS.txtDesc.Value))
            MESSAGEBOX("Description is required.", 48, "LedgerFox")
            RETURN
        ENDIF

        ldDue = IIF(VARTYPE(THIS.txtDueDate.Value) = "D", THIS.txtDueDate.Value, CTOD(THIS.txtDueDate.Value))

        SELECT transactions
        IF THIS.cMode == "new"
            lcId = goApp.NewId("TRN")
            APPEND BLANK
            REPLACE tran_id WITH lcId, created_at WITH DATE()
        ELSE
            IF !USED("curTransactions") OR EOF("curTransactions")
                MESSAGEBOX("Select a transaction to edit.", 48, "LedgerFox")
                RETURN
            ENDIF
            lcId = curTransactions.tran_id
            LOCATE FOR tran_id == lcId
        ENDIF

        REPLACE tran_type WITH ALLTRIM(THIS.cboType.Value), ;
            descript WITH ALLTRIM(THIS.txtDesc.Value), ;
            category WITH ALLTRIM(THIS.txtCategory.Value), ;
            amount WITH lnAmount, ;
            due_date WITH ldDue, ;
            paid WITH THIS.chkPaid.Value, ;
            paid_date WITH IIF(THIS.chkPaid.Value, DATE(), {}), ;
            customer_id WITH ALLTRIM(THIS.txtCustomer.Value), ;
            notes WITH ALLTRIM(THIS.edtNotes.Value), ;
            updated_at WITH DATETIME()

        goApp.LogEvent("INFO", "Transaction saved: " + lcId)
        THIS.cMode = "view"
        THIS.LoadGrid()
        THIS.LoadTransaction(lcId)
    ENDPROC

    PROCEDURE cmdFilter.Click
        THISFORM.LoadGrid()
        THISFORM.BindCurrent()
    ENDPROC

    PROCEDURE cmdNew.Click
        THISFORM.cMode = "new"
        THISFORM.ClearFields()
        THISFORM.txtDesc.SetFocus()
    ENDPROC

    PROCEDURE cmdEdit.Click
        THISFORM.cMode = "edit"
        THISFORM.txtDesc.SetFocus()
    ENDPROC

    PROCEDURE cmdSave.Click
        THISFORM.SaveTransaction()
    ENDPROC

    PROCEDURE cmdDelete.Click
        LOCAL lcId
        IF !goApp.RequireAdmin()
            RETURN
        ENDIF

        IF !USED("curTransactions") OR EOF("curTransactions")
            RETURN
        ENDIF

        lcId = curTransactions.tran_id
        IF MESSAGEBOX("Delete selected transaction?", 36, "LedgerFox") = 6
            SELECT transactions
            LOCATE FOR tran_id == lcId
            IF FOUND()
                DELETE
                goApp.LogEvent("WARN", "Transaction deleted: " + lcId)
                THISFORM.LoadGrid()
                THISFORM.BindCurrent()
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE cmdPaid.Click
        IF !USED("curTransactions") OR EOF("curTransactions")
            RETURN
        ENDIF

        SELECT transactions
        LOCATE FOR tran_id == curTransactions.tran_id
        IF FOUND()
            REPLACE paid WITH .T., paid_date WITH DATE(), updated_at WITH DATETIME()
            goApp.LogEvent("INFO", "Transaction marked paid: " + tran_id)
            THISFORM.LoadGrid()
            THISFORM.BindCurrent()
        ENDIF
    ENDPROC

    PROCEDURE grdTransactions.AfterRowColChange
        LPARAMETERS nColIndex
        IF USED("curTransactions") AND !EOF("curTransactions")
            THISFORM.LoadTransaction(curTransactions.tran_id)
        ENDIF
    ENDPROC
ENDDEFINE

