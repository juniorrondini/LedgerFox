*------------------------------------------------------------
* LedgerFox DBF schema bootstrap
* Creates local tables and seed data when the data folder is empty.
*------------------------------------------------------------

LPARAMETERS tcDataPath

IF EMPTY(tcDataPath)
    tcDataPath = ADDBS(FULLPATH("database\data"))
ENDIF

IF !DIRECTORY(tcDataPath)
    MD (tcDataPath)
ENDIF

DO CreateUsers WITH tcDataPath
DO CreateCustomers WITH tcDataPath
DO CreateCategories WITH tcDataPath
DO CreateTransactions WITH tcDataPath
DO CreateSettings WITH tcDataPath
DO CreateLogs WITH tcDataPath

RETURN

PROCEDURE CreateUsers(tcPath)
    LOCAL lcFile
    lcFile = ADDBS(tcPath) + "users.dbf"

    IF !FILE(lcFile)
        CREATE TABLE (lcFile) ;
            (user_id C(16), username C(30), password_hash C(20), role C(10), ;
            remember L, active L, last_login T, created_at D)

        USE (lcFile) ALIAS users EXCLUSIVE
        INDEX ON UPPER(username) TAG username

        INSERT INTO users (user_id, username, password_hash, role, remember, active, created_at) ;
            VALUES ("USR0001", "admin", UPPER(SYS(2007, "admin")), "admin", .T., .T., DATE())

        INSERT INTO users (user_id, username, password_hash, role, remember, active, created_at) ;
            VALUES ("USR0002", "demo", UPPER(SYS(2007, "demo")), "user", .F., .T., DATE())

        USE IN users
    ENDIF
ENDPROC

PROCEDURE CreateCustomers(tcPath)
    LOCAL lcFile
    lcFile = ADDBS(tcPath) + "customers.dbf"

    IF !FILE(lcFile)
        CREATE TABLE (lcFile) ;
            (customer_id C(16), name C(60), company C(60), phone C(25), ;
            email C(80), tax_id C(30), notes M, created_at D, updated_at T)

        USE (lcFile) ALIAS customers EXCLUSIVE
        INDEX ON UPPER(name) TAG name
        INDEX ON customer_id TAG customer_id

        INSERT INTO customers VALUES ;
            ("CUS0001", "Avery Brooks", "Northstar Office Supply", "(555) 014-1201", ;
            "avery@northstar.example", "12-3456789", "Net 30 customer. Prefers email invoices.", ;
            DATE() - 120, DATETIME())

        INSERT INTO customers VALUES ;
            ("CUS0002", "Marina Costa", "Costa Design Studio", "(555) 014-2449", ;
            "marina@costadesign.example", "", "Monthly design retainer.", ;
            DATE() - 76, DATETIME())

        INSERT INTO customers VALUES ;
            ("CUS0003", "Rafael Stone", "Stone Hardware", "(555) 014-8871", ;
            "billing@stonehardware.example", "98-7654321", "Seasonal invoices around inventory cycles.", ;
            DATE() - 33, DATETIME())

        USE IN customers
    ENDIF
ENDPROC

PROCEDURE CreateCategories(tcPath)
    LOCAL lcFile
    lcFile = ADDBS(tcPath) + "categories.dbf"

    IF !FILE(lcFile)
        CREATE TABLE (lcFile) ;
            (category_id C(16), name C(40), tran_type C(10), active L, created_at D)

        USE (lcFile) ALIAS categories EXCLUSIVE
        INDEX ON UPPER(name) TAG name
        INDEX ON tran_type TAG tran_type

        INSERT INTO categories VALUES ("CAT0001", "Sales", "income", .T., DATE())
        INSERT INTO categories VALUES ("CAT0002", "Consulting", "income", .T., DATE())
        INSERT INTO categories VALUES ("CAT0003", "Rent", "expense", .T., DATE())
        INSERT INTO categories VALUES ("CAT0004", "Utilities", "expense", .T., DATE())
        INSERT INTO categories VALUES ("CAT0005", "Taxes", "expense", .T., DATE())
        INSERT INTO categories VALUES ("CAT0006", "Payroll", "expense", .T., DATE())
        INSERT INTO categories VALUES ("CAT0007", "Marketing", "expense", .T., DATE())
        INSERT INTO categories VALUES ("CAT0008", "Misc", "expense", .T., DATE())

        USE IN categories
    ENDIF
