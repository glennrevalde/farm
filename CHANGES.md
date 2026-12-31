# Changes

## Release 2 — the accounting system built into the farm system

Scope: integrate the accounting system into FarmSystem with the farm system's look, replace the farm's
own inventory and purchase screens with the accounting inventory, and update every farm database and the
central (sadmin) database. Decisions taken with you: usage of feed, medicine, vaccine and vitamins is
added to each animal's value (capitalised into Livestock); sales post revenue plus the cost of the
livestock sold; deaths post a mortality loss; existing balances are carried over and the old tables kept
as archives; animal purchases are entered on a farm page that posts a bill or a payment; the layout is the
farm navigation bar with an Accounting tab and the accounting menu in the farm's dark style.

### R2.1 Accounting inside the farm system

- The accounting application lives in `accounting/` and opens from the new **Accounting** tab of the
  farm navigation bar. There is no separate log-in: the farm session decides the farm and the person
  (`accounting/app/FarmBridge.php`). Each farm's books are in the farm's own database, next to its
  records; the accounting's own users table became `acct_users`, linked to the farm's users.
- Who may use the books: the farm's owner and the farm's Super Admins (full authority); anyone else once
  given a role in Accounting → System Administration → User Accounts, which now lists the farm's own
  users (set up access, roles, sites, POS terminals, switch access to the books off/on). A user limited
  to one farm location works at that location's inventory site only. Passwords, lock-outs and
  sessions are the farm portal's.
- Removed from the accounting application because the farm system does them: its log-in, registration,
  company sign-up and Company Code, platform (several companies) pages, change password, company
  switcher and installer (`login.php` now only sends people to the books' Home page; `platform.php`,
  `register.php`, `modules/platform/*`, `modules/company/*`, `modules/admin/multi_company.php`,
  `modules/auth/change_password.php`, `modules/auth/switch_company.php`, `tools/install.php`,
  `tools/platform.php`, `tools/demo_data.php`, `tools/export_sql.php`, the stand-alone SQL files and
  upgrade notes).
- The look: the farm's palette (#080f1a / #0d1829 / #111f35, emerald #10b981), DM Sans / DM Mono, the
  farm navigation bar on every page with an accounting bar under it (title, farm, search, Find,
  maintenance bell, user menu with Back to the farm / Profile and password / User's Manual / Log out)
  and the menu of modules as a dark side panel; status words stay plain coloured text. This is
  `accounting/assets/css/farm.css`, loaded after the accounting's own `app.css`; printouts and PDFs
  keep the white paper look. Works on phones (the menu becomes a slide-in panel). The farm navigation
  bar was tightened so all tabs, Accounting included, fit on one line from 1351 px wide.
- The User's Manual (Help on every page) is in the same style and was updated for the farm version:
  opening the books, passwords, the screen, User Accounts, the administrator appendix; the company-owner
  and super-admin chapters were removed. Its pictures still show the stand-alone program's light screens.
- Opening the books is recorded in the books' Login History (once per sign-in).

### R2.2 The farm's inventory is the accounting inventory

- Feeds, medicines, vaccines and vitamins are inventory items of the books, kept per inventory site —
  one site per farm location, created, renamed and retired with the location. Buying, receiving,
  returning, adjusting, transferring and counting stock is done in Accounting (Receive Items, Enter
  Bills, Write Checks, Adjust Quantity/Value on Hand, Transfer Inventory, Physical Inventory Count).
- Removed from the farm system (the books do it now): the 14 purchase pages, the purchase dashboard,
  the inventory adjustment, units and item types pages (17 pages), and their 89 endpoints (add, edit,
  delete, search, confirm and Commit All). Links that pointed to them now open the matching accounting
  page.
- Everything on the farm that uses stock now draws from the books at the animal's location at average
  cost: single and group feeding, medication, vaccination and vitamins, with edit, delete, undo and batch
  reversal. One posting per batch; editing a record returns the old quantity and posts the new one;
  deleting or reversing returns the stock exactly (a partly deleted batch is never returned twice). A
  use larger than the stock on hand is refused and nothing is written.
- The farm's stock, ledger, usage, purchase, analytics, costing and event pages read the books (the
  item lists show the stock at the location chosen). Earlier history from the old tables is still shown
  in the reports, marked as archive.
- Suppliers and buyers are the books' vendors and customers (the farm pages add, edit and remove them
  there; one in use is deactivated instead of deleted).
