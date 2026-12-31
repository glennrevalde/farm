# Browser tests (Selenium)

These scripts drive a real Chrome browser against a running copy of the app.

    pip install selenium webdriver-manager

Set where the app runs and which account to use (nothing is stored in the scripts):

    set FARM_TEST_URL=http://localhost/FarmSystem        (macOS/Linux: export ...)
    set FARM_TEST_EMAIL=you@example.com
    set FARM_TEST_PASSWORD=your-password
    set FARM_TEST_FARM_ID=14                              farm to open when the account has several

    python positive_testing/admin_dashboard_testing.py
    python positive_testing/transactions_testing.py

`detailed_testing/admin_dashboard_testing.py` was written for the old farm-level sign-in page
(views/login.php), which now forwards to the central portal; its login-form checks no longer apply.
