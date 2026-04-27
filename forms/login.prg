*------------------------------------------------------------
* LedgerFox login form
* Demo users: admin/admin and demo/demo
*------------------------------------------------------------

DEFINE CLASS LedgerFoxLoginForm AS Form
    Caption = "LedgerFox Login"
    Width = 430
    Height = 300
    AutoCenter = .T.
    BorderStyle = 2
    MaxButton = .F.
    MinButton = .F.
    BackColor = RGB(246, 239, 224)

    ADD OBJECT shpHeader AS Shape WITH ;
        Left = 0, Top = 0, Width = 430, Height = 70, ;
        BackColor = RGB(186, 91, 31), BorderColor = RGB(186, 91, 31)

    ADD OBJECT lblTitle AS Label WITH ;
        Caption = "LedgerFox", Left = 24, Top = 14, Width = 250, Height = 28, ;
        FontName = "Tahoma", FontSize = 18, FontBold = .T., ;
        ForeColor = RGB(255, 248, 235), BackStyle = 0

    ADD OBJECT lblSubtitle AS Label WITH ;
        Caption = "Retro Financial Manager", Left = 26, Top = 42, Width = 250, Height = 18, ;
        FontName = "Tahoma", FontSize = 8, ;
        ForeColor = RGB(255, 238, 209), BackStyle = 0

    ADD OBJECT lblUser AS Label WITH ;
        Caption = "Username", Left = 42, Top = 98, Width = 100, Height = 20, ;
        FontName = "Tahoma", FontSize = 9, BackStyle = 0

    ADD OBJECT txtUser AS TextBox WITH ;
        Left = 150, Top = 94, Width = 220, Height = 24, ;
        FontName = "Tahoma", FontSize = 9

    ADD OBJECT lblPassword AS Label WITH ;
        Caption = "Password", Left = 42, Top = 132, Width = 100, Height = 20, ;
        FontName = "Tahoma", FontSize = 9, BackStyle = 0

    ADD OBJECT txtPassword AS TextBox WITH ;
        Left = 150, Top = 128, Width = 220, Height = 24, ;
        PasswordChar = "*", FontName = "Tahoma", FontSize = 9

    ADD OBJECT chkRemember AS CheckBox WITH ;
        Caption = "Remember last user", Left = 150, Top = 164, Width = 180, Height = 22, ;
        FontName = "Tahoma", FontSize = 9, BackStyle = 0, Value = .T.

    ADD OBJECT lblHint AS Label WITH ;
        Caption = "Demo accounts: admin/admin or demo/demo", ;
        Left = 42, Top = 202, Width = 320, Height = 18, ;
        FontName = "Tahoma", FontSize = 8, ForeColor = RGB(80, 80, 80), BackStyle = 0

    ADD OBJECT cmdLogin AS CommandButton WITH ;
        Caption = "\<Login", Left = 190, Top = 232, Width = 86, Height = 28, ;
        FontName = "Tahoma", FontSize = 9

    ADD OBJECT cmdCancel AS CommandButton WITH ;
        Caption = "\<Cancel", Left = 284, Top = 232, Width = 86, Height = 28, ;
        FontName = "Tahoma", FontSize = 9

    PROCEDURE Init
        THIS.txtUser.Value = goApp.GetRememberedUser()
        IF EMPTY(THIS.txtUser.Value)
            THIS.txtUser.SetFocus()
        ELSE
            THIS.txtPassword.SetFocus()
        ENDIF
    ENDPROC

    PROCEDURE cmdLogin.Click
        LOCAL lcUser, lcPassword
        lcUser = ALLTRIM(THISFORM.txtUser.Value)
        lcPassword = ALLTRIM(THISFORM.txtPassword.Value)

        IF EMPTY(lcUser) OR EMPTY(lcPassword)
            MESSAGEBOX("Enter both username and password.", 48, "LedgerFox")
            RETURN
        ENDIF

        IF goApp.ValidateLogin(lcUser, lcPassword, THISFORM.chkRemember.Value)
            THISFORM.Release()
        ELSE
            MESSAGEBOX("Invalid credentials or inactive account.", 16, "LedgerFox")
            THISFORM.txtPassword.Value = ""
            THISFORM.txtPassword.SetFocus()
        ENDIF
    ENDPROC

    PROCEDURE cmdCancel.Click
        CLEAR EVENTS
        THISFORM.Release()
    ENDPROC
ENDDEFINE