- The vaccination service fee is still a farm operating cost; only the vaccine itself is posted.

### R2.3 Animals in the books

- **Animal Purchases** (Transactions → Animal Purchases, `views/animal_purchase.php`): supplier, date,
  reference, how it is paid (bill to pay later, check, or cash voucher from a cash/bank account), where
  the animals go, type and breed, and one line per animal (tag, sex, birth date, weight, cost). It
  registers the animals and posts the purchase; each animal's cost is its opening book value. A purchase
  entered by mistake can be reversed by a Super Admin while none of its animals has other records and
  the bill is unpaid. Animals bought before the books existed can still be registered from their old
  purchase records on Animal Records (Register Earlier Purchase).
- Every animal has a **book value** (`livestock_book_entries`): purchase or opening cost, plus feed,
  medicine, vaccine and vitamins used, plus or minus cost transfers to piglets. The Livestock account
  (1250) always equals the sum of the book values.
- **Group sale**: a sales receipt deposited to the account chosen, or an invoice to the buyer, plus the
  cost entry that moves the animals' book value to 5005 Cost of Livestock Sold. **Group mortality**: a
  mortality loss (5300) for the book value; an amount recovered is a sales receipt to 4400 Recovery.
  Reversing a sale or a death voids these entries; one already deposited or paid must be undone in
  Accounting first, and the reversal says so instead of leaving the two sides out of step.
- Animals added on Animal Records with a cost, or imported, get an opening book value (against Opening
  Balance Equity). Deleting such an animal voids its opening entry; an animal with other book entries
  cannot be deleted.
- Not posted to the books (unchanged farm-only figures): manual edits of an animal's acquisition cost,
  manual status changes, and the single-animal sale and mortality pages, which stay disabled as they were
  (they redirect to "unauthorized"; use the group pages).

### R2.4 Databases

- **Farm databases** (`database/tenant_schema.sql`, 111 tables): the farm's 46 tables plus the books
  (65 tables), their audit-trail triggers and setup data: the chart of accounts with the farm's
  accounts (1201–1204 inventories, 1250 Livestock, 4000 Sales of Livestock, 5005 Cost of Livestock
  Sold, 5300 Livestock Mortality Loss, 4400 Recovery from Dead Animals, 3900 Opening Balance Equity),
  default accounts, payment methods, tax codes, roles and page access. New farms created from the
  portal get it all at once, with their name as the company name.
- **Updating existing farms** without losing anything: `php tools/migrate.php` or the new portal page
  **Farm Dashboard → Update Databases** (platform super admin only; dry run, one farm or all, with a
  log). Per farm, once: the old stock and purchase tables are renamed `legacy_*` (kept, read-only), the
  books are added, each location's stock becomes opening inventory at its value, suppliers and buyers
  become vendors and customers, usage records are pointed at the new items, and each animal's cost
  becomes its opening book value. Running it again changes nothing.
- **Central database**: `database_connections.schema_version` / `schema_updated_at` record each farm
  database's version (shown on Update Databases).
- SQL files regenerated: `tenant_schema.sql`, `sadmin_farms_clean.sql`, `sadmin_farms_with_data.sql`
  (new columns) and `ga_trizom_farms_inc_with_data.sql`, which is now the GA Trizom database *after* the
  update, books included (see `database/README.md`). All are MySQL 5.5 syntax.

### R2.5 Safeguards (from an independent review of this release)

Two independent reviews of the integration looked for ways the farm records and the books could drift
apart. What they found was fixed and is covered by the tests in R2.8:

- **Batch reversals pick one batch.** The reversal pages for medication, vaccination and vitamins list
  each batch on its own (by its batch number; records made before batches had numbers, by their date and
  time) and reverse only that batch. Two batches entered at the same minute were reversed together before.
