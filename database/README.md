# Database files

All files are MySQL 5.5+ compatible (also work on MariaDB and MySQL 8) and can be imported with
phpMyAdmin, Navicat or the `mysql` command line.

| File | What it is | When to use it |
|---|---|---|
| `sadmin_farms_clean.sql` | Central database (users, farms, assignments, farm database links with their version), empty, with one platform super admin `admin@gatzsmartfarm.local` / `ChangeMe@2026` | Fresh installation |
| `sadmin_farms_with_data.sql` | Central database with your current users, farms, farm database links and assignments | Restoring / moving your installation |
| `tenant_schema.sql` | One clean farm database: the farm's 46 tables, its accounting books (65 tables, chart of accounts, roles, lists), the triggers and the classification event — 111 tables | Used automatically when a farm is created in the portal; import it yourself only for a manual farm setup |
| `ga_trizom_farms_inc_with_data.sql` | GA Trizom Farms Inc. farm database with your data, **already updated**: farm records, its books with the opening balances, and the old stock/purchase tables as `legacy_*` | Restoring / moving that farm into an empty database |
| `farm_tables.sql` | The farm's own tables only (source of `tenant_schema.sql`) | Not imported directly; `php tools/build_schema.php` builds `tenant_schema.sql` from it and from `accounting/database/*.sql` |

## Updating an existing installation (keeps all data)

Do not re-import over a live database. Update it instead — this only adds what is missing:

- in the portal, as the platform super admin: **Farm Dashboard → Update Databases** (tick **Dry run**
  first to see what would change), or
- on the server:

```
php tools/migrate.php --dry-run   # show what would change
php tools/migrate.php             # apply (all farms)
php tools/migrate.php --farm=ga_trizom_farms_inc   # one farm
```

On XAMPP for Windows: `C:\xampp\php\php.exe tools\migrate.php` from the project folder.

What the first update does to a farm database (once; running it again changes nothing):

1. The old stock and purchase tables are renamed, not deleted: `items` → `legacy_items`, `feeds`,
   `medicines`, `vaccines`, `vitamins_supplements`, `units`, `item_types`, `inventory_adjustments`,
   `suppliers`, `buyers` → `legacy_…`. The farm's reports still read them for earlier history.
2. The books' tables, triggers and setup data are added, and one inventory site is made per location.
3. Each location's stock on hand becomes opening inventory at its recorded value; the suppliers and
   buyers become vendors and customers; feeding, medication, vaccination, vitamin and schedule records
   are pointed at the new inventory items (the old ids are kept in `LEGACY_…` columns, and the mapping in
   `legacy_item_map`); each active animal's recorded cost becomes its opening book value.
4. The central database records the farm database's version (`database_connections.schema_version`).

The farm's Accounting tab opens once step 3 is done. Later runs only add what newer program files need
(tables, columns, keys, triggers, default rows). Only one update runs at a time on a server; a second
one is asked to wait. A farm created from `tenant_schema.sql` has nothing to carry over and is marked
that way.

Back up the databases before the first update.

## About `ga_trizom_farms_inc_with_data.sql`

It is the GA Trizom database delivered in release 1, after running the update on it, so it contains the
books with these opening balances: stock 94,080.00 (feeds, medicines, vaccines and vitamins at the two
locations) and livestock 1,060,500.00 (171 animals), against Opening Balance Equity. Import it into an
**empty** database: importing it over an existing database replaces every table in it. To keep your live
GA Trizom data, update the live database instead (above).

The original export you provided stopped right after the `user_types` table, so these tables were
missing from it: `users`, `vaccination_records`, `vaccines`, `veterinarians`, `vitamins_supplements`,
`vitamins_supplements_transactions`. In this file:

- `users`: the three farm accounts rebuilt from the central accounts assigned to the farm (same e-mail
  addresses and password hashes, all Super Admin as recorded in the audit log);
- `vaccination_records`, `veterinarians`, `vitamins_supplements_transactions`, `legacy_vaccines` and
  `legacy_vitamins_supplements` are empty.

If your live database holds vaccines, vitamins or their records, they are carried into the books when you
run the update on the live database — another reason to update rather than import over it.
