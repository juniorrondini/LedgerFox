# Database Schema

`database/schema.prg` creates all runtime DBF tables, indexes, and seed data. The generated DBF/CDX/FPT files live in `database/data` and are not committed.

## users.dbf

| Field | Type | Purpose |
|---|---|---|
| `user_id` | C(16) | Stable local user ID |
| `username` | C(30) | Login name |
| `password_hash` | C(20) | Demo checksum using `SYS(2007)` |
| `role` | C(10) | `admin` or `user` |
| `remember` | L | Remember last user |
| `active` | L | Login enabled flag |
| `last_login` | T | Last successful login |
| `created_at` | D | Creation date |

## customers.dbf

| Field | Type | Purpose |
|---|---|---|
| `customer_id` | C(16) | Customer ID |
| `name` | C(60) | Contact name |
| `company` | C(60) | Company name |
| `phone` | C(25) | Phone number |
| `email` | C(80) | Email address |
| `tax_id` | C(30) | Optional tax identifier |
| `notes` | M | Customer notes |
| `created_at` | D | Creation date |
| `updated_at` | T | Last update timestamp |

## transactions.dbf

| Field | Type | Purpose |
|---|---|---|
| `tran_id` | C(16) | Transaction ID |
| `tran_type` | C(10) | `income` or `expense` |
| `descript` | C(80) | Description |
| `category` | C(40) | Category name |
| `amount` | N(12,2) | Monetary amount |
| `due_date` | D | Due date |
| `paid` | L | Paid status |
| `paid_date` | D | Date paid |
| `customer_id` | C(16) | Optional customer link |
| `notes` | M | Transaction notes |
| `created_at` | D | Creation date |
| `updated_at` | T | Last update timestamp |

## categories.dbf

| Field | Type | Purpose |
|---|---|---|
| `category_id` | C(16) | Category ID |
| `name` | C(40) | Category label |
| `tran_type` | C(10) | `income` or `expense` |
| `active` | L | Visibility flag |
| `created_at` | D | Creation date |

## settings.dbf

| Field | Type | Purpose |
|---|---|---|
| `setting_key` | C(40) | Setting name |
| `setting_value` | M | Setting value |
| `updated_at` | T | Last update timestamp |

## logs.dbf

| Field | Type | Purpose |
|---|---|---|
| `log_id` | C(16) | Log event ID |
| `level` | C(10) | `INFO`, `WARN`, or related level |
| `message` | M | Event message |
| `username` | C(30) | Active user |
| `created_at` | T | Event timestamp |