- **Sold or dead animals are left alone.** Feeding, medication, vaccination, vitamins and cost transfers
  are refused for an animal that is no longer active, and so are edits, deletions and reversals of its
  records: its cost has already left the books with the sale or the death ("Reverse the sale or the
  death first"). The animals are locked while a record is saved, so a sale entered at the same moment
  waits and takes the new cost with it.
- **Reversals check first, then change.** A reversal that has to void postings checks every one of them
  (made by the farm, not paid or deposited) before anything is put back; if a void still fails, the stock
  already put back is withdrawn again. The same check-first rule applies to sales, deaths and animal
  purchases (there a posting in a closed period is refused with the reason).
- **A reversal the farm could not finish leaves nothing behind.** If the farm's own records cannot be
  saved after the stock went back into the books (a database error at that moment), that stock is taken
  out again, so a retry does not put it back twice. A posting already voided by such an attempt is
  recognised by a later reversal or edit, which then only takes its cost off the animal.
- **Where the stock goes back.** A posting dated in a period the person may no longer change stays as it
  is and the stock goes back with today's date instead. Stock used at a location that has since been
  deleted goes back to where the animal is now; when the animal has no location either, the reversal or
  edit is refused with that reason instead of losing the stock. Records returned together each take back
  the cost they carried.
- **Quantities match to the decimal.** What is taken out of stock is rounded to the decimals the farm
  record keeps (feed and vaccines 3, medicines and vitamins 2), so deleting a record puts back exactly
  what it shows; a quantity that rounds to 0 is refused.
- **Undo Last Feeding** undoes the latest feeding at the user's own location (all locations for a user
  who is not limited to one). Undoing an older feeding by its number is for Super Admins, like the batch
  reversal page.
- **Cost transfer to piglets**: negative amounts, an amount without its sow or boar and inactive piglets
  are refused; a parent listed among the piglets is left out and a piglet listed twice counts once; the
  piglets' shares add up to the amount to the cent.
- **Database update**: only one update runs at a time on a server (a second one is told to wait). A farm
  created from `tenant_schema.sql` is marked as already carried over, and the books of an existing farm
  open only once its records have been carried over; if a farm's books are already in use the
  carry-over is refused instead of counting opening balances twice. The update also adds keys the farm's
  reversals and stock ledgers search by (dates, batches, items and postings of the usage, sales and
  mortality records) and takes off, on its first run, every link from the farm's tables to the tables it
  archives.
- **Inventory sites follow the farm.** A farm user limited to one location works at that location's
  inventory site in the books; when the limit is lifted, that site is taken back (sites chosen for the
  person in User Accounts are left alone).

### R2.6 Other fixes found on the way

- Medication Report showed nothing (its query read the old items table); the Transactions and Reports
  counters failed for location-restricted users. Both now read the books.
- Accounting, Reconcile: reopening a reconciliation finished before service charges were stored read a
  table without debit/credit columns; it now reads the journal.
- Four pages warned on animals or feedings without a breed or pen (Animal Report among them: animals
  bought on Animal Purchases may have no breed).

### R2.7 Files

- Added: `accounting/` (the accounting application, adapted), `config/FarmBooks.php`,
  `config/FarmMigrator.php`, `views/animal_purchase.php`, `process/saveAnimalPurchase.php`,
  `process/reverseAnimalPurchase.php`, `globalxadminzportal/updateFarmDatabases.php`,
  `database/farm_tables.sql`, `tools/build_schema.php`, `tools/make_farm_seed.php`.
- Removed: 106 files — the farm's purchase, inventory-adjustment, unit and item-type pages and endpoints
  and the two unused feed-transaction edit/delete endpoints (listed in `DELETED_FILES.txt` of the
  changed-files package).
- Modified: 124 files (the usage endpoints and pages, reports, lists, locations, sales and mortality,
  animal records, navigation bar, portal, migration tool, documentation).

### R2.8 Tests performed

Environment as in release 1 (PHP 8.3, MariaDB 10.11 with `sql_mode=''`, PHP built-in server and Apache
2.4 + mod_php, headless Chromium).

