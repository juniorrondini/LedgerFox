*------------------------------------------------------------
* Customer CRUD module
*------------------------------------------------------------

DEFINE CLASS LedgerFoxCustomersForm AS Form
    Caption = "Customers"
    Width = 780
    Height = 510
    BorderStyle = 2
    MaxButton = .F.
    BackColor = RGB(246, 239, 224)
    cMode = "view"

    ADD OBJECT lblTitle AS Label WITH Caption = "Customers", Left = 18, Top = 14, Width = 220, Height = 28, FontName = "Tahoma", FontSize = 16, FontBold = .T., BackStyle = 0
    ADD OBJECT txtSearch AS TextBox WITH Left = 500, Top = 18, Width = 170, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdSearch AS CommandButton WITH Caption = "\<Search", Left = 680, Top = 17, Width = 76, Height = 26, FontName = "Tahoma", FontSize = 8

    ADD OBJECT grdCustomers AS Grid WITH Left = 18, Top = 58, Width = 738, Height = 210, ReadOnly = .T., DeleteMark = .F.

    ADD OBJECT lblName AS Label WITH Caption = "Name", Left = 24, Top = 288, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtName AS TextBox WITH Left = 112, Top = 284, Width = 230, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblCompany AS Label WITH Caption = "Company", Left = 376, Top = 288, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtCompany AS TextBox WITH Left = 464, Top = 284, Width = 230, Height = 24, FontName = "Tahoma", FontSize = 8

    ADD OBJECT lblPhone AS Label WITH Caption = "Phone", Left = 24, Top = 322, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtPhone AS TextBox WITH Left = 112, Top = 318, Width = 230, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblEmail AS Label WITH Caption = "Email", Left = 376, Top = 322, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtEmail AS TextBox WITH Left = 464, Top = 318, Width = 230, Height = 24, FontName = "Tahoma", FontSize = 8

    ADD OBJECT lblTaxId AS Label WITH Caption = "Tax ID", Left = 24, Top = 356, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtTaxId AS TextBox WITH Left = 112, Top = 352, Width = 230, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblNotes AS Label WITH Caption = "Notes", Left = 376, Top = 356, Width = 80, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT edtNotes AS EditBox WITH Left = 464, Top = 352, Width = 230, Height = 58, FontName = "Tahoma", FontSize = 8

    ADD OBJECT cmdNew AS CommandButton WITH Caption = "\<New", Left = 24, Top = 450, Width = 78, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdEdit AS CommandButton WITH Caption = "\<Edit", Left = 110, Top = 450, Width = 78, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdSave AS CommandButton WITH Caption = "\<Save", Left = 196, Top = 450, Width = 78, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdDelete AS CommandButton WITH Caption = "\<Delete", Left = 282, Top = 450, Width = 78, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdPrint AS CommandButton WITH Caption = "\<Print List", Left = 368, Top = 450, Width = 92, Height = 28, FontName = "Tahoma", FontSize = 8

    PROCEDURE Init
        THIS.LoadGrid("")
        THIS.BindCurrent()
    ENDPROC

    PROCEDURE LoadGrid(tcFilter)
        THIS.grdCustomers.RecordSource = ""

        IF EMPTY(tcFilter)
            SELECT customer_id, name, company, phone, email, created_at ;
                FROM customers ;
                ORDER BY name ;
                INTO CURSOR curCustomers READWRITE
        ELSE
            SELECT customer_id, name, company, phone, email, created_at ;
                FROM customers ;
                WHERE UPPER(name + company + email) LIKE "%" + UPPER(tcFilter) + "%" ;
                ORDER BY name ;
                INTO CURSOR curCustomers READWRITE
        ENDIF

        THIS.grdCustomers.RecordSource = "curCustomers"
        THIS.grdCustomers.Refresh()
    ENDPROC

    PROCEDURE BindCurrent
        IF USED("curCustomers") AND RECCOUNT("curCustomers") > 0
            SELECT curCustomers
            GO TOP
            THIS.LoadCustomer(curCustomers.customer_id)
        ELSE
            THIS.ClearFields()
        ENDIF
    ENDPROC

    PROCEDURE LoadCustomer(tcId)
        SELECT customers
        LOCATE FOR customer_id == tcId
        IF FOUND()
            THIS.txtName.Value = name
            THIS.txtCompany.Value = company
            THIS.txtPhone.Value = phone
            THIS.txtEmail.Value = email
            THIS.txtTaxId.Value = tax_id
            THIS.edtNotes.Value = notes
        ENDIF
    ENDPROC

    PROCEDURE ClearFields
        THIS.txtName.Value = ""
        THIS.txtCompany.Value = ""
        THIS.txtPhone.Value = ""
        THIS.txtEmail.Value = ""
        THIS.txtTaxId.Value = ""
        THIS.edtNotes.Value = ""
    ENDPROC

    PROCEDURE SaveCustomer
        LOCAL lcId, llNew

        IF EMPTY(ALLTRIM(THIS.txtName.Value))
            MESSAGEBOX("Customer name is required.", 48, "LedgerFox")
            THIS.txtName.SetFocus()
            RETURN
        ENDIF

        llNew = (THIS.cMode == "new")
        SELECT customers

        IF llNew
            lcId = goApp.NewId("CUS")
            APPEND BLANK
            REPLACE customer_id WITH lcId, created_at WITH DATE()
        ELSE
            IF !USED("curCustomers") OR EOF("curCustomers")
                MESSAGEBOX("Select a customer to edit.", 48, "LedgerFox")
                RETURN
            ENDIF
            lcId = curCustomers.customer_id
            LOCATE FOR customer_id == lcId
        ENDIF

        REPLACE name WITH ALLTRIM(THIS.txtName.Value), ;
            company WITH ALLTRIM(THIS.txtCompany.Value), ;
            phone WITH ALLTRIM(THIS.txtPhone.Value), ;
            email WITH ALLTRIM(THIS.txtEmail.Value), ;
            tax_id WITH ALLTRIM(THIS.txtTaxId.Value), ;
            notes WITH ALLTRIM(THIS.edtNotes.Value), ;
            updated_at WITH DATETIME()

        goApp.LogEvent("INFO", "Customer saved: " + lcId)
        THIS.cMode = "view"
        THIS.LoadGrid(THIS.txtSearch.Value)
        THIS.LoadCustomer(lcId)
    ENDPROC

    PROCEDURE cmdSearch.Click
        THISFORM.LoadGrid(ALLTRIM(THISFORM.txtSearch.Value))
        THISFORM.BindCurrent()
    ENDPROC

    PROCEDURE cmdNew.Click
        THISFORM.cMode = "new"
        THISFORM.ClearFields()
        THISFORM.txtName.SetFocus()
    ENDPROC

    PROCEDURE cmdEdit.Click
        THISFORM.cMode = "edit"
        THISFORM.txtName.SetFocus()
    ENDPROC

    PROCEDURE cmdSave.Click
        THISFORM.SaveCustomer()
    ENDPROC

    PROCEDURE cmdDelete.Click
        LOCAL lcId
        IF !goApp.RequireAdmin()
            RETURN
        ENDIF

        IF !USED("curCustomers") OR EOF("curCustomers")
            RETURN
        ENDIF

        lcId = curCustomers.customer_id
        IF MESSAGEBOX("Delete selected customer?", 36, "LedgerFox") = 6
            SELECT customers
            LOCATE FOR customer_id == lcId
            IF FOUND()
                DELETE
                goApp.LogEvent("WARN", "Customer deleted: " + lcId)
                THISFORM.LoadGrid(THISFORM.txtSearch.Value)
                THISFORM.BindCurrent()
            ENDIF
        ENDIF
    ENDPROC

    PROCEDURE cmdPrint.Click
        LOCAL loReport
        loReport = CREATEOBJECT("LedgerFoxReportService")
        loReport.ShowPreview("customers")
    ENDPROC

    PROCEDURE grdCustomers.AfterRowColChange
        LPARAMETERS nColIndex
        IF USED("curCustomers") AND !EOF("curCustomers")
            THISFORM.LoadCustomer(curCustomers.customer_id)
        ENDIF
    ENDPROC
ENDDEFINE

