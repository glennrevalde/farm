# GATZ SmartFarm (FarmSystem)

Livestock (swine) farm management in plain PHP + MySQL, built for several farms/companies at once,
with the farm's **accounting books built in**. A central **portal** handles accounts and farms; every
farm has its **own database** with its animals, feeding, health, sales, costing, analytics and reports,
and its books: general ledger, inventory, vendors and customers, banking, fixed assets, point of sale,
BIR reports and financial statements (the **Accounting** tab of the farm's navigation bar).

## How it is organised

```
FarmSystem/
├─ globalxadminzportal/   central portal: sign-in, password reset, registration, farm picker,
│                         platform admin pages (farms, users, verification, create farm,
│                         update farm databases)
├─ views/                 farm application pages (dashboard, farm, transactions, reports, …)
├─ process/               farm application endpoints (forms / AJAX)
├─ accounting/            the books (opened from the farm's Accounting tab; same sign-in, same database)
│  ├─ app/                accounting engine (posting, inventory, reports, access) and the bridge to the farm
│  ├─ modules/            accounting pages (index.php?p=module.page)
│  ├─ views/              layout and the User's Manual (manual.php)
│  ├─ assets/             styles (app.css + farm.css: the farm look), scripts, manual pictures
│  ├─ database/           the books' tables, triggers and setup data (used to build tenant_schema.sql)
│  ├─ storage/farms/      each farm's files: backups, logo, receipts (never served by the web server)
│  └─ tools/              send_scheduled_reports.php (e-mails memorized reports)
├─ common/                navbar, loader, shared modals
├─ security/              permission checks (checkAccess / requireAccess …)
├─ functions/             small helpers
├─ config/                .env, database connections, multi-farm logic, the farm ↔ books bridge
│                         (FarmBooks.php), the database updater (FarmMigrator.php), mailer
├─ database/              SQL files: clean + with data (see database/README.md)
├─ tools/                 command-line tools: migrate.php, create_superadmin.php, build_schema.php,
│                         make_farm_seed.php
├─ testing/               optional Selenium browser tests
└─ vendor/                PHPMailer (Composer)
```

**Databases**

- `sadmin_farms` (central): `users`, `farms`, `assigned_farms`, `database_connections` (with the version
  of each farm database).
- one database per farm (e.g. `ga_trizom_farms_inc`): the farm's tables and its books, 111 tables built
  from `database/tenant_schema.sql`. A farm that existed before the books were added also keeps its old
  stock and purchase tables as archives (`legacy_*`), read by the farm's reports for earlier history.

## The farm and its books

Everything that costs or earns money on the farm is recorded once, in the books, and the farm pages read
it from there.

| On the farm | In the books |
|---|---|
| Feeds, medicines, vaccines, vitamins | Inventory items, one inventory site per farm location. They are bought in **Accounting** (Vendors → Receive Items, Enter Bills, Write Checks) and adjusted there (Inventory → Adjust Quantity/Value on Hand). The farm's stock pages, ledgers and purchase reports show the books' figures. |
| Feeding, medication, vaccination, vitamins (single, group, edit, delete, undo, reversal) | The stock leaves the animals' location at average cost and the cost is added to each animal's **book value** (account 1250 Livestock). The vaccination service fee stays a farm operating cost and is not posted. |
| Animal purchase (Transactions → Animal Purchases) | A bill to the supplier (pay later in Accounting), a check or a cash voucher; each animal's cost becomes its book value. |
| Group sale | A sales receipt (paid, deposited to the account chosen) or an invoice to the buyer, plus the cost entry that moves the animals' book value from Livestock to 5005 Cost of Livestock Sold. |
| Death (group mortality) | A mortality loss entry (5300) for the animals' book value; an amount recovered is a sales receipt to 4400 Recovery. |
| Cost transfer to piglets | The parents' book value moved to the piglets, in proportion. |
| Suppliers and buyers | The books' vendors and customers (one list). |

Reversals on the farm void the matching entries in the books. An entry that has since been paid or
deposited in Accounting has to be undone there first (the farm page says so). Other farm costs
(housing, equipment, sanitation, utilities, …) are bought in Accounting as expenses, non-inventory items
or fixed assets.

The books always balance and the Livestock account always equals the sum of the animals' book values.

## Accounts and roles

| Who | Where they land | What they can do |
|---|---|---|
| Platform super admin (`is_global = 1`) | `farm_page.php` | create farms, approve registrations, enable/disable accounts, assign people to farms, update the farm databases |
| Farm owner | farm picker (`my_farms.php`) | open their farms, share the farm code, approve/assign employees |
| Employee with one farm | straight into that farm | what the farm's Manage Access grants |
| Employee with several farms | farm picker | switch between farms at any time |

Inside a farm, `USER_TYPE` 4 (Super Admin) has every permission; everyone else gets the
permissions ticked in Settings → Manage Access.

**The books** use the same sign-in. The farm's owner and the farm's Super Admins have full authority in
the books. Anyone else sees the Accounting tab once the owner or a Super Admin gives them a role in
Accounting → System Administration → User Accounts (roles, inventory sites, POS terminals). A person
limited to one farm location works at that location's inventory site only.

## Requirements

- PHP 8.1 or newer with `pdo_mysql`, `mbstring`, `openssl` (XAMPP includes them)
- MySQL 5.5 or newer, or MariaDB
- Apache (XAMPP) — `.htaccess` files block `config/`, `database/`, `tools/`, the books' `app/`,
  `database/`, `storage/` and `tools/` folders, and dot-files
- Composer is optional: `vendor/` (PHPMailer) is included. To reinstall it: `composer install`

## Installation

1. Copy the `FarmSystem` folder to your web root, e.g. `C:\xampp\htdocs\FarmSystem`.
2. Configure: copy `config/.env.example` to `config/.env` (an `.env` with your current values is
   already included) and set at least `DB_HOST`, `DB_USER`, `DB_PASS`. The `DB_USER` account creates
   the databases of new farms, so it needs `CREATE`, `CREATE USER` and `GRANT OPTION` (root does).
   Set the `MAIL_*` keys to send password-reset codes (Gmail needs an App Password).
3. Database — pick one:
   - **Fresh install:** create a database `sadmin_farms` (utf8mb4) and import
     `database/sadmin_farms_clean.sql`. Sign in with `admin@gatzsmartfarm.local` / `ChangeMe@2026`
     and change the password right away (Profile). Or create your own admin:
     `php tools/create_superadmin.php "Your Name" you@example.com "StrongPassword"`.
     Farms created from the portal get their books at once.
   - **Upgrade the server you already run (recommended for your live data):** keep the databases, deploy
     the new code, then sign in as the platform super admin and open **Farm Dashboard → Update
     Databases** (or run `php tools/migrate.php --dry-run`, then `php tools/migrate.php`). Nothing is
     deleted: each farm's old stock becomes opening inventory per location, its suppliers and buyers
     become vendors and customers, its animals' costs become their opening book value, and the old
     stock and purchase tables are kept as `legacy_*`. Back up the databases first.
   - **Restore / move your data:** import `database/sadmin_farms_with_data.sql` into `sadmin_farms` and
     `database/ga_trizom_farms_inc_with_data.sql` (already updated, with its books) into an empty
     `ga_trizom_farms_inc`. Keep your existing `cccs_farms` and `test_farms` databases (they were not
     part of the export), then run the update as above so they get their books too.
4. Open `http://localhost/FarmSystem/`.

On XAMPP for Windows run the tools from the project folder with `C:\xampp\php\php.exe`, e.g.
`C:\xampp\php\php.exe tools\migrate.php`.

Optional: turn on the MySQL event scheduler (`event_scheduler=ON` in `my.ini`) so animals are
re-classified by age every night; the dashboard also does it when opened. To e-mail memorized reports
on a schedule, run `php accounting/tools/send_scheduled_reports.php` once a day (Task Scheduler / cron).

## Everyday use

- **Create a farm** (platform super admin → Create Farm): pick a name, a database name and the owner
  (an approved account). The system creates the database, a dedicated MySQL account for it, the
  schema with the books, the owner's full-access account, and shows the farm code.
- **Join a farm:** employees register with the farm code, or an existing user enters it under "Join Farm"
  on the farm picker. Either way the request waits until the farm owner approves it in the farm's
  "Pending Approval" list (only the farm's owner or a platform super admin can approve, reject or assign).
- **Switch farm:** "Switch Farm" in the farm navigation bar, or the farm badge on the dashboard.
- **Buy stock:** Accounting → Vendors → Receive Items (or Enter Bills / Write Checks) at the farm
  location's site. **Buy animals:** Transactions → Animal Purchases.
- **Update the databases** after installing new program files: Farm Dashboard → Update Databases.
- Access is re-checked every `FARM_ACCESS_RECHECK` seconds (default 60): removing someone from a
  farm, deactivating the farm or the farm account, or changing their role takes effect without a
  new login.
- Help on any page of the books: the **Help** button opens the User's Manual at that page.

## Configuration reference (`config/.env`)

| Key | Meaning |
|---|---|
| `APP_DEBUG` | `true` shows PHP/database errors on screen (development only) |
| `APP_TIMEZONE` | PHP time zone, default `Asia/Manila` (the books use it too) |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS`, `DB_CHARSET` | central database + server account (the books use the same server) |
| `TENANT_DB_AUTH` | `auto` (farm's own MySQL account, falls back to `DB_USER`), `tenant` (farm account only), `master` (always `DB_USER`) |
| `FARM_ACCESS_RECHECK` | seconds between access re-checks |
| `TENANT_DB_USER_HOST` | host for MySQL accounts of new farms (`localhost` or `%`) |
| `MAIL_HOST`, `MAIL_PORT`, `MAIL_ENCRYPTION`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM_ADDRESS`, `MAIL_FROM_NAME` | SMTP for password-reset codes |

`accounting/config/config.php` holds only the name shown in the accounting bar and the currency sign.

## Tools

- `php tools/migrate.php [--dry-run] [--farm=db_name]` — brings the central database and every farm
  database up to date (tables, columns, triggers, default rows, the books and the one-time carry-over
  into them). Same as Farm Dashboard → Update Databases.
- `php tools/create_superadmin.php "Name" email "password"` — create or re-enable a platform admin.
- `php tools/build_schema.php` — rebuilds `database/tenant_schema.sql` from `database/farm_tables.sql`
  and `accounting/database/*.sql` (only after changing those files).
- `php tools/make_farm_seed.php` — rebuilds `accounting/database/farm_seed.sql` (the books' setup data).
- `php accounting/tools/send_scheduled_reports.php [--farm=N]` — e-mails scheduled memorized reports.

## Tests

The automated checks used for this release are described in `CHANGES.md`. Browser tests are in
`testing/` (see `testing/README.md`).
#   f a r m  
 