| Check | Result |
|---|---|
| `php -l` on every PHP file (513) | no errors |
| Static SQL check: every statement prepared against a fresh farm schema and the updated GA Trizom database | no unknown tables or columns (only placeholders the checker cannot resolve) |
| MySQL 5.5 check of all SQL files (DATETIME defaults, one auto TIMESTAMP per table, 767-byte index limit, JSON, generated columns, 8.0-only syntax) | no problems |
| Usage against the books: medication, vaccination, vitamins — add, edit, delete, group, batch reversal, partial delete then reversal, refusal when short — with stock, GL and book values checked after every step | 110/110 passed (also through Apache) |
| Animals in the books: purchase (bill, check, cash), feeding, sale by receipt and by invoice, reversal blocked once deposited, mortality with and without recovery, opening values, delete guard, cost transfer, suppliers and buyers as vendors and customers | 90/90 passed |
| Transactions: feed received in the books → group feeding → undo → batch reversal, refusal when short, misc fees, old purchase endpoints gone, purchase counters | 45/45 passed (also through Apache) |
| Multi-farm suite, updated (new farm: full schema with books, marked as carried over, version recorded) | 71/71 passed |
| Fresh install from the clean SQL: farm creation, first location → inventory site, Accounting for the owner, no tab and no access for an employee without a role, first animal bought by cash voucher, Balance Sheet, every farm page and all 200 pages of the books | 25/25 passed |
| Update Databases page: access (global admin only), dry run for one farm, update of all farms, log, no leftovers | 14/14 passed |
| Safeguards of R2.5: two batches at the same minute reversed one at a time (medication, vaccination), records without a batch number by date, quantities at the record's decimals (posting voided whole on delete), refusals for inactive animals (add, delete, move), a reversal stopped before any change when one of its postings cannot be voided, an already voided posting, Undo Last Feeding by a location-limited user and by number, the inventory site given and taken back with the location limit, cost transfer refusals, a farm save that fails after the stock went back, a posting in a closed period, editing a record whose posting was voided, a second update refused while one runs, carry-over refused on books in use (books stay closed) | 101/101 passed (also through Apache) |
| Update of a fresh import of the GA Trizom database delivered in release 1 | books balanced; Livestock = book values (1,060,500.00 for 171 animals); stock value = inventory accounts (94,080.00); structure identical to a new farm; second run "up to date" |
| New `ga_trizom_farms_inc_with_data.sql` imported again and compared with its source | columns, indexes, foreign keys, triggers, event, row counts and checksums identical |
| Crawl of every farm page and endpoint as owner and as a location-restricted admin | no PHP errors, warnings or notices |
| Every farm page in headless Chromium (owner and restricted admin) | no JavaScript errors |
| Every page of the books in headless Chromium: PHP errors, JavaScript errors, text contrast below 3:1 | none |
| Apache: private folders of the books (`app/`, `database/`, `storage/`, `tools/`, `config/`) and the manual's data | 403 |

Not executed here: MySQL 5.5 itself (run Update Databases with **Dry run** first on your server), e-mail
sending, and the Selenium tests in `testing/`.

### R2.9 Things to decide or do

- **Back up, then update your live databases** (Farm Dashboard → Update Databases, or
  `php tools/migrate.php`). Your live `cccs_farms` and `test_farms` were not part of the export and get
  their books on that first update.
- Check the carried-over figures after the update (Accounting → Balance Sheet, Inventory Valuation
  Summary) and give your accountant and clerks their roles in User Accounts.
- Old purchase records whose stock was already used are history only; stock on hand at the update is
  what the books start with, valued at the farm's recorded cost.
- Equipment and other non-stock purchases are no longer entered on the farm side; record them in
  Accounting (Enter Bills or Write Checks, as expenses or fixed assets).
- The manual's pictures show the stand-alone program's light screens.
- Release 1 items now settled by the books: purchase quantities rounded to whole numbers, default
  expiry dates on confirmation, and inventory adjustments that changed stock but not its value.

---

## Release 1 — review, fixes, multi-farm behaviour, clean and with-data databases


Scope: remove the chatbot, fix existing errors, harden security, improve multi-farm (multi-company)
behaviour, and ship clean + with-data databases. The technology stack (plain PHP + MySQL, XAMPP),
folder layout, database design and page designs are unchanged.

### 1. Chatbot removed

- Deleted: `chatbot/` (Flask app, training data, 10 MB model), `test_chatbot/`, `chat_endpoint.php`,
  `common/chat_support.php` (floating widget), and the chatbot's test-runner bridge
  (`common/chat_run_test.php`, `get_runners.php`, `register_runner.php`, `debug_runner.php`,
  `runner_registry.json`, `test_runner_server.py`).
- Removed the widget include from 131 pages. No page, script or style references the chatbot any more.
- `README.md` (it was the chatbot setup guide) was replaced with project documentation.

### 2. Multi-farm (multi-company) behaviour

- **One place decides which farm a request uses** (`config/FarmConnection.php`, `config/Connection.php`).
  Every farm request re-checks (every 60 s, `FARM_ACCESS_RECHECK`) that the portal account is active,
  the user is still assigned to the farm, the farm and its database are active, and the farm account is
  active. Removing someone from a farm, disabling a farm, or changing a role now takes effect without a
  new login. Fetch/AJAX callers get JSON errors instead of an HTML redirect.
