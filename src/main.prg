*------------------------------------------------------------
* LedgerFox - Visual FoxPro desktop financial manager
* Entry point. Run with: DO src\main.prg
*------------------------------------------------------------

CLEAR
SET TALK OFF
SET SAFETY OFF
SET EXCLUSIVE OFF
SET DELETED ON
SET CENTURY ON
SET DATE TO AMERICAN
SET HOURS TO 24
SET MULTILOCKS ON

DO src\ledgerfox_app.prg
DO database\schema.prg
DO forms\login.prg
DO forms\shell.prg
DO forms\dashboard.prg
DO forms\customers.prg
DO forms\transactions.prg
DO forms\categories.prg
DO forms\reports.prg
DO forms\backup.prg
DO forms\settings.prg
DO reports\ledgerfox_reports.prg

PUBLIC goApp
goApp = CREATEOBJECT("LedgerFoxApp")
goApp.Bootstrap()

IF goApp.lRequireLogin
    loLogin = CREATEOBJECT("LedgerFoxLoginForm")
    loLogin.Show(1)

    IF EMPTY(goApp.cCurrentUser)
        RETURN
    ENDIF
ENDIF

loShell = CREATEOBJECT("LedgerFoxShellForm")
loShell.Show()

READ EVENTS
