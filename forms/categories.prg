*------------------------------------------------------------
* Category maintenance
*------------------------------------------------------------

DEFINE CLASS LedgerFoxCategoriesForm AS Form
    Caption = "Categories"
    Width = 600
    Height = 430
    BorderStyle = 2
    MaxButton = .F.
    BackColor = RGB(246, 239, 224)
    cMode = "view"

    ADD OBJECT lblTitle AS Label WITH Caption = "Categories", Left = 18, Top = 14, Width = 220, Height = 28, FontName = "Tahoma", FontSize = 16, FontBold = .T., BackStyle = 0
    ADD OBJECT grdCategories AS Grid WITH Left = 18, Top = 58, Width = 548, Height = 210, RecordSource = "categories", ReadOnly = .T., DeleteMark = .F.
    ADD OBJECT lblName AS Label WITH Caption = "Name", Left = 28, Top = 294, Width = 70, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT txtName AS TextBox WITH Left = 104, Top = 290, Width = 210, Height = 24, FontName = "Tahoma", FontSize = 8
    ADD OBJECT lblType AS Label WITH Caption = "Type", Left = 334, Top = 294, Width = 45, Height = 18, FontName = "Tahoma", FontSize = 8, BackStyle = 0
    ADD OBJECT cboType AS ComboBox WITH Left = 382, Top = 290, Width = 120, Height = 24, FontName = "Tahoma", FontSize = 8, Style = 2
    ADD OBJECT chkActive AS CheckBox WITH Caption = "Active", Left = 104, Top = 324, Width = 120, Height = 22, FontName = "Tahoma", FontSize = 8, BackStyle = 0, Value = .T.
    ADD OBJECT cmdNew AS CommandButton WITH Caption = "\<New", Left = 104, Top = 366, Width = 74, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdEdit AS CommandButton WITH Caption = "\<Edit", Left = 186, Top = 366, Width = 74, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdSave AS CommandButton WITH Caption = "\<Save", Left = 268, Top = 366, Width = 74, Height = 28, FontName = "Tahoma", FontSize = 8
    ADD OBJECT cmdDelete AS CommandButton WITH Caption = "\<Delete", Left = 350, Top = 366, Width = 74, Height = 28, FontName = "Tahoma", FontSize = 8

    PROCEDURE Init
        THIS.cboType.AddItem("income")
        THIS.cboType.AddItem("expense")
        THIS.grdCategories.RecordSource = "categories"
        THIS.LoadCurrent()
    ENDPROC

    PROCEDURE LoadCurrent
        IF USED("categories") AND RECCOUNT("categories") > 0
            SELECT categories
            THIS.txtName.Value = name
            THIS.cboType.Value = tran_type
            THIS.chkActive.Value = active
        ENDIF
    ENDPROC

    PROCEDURE ClearFields
        THIS.txtName.Value = ""
        THIS.cboType.Value = "expense"
        THIS.chkActive.Value = .T.
    ENDPROC

    PROCEDURE SaveCategory
        IF EMPTY(ALLTRIM(THIS.txtName.Value))
            MESSAGEBOX("Category name is required.", 48, "LedgerFox")
            RETURN
        ENDIF

        IF EMPTY(THIS.cboType.Value)
            MESSAGEBOX("Category type is required.", 48, "LedgerFox")
            RETURN
        ENDIF

        SELECT categories
        IF THIS.cMode == "new"
            APPEND BLANK
            REPLACE category_id WITH goApp.NewId("CAT"), created_at WITH DATE()
        ENDIF

        REPLACE name WITH ALLTRIM(THIS.txtName.Value), ;
            tran_type WITH ALLTRIM(THIS.cboType.Value), ;
            active WITH THIS.chkActive.Value

        goApp.LogEvent("INFO", "Category saved")
        THIS.cMode = "view"
        THIS.grdCategories.Refresh()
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
        THISFORM.SaveCategory()
    ENDPROC

    PROCEDURE cmdDelete.Click
        IF !goApp.RequireAdmin()
            RETURN
        ENDIF
        IF MESSAGEBOX("Delete selected category?", 36, "LedgerFox") = 6
            SELECT categories
            DELETE
            THISFORM.grdCategories.Refresh()
            goApp.LogEvent("WARN", "Category deleted")
        ENDIF
    ENDPROC

    PROCEDURE grdCategories.AfterRowColChange
        LPARAMETERS nColIndex
        THISFORM.LoadCurrent()
    ENDPROC
ENDDEFINE