- **Switching farms resets the farm session** (farm user, permissions, farm-specific values) and
  regenerates the session id. Before, the previous farm's user id and role could stay in the session.
- **Employees with several farms** now get the farm picker instead of being sent to an arbitrary first
  farm; employees with one farm still go straight in. "Switch Farm" and the active farm name were added
  to the farm navigation bar.
- **Farm accounts are created/activated automatically and consistently**: farm assignments made by a
  platform admin, owner approval and farm creation all create the matching farm account (new people
  start with no permissions; the owner gets full access). Assigning never lowers an existing role.
  Before, assigned users often had no farm account and could not open the farm.
- **"Join Farm" with a farm code is now a request**, not instant access: it creates a locked farm
  account and the farm appears in the user's list, but it opens only after the farm owner approves it in
  the farm's "Pending Approval" list. That list now shows join requests and deactivated farm accounts as
  well as new registrations. A rejected user who uses the code again stays pending.
- **Only the farm's owner manages its people**: approve, reject, assign and the pending list on
  `my_farms.php` are limited to `farms.owner_id` (or a platform super admin). Before, any member with
  the `owner`/`superadmin` role or the owner flag from another farm could manage every farm they belonged to.
- **Portal pages re-read the account on every request**: a disabled account is signed out immediately,
  and changes to role, owner flag or platform-admin rights apply without a new login.
- **Farm-level actions stay in that farm**: deactivating a user in one farm no longer disables their
  portal account (which locked them out of every farm); reactivating can no longer re-enable an account a
  platform admin disabled; rejecting an employee only removes that farm request.
- **E-mail changes in the portal profile are copied to every farm** of the user (farm accounts are linked
  by e-mail; before, changing it cut the user off from all farms).
- **Farm database credentials**: hard-coded `root` passwords were removed from 5 files. Farms are opened
  with their own MySQL account from `database_connections` (falls back to `DB_USER`; see
  `TENANT_DB_AUTH`).
- **New farms get the complete schema**: provisioning now reads `database/tenant_schema.sql`, which
  includes `mortality_records`, `animal_records.TOTAL_MISC_AMT/DATE_OF_DEATH` and all permissions.
  Farms created by the old code lacked these, so mortality features failed there. `tools/migrate.php`
  adds whatever an existing farm is missing, without deleting anything.
- Provisioning is MySQL 5.5-safe, cleans up fully on failure, no longer issues `GRANT … TO root@'%'`
  (on MySQL 5.5 that silently creates a password-less remote root account), and is restricted to
  platform super admins.

### 3. Security fixes

- Permission checks added to every endpoint in `process/` and `purchase_confirmations/` (only 2 of 180
  had any). Example: any farm user could POST to `saveAccess.php` and make themselves Super Admin.
  `saveAccess.php`, `changeUserRole.php` and `editUser.php` now also block self-promotion and validate
  roles, locations and permission columns.
- Reversal pages/endpoints are Super-Admin-only as the Transactions page intended; several pages whose
  AJAX handlers ran before the permission check are now guarded.
- Portal: `users.php` (enable/disable accounts) and `farm_assignments.php` were usable by any signed-in
  user; owner actions on `my_farms.php` (assign, approve, reject) were usable by any employee of the farm.
  All are now limited to the right role. (`users.php` still lists only owner and platform-admin
  accounts, as before; employees are managed per farm.)
- `config/.env` (database root password) was downloadable from the web root; `.htaccess` files now block
  `config/`, `database/`, `tools/`, `testing/`, dot-files and `.sql/.md/.txt/.log` files. Two Gmail app
  passwords were moved from source code into `config/.env`.
- Password reset: codes use `random_int`, are stored hashed, and are locked after 5 wrong tries
  (`users.reset_attempts`).
- Removed unauthenticated/legacy entry points: the old farm-level login, Google login, registration and
  OTP endpoints (they bypassed the portal and its account status), `views/sadmin_farms.php` (listed all
  farms without login), `globalxadminzportal/checkIfApprove.php` (account lookup by e-mail, broken), and
  `config/Test.php` (inserted rows on every visit).