ENDPROC

PROCEDURE CreateTransactions(tcPath)
    LOCAL lcFile
    lcFile = ADDBS(tcPath) + "transactions.dbf"

    IF !FILE(lcFile)
        CREATE TABLE (lcFile) ;
            (tran_id C(16), tran_type C(10), descript C(80), category C(40), ;
            amount N(12,2), due_date D, paid L, paid_date D, customer_id C(16), ;
            notes M, created_at D, updated_at T)

        USE (lcFile) ALIAS transactions EXCLUSIVE
        INDEX ON tran_id TAG tran_id
        INDEX ON tran_type TAG tran_type
        INDEX ON due_date TAG due_date
        INDEX ON customer_id TAG customer_id

        INSERT INTO transactions VALUES ;
            ("TRN0001", "income", "Office supply invoice", "Sales", 2450.00, ;
            DATE() - 15, .T., DATE() - 9, "CUS0001", "Paid by check.", DATE() - 30, DATETIME())

        INSERT INTO transactions VALUES ;
            ("TRN0002", "income", "Design studio monthly retainer", "Consulting", 1800.00, ;
            DATE() + 5, .F., {}, "CUS0002", "Awaiting ACH.", DATE() - 12, DATETIME())

        INSERT INTO transactions VALUES ;
            ("TRN0003", "expense", "Office rent", "Rent", 1250.00, ;
            DATE() - 2, .T., DATE() - 2, "", "Downtown suite.", DATE() - 2, DATETIME())

        INSERT INTO transactions VALUES ;
            ("TRN0004", "expense", "Utility bill", "Utilities", 318.44, ;
            DATE() + 8, .F., {}, "", "Electric and internet.", DATE() - 4, DATETIME())

        INSERT INTO transactions VALUES ;
            ("TRN0005", "expense", "Quarterly tax reserve", "Taxes", 925.00, ;
            DATE() + 20, .F., {}, "", "Estimated payment.", DATE() - 1, DATETIME())

        USE IN transactions
    ENDIF
ENDPROC

PROCEDURE CreateSettings(tcPath)
    LOCAL lcFile
    lcFile = ADDBS(tcPath) + "settings.dbf"

    IF !FILE(lcFile)
        CREATE TABLE (lcFile) ;
            (setting_key C(40), setting_value M, updated_at T)

        USE (lcFile) ALIAS settings EXCLUSIVE
        INDEX ON UPPER(setting_key) TAG setting_key

        INSERT INTO settings VALUES ("company_name", "LedgerFox Demo Company", DATETIME())
        INSERT INTO settings VALUES ("currency_symbol", "$", DATETIME())
        INSERT INTO settings VALUES ("theme_color", "Burnt Orange", DATETIME())
        INSERT INTO settings VALUES ("auto_backup", "N", DATETIME())
        INSERT INTO settings VALUES ("require_login", "Y", DATETIME())
        INSERT INTO settings VALUES ("report_footer", "Generated by LedgerFox", DATETIME())

        USE IN settings
    ENDIF
ENDPROC

PROCEDURE CreateLogs(tcPath)
    LOCAL lcFile
    lcFile = ADDBS(tcPath) + "logs.dbf"

    IF !FILE(lcFile)
        CREATE TABLE (lcFile) ;
            (log_id C(16), level C(10), message M, username C(30), created_at T)

        USE (lcFile) ALIAS logs EXCLUSIVE
        INDEX ON created_at TAG created_at
        INDEX ON level TAG level
        USE IN logs
    ENDIF
ENDPROC