- SQL injection fixed in `processFcrConfig.php`; stored/reflected XSS fixed in the purchase pages,
  concerns, location/pen/building messages, sow cards, animal records, reports and costing pages, and in
  the portal's user search, owner search and pending-approval lists (names/e-mails were inserted as HTML).
- `farm_assignments.php` showed raw SQL error text (the check for database errors was never reached).
- Database errors are no longer printed to users unless `APP_DEBUG=true`.

### 4. Bugs fixed (highlights)

Purchases and inventory
- Farm Equipment page saved, edited, searched and confirmed purchases as **Housing & Facilities**; it now
  uses its own endpoints (equipment saved earlier is still stored as Housing — fix those rows by hand).
- Breeding & Reproduction add/edit, Others delete, Maintenance delete and Misc-fee add called files that
  did not exist; Item Type edit/delete endpoints were missing (added).
- Delete buttons on all 13 purchase pages showed raw JSON; they now show a message and refresh.
- Breeding & Reproduction delete always failed (audit insert used a non-existent column).
- "Commit All" for Administration & Records always failed; Others search looked in Vitamins.
- Edit/delete/confirm endpoints could touch other categories or already-confirmed purchases (stock got
  out of step); "Commit All" ignored the user's location.
- Medicine/vaccine/vitamin purchases without an expiry date were always rejected.
- Inventory adjustments changed stock but not stock value.

Health, feeding, sales, mortality
- Deleting/editing treatments, vaccinations and vitamins did not restore stock value or remove the
  animal's cost entry; edits could overwrite another animal's cost row; costs could be counted twice.
- Medication and check-up reversals left the animals' cost entries behind.
- Undo/reverse of a feeding with several feeds only restored the first feed; feed cost stayed on animals.
- Single-feed page's default "Bulk by Pen" mode always failed.
- Sales: the chosen sale date was ignored; an animal could be sold twice; reversing sales also removed
  mortality rows.
- Group mortality could not be reversed (only old-style rows were listed); it can now, and an animal can
  no longer be recorded dead twice.
- The overdue-task blocker listed tasks for sold/dead animals and other locations, which could lock users
  out of the app; it now shows only tasks they can resolve.
- `eventManager` "mark done" always failed; "Archive by criteria" ignored its filters.

Animals, people, pages
- Father of new animal records was dropped; mother sync could move another sow's piglets; undo of
  services could leave a cancelled service active; Boar/Sow/Gilt/Jr. Boar classes could not be saved.
- CSV imports saved from Excel ("CSV UTF-8") always failed (byte-order mark not stripped).
- Group Medication never loaded its medicine list; Group Vaccination manual selection was always empty;
  Group Sales price-per-kg was always 0; Diseases search never worked.
- Three pages used misspelled permission names and were unusable for non-Super-Admins
  (Utilities report, Vaccines analytics, Breeding analytics); Group Mortality had no grantable
  permission (added `group_mortality`).
- Location-restricted users now see and act only on their location across the in-page handlers.
- Table names were uppercase in ~890 queries (works on Windows only); all are now lowercase so the app
  also runs on Linux hosting.
- Broken links on 10 report/analytics pages, the dashboard farm name, undefined-variable warnings and a
  fatal error on the animal ledger without an id were fixed.
- The minimum-role check (`security/checkRole.php`) sent users of `process/` endpoints to a page that
  does not exist (`process/unauthorized.php`); it now uses the real pages, and fetch callers get JSON.

### 5. Database

- New `database/` folder: clean and with-data SQL files (see `database/README.md`).
- Schema additions (applied by `tools/migrate.php`, never destructive): `users.reset_attempts`
  (central); `access_control.group_mortality`; for farms created by the old provisioning code also
  `mortality_records`, `animal_records.TOTAL_MISC_AMT`, `animal_records.DATE_OF_DEATH`; the
  classification trigger where missing.
- The supplied `ga_trizom_farms_inc` export was truncated after `user_types`; see `database/README.md`
  for how the missing tables were rebuilt.

### 6. Files

Removed (30): chatbot files listed above, `chatbot/`, `test_chatbot/`, `purch_animals_temp.txt`,
`common/Thumbs.db`, empty files `G`, `test.php`, `test/test.php` (debug page that listed all inventory
items without a permission check), `views/imports_page.php`,
`globalxadminzportal/disableClientFarm.php`, `globalxadminzportal/updateClientFarmName.php`, broken/legacy
`config/Test.php`, `globalxadminzportal/checkIfApprove.php`, `process/validateLogin.php`,
`googleLogin.php`, `validateRegistration.php`, `sendOtpToGmail.php`, `verifyOtp.php`, `changePassword.php`,
`testUnit.php`, `deleteHealthSupply.php`, `addPurchasedItem.php`, `editPurchasedItem.php`.
`views/login.php`, `forgot_password.php`, `forgot_password_otp.php`, `createNewPassword.php` and
`sadmin_farms.php` now redirect to the portal.

Added: `config/Database.php`, `config/SqlRunner.php`, `config/Mailer.php`, `config/.env.example`,
`.htaccess` files, `.gitignore`, `database/*`, `tools/migrate.php`, `tools/create_superadmin.php`,
`process/updateItemType.php`, `process/deleteItemType.php`, `testing/README.md`, `CHANGES.md`.

Modified: about 360 files (config, portal, security, 167 endpoints, 26 confirmations, 139 pages).

### 7. Tests performed

Environment: PHP 8.3, MariaDB 10.11 with `sql_mode=''` (the MySQL 5.5 default) and case-sensitive
table names, PHP built-in web server and Apache 2.4 + mod_php, headless Chromium.

| Check | Result |
|---|---|
| `php -l` on every PHP file | no errors |
| Every SQL statement in the code prepared against the real farm/central schema | no unknown tables/columns |
| Link/endpoint reference check across pages | no broken links |
| Crawl of every page and endpoint as farm owner and as a location-restricted admin, PHP error log captured | no errors, warnings or notices |
| Every page opened in headless Chromium (owner + restricted admin), JS errors captured | no JavaScript errors |
| Multi-farm end-to-end suite (login routing, switching, isolation, revocation, disabled farm/account, permissions, provisioning, registration/approval, join-by-code requests, owner-only management, immediate portal sign-out, e-mail sync, password reset) | 68/68 passed |
| Portal pages in headless Chromium (farm picker drawer, pending list, user search, admin pages and autocompletes) with HTML/script in user names | no JavaScript errors, nothing executed |
| Transaction suite (medicine purchase → confirm → group medication → reversal; feed purchase → confirm → feeding → undo; sale → reversal; mortality → reversal; misc fees; purchase categories; item types) with exact stock/cost checks | 44/44 passed |
| Fresh install from `sadmin_farms_clean.sql` (admin login, owner registration/approval, farm creation, employee registration/approval, every page on an empty farm) | 13/13 passed |
| Import of all 4 SQL files, row/checksum comparison with your exports, restore + login on the with-data files | all identical |
| `tools/migrate.php` on old-schema farms, then re-run | applied, then "up to date" |
| Same multi-farm and transaction suites through Apache 2.4 with the shipped `.htaccess` files; requests for `config/.env`, `database/*.sql`, `tools/`, `.git/`, `README.md` | all pass; protected files return 403/404 |

Not executed here:
- **MySQL 5.5 itself** was not available in the sandbox; the SQL was kept to 5.5 syntax and checked for
  5.5 limits, but run it once on your server (`php tools/migrate.php --dry-run` is a safe first step).
- **Apache 2.2** (`.htaccess` fallback rules) — only Apache 2.4 was available. After deploying, check
  that `http://localhost/FarmSystem/config/.env` returns 403/404.
- **Sending e-mail** (no internet here). The reset flow was tested up to the SMTP call.
- **Selenium tests in `testing/`** need Chrome and internet; they were updated (portal login, settings
  from environment variables) but not run.

### 8. Things to decide or do

- Rotate the database root password and both Gmail app passwords: they were in the source code and
  are still in the git history.
- Purchase quantities are stored in `items.QUANTITY INT` while the forms allow decimals, and vaccine /
  vitamin stock is `BIGINT`; decimals are rounded. Changing the column types is a schema decision.
- Write endpoints do not yet re-check that posted animal/pen/item ids belong to a location-restricted
  user's location (pages already filter by location).
- Group sales take the cost breakdown from the browser instead of recalculating it on the server.
- "Undo last feeding" undoes the latest feeding on the whole farm, not only the user's.
- Purchases confirmed without an expiry date get +3 months (single confirm) or +6 months (Commit All).
- `fcr_management.php` shows no animals for "All Pens" (the endpoint intentionally requires a pen).
- Users without a location in Manage Access see no location-bound data until one (or "All Locations")
  is assigned.
