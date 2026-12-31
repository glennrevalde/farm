"""
GATZ SmartFarm — Login → Transactions → Animal Purchases (record one animal) → Accounting (Inventory Center,
Receive Items form) → Medication page (medicines come from the books' inventory)
Run: python positive_testing/transactions_testing.py
Requires: pip install selenium webdriver-manager

Feeds, medicines, vaccines and vitamins are bought in Accounting (Vendors → Receive Items / Enter Bills);
the farm's own purchase pages were replaced by the books. Animals are bought on Transactions → Animal Purchases.
"""

import time
import sys
import os

# Fix Windows emoji encoding
if sys.platform == "win32":
    sys.stdout.reconfigure(encoding="utf-8")
    os.environ["PYTHONIOENCODING"] = "utf-8"
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait, Select
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.chrome.service import Service
from webdriver_manager.chrome import ChromeDriverManager

# Base URL of the app, e.g. http://localhost/FarmSystem  (set FARM_TEST_URL)
APP_URL = os.environ.get("FARM_TEST_URL", "http://localhost/FarmSystem").rstrip("/")
TRANSACTIONS    = APP_URL + "/views/transactions.php"
ANIMAL_PURCHASE = APP_URL + "/views/animal_purchase.php"
INV_CENTER      = APP_URL + "/accounting/index.php?p=inv.center"
RECEIVE_ITEMS   = APP_URL + "/accounting/index.php?p=vend.receive_items&a=new"
MEDICATION      = APP_URL + "/views/medication.php"

VALID_EMAIL    = os.environ.get("FARM_TEST_EMAIL", "")
VALID_PASS     = os.environ.get("FARM_TEST_PASSWORD", "")

# ── Driver Setup ──────────────────────────────────────────────────────────────
options = webdriver.ChromeOptions()
options.add_argument("--start-maximized")
driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()), options=options)
wait   = WebDriverWait(driver, 10)

driver.execute_cdp_cmd("Network.enable", {})
driver.execute_cdp_cmd("Network.setExtraHTTPHeaders", {
    "headers": { "ngrok-skip-browser-warning": "true" }
})

# ═════════════════════════════════════════════════════════════════════════════
# STEP 1: Login
# ═════════════════════════════════════════════════════════════════════════════
print("\n Logging in...")
# Sign in through the central portal, then open the farm given by FARM_TEST_FARM_ID
driver.get(APP_URL + "/globalxadminzportal/login.php")
time.sleep(1)

wait.until(EC.presence_of_element_located((By.ID, "email"))).send_keys(VALID_EMAIL)
driver.find_element(By.ID, "password").send_keys(VALID_PASS)
driver.find_element(By.ID, "btnLogin").click()
wait.until(lambda d: "login.php" not in d.current_url)
if "admin_dashboard" not in driver.current_url:
    driver.get(APP_URL + "/globalxadminzportal/getUserInfoForFarm.php?farm_id=" + os.environ.get("FARM_TEST_FARM_ID", ""))
wait.until(EC.url_contains("admin_dashboard"))
print("  Login successful")
time.sleep(1)

# ═════════════════════════════════════════════════════════════════════════════
# STEP 2: Transactions → Animal Purchases → record one animal (bill to pay later)
# ═════════════════════════════════════════════════════════════════════════════
print("\n Going to Transactions...")
driver.get(TRANSACTIONS)
wait.until(EC.presence_of_element_located((By.CLASS_NAME, "management-grid")))
print("  Transactions page loaded")
time.sleep(1)

print("\n Going to Animal Purchases...")
driver.get(ANIMAL_PURCHASE)
wait.until(EC.presence_of_element_located((By.ID, "btn_save")))
print("  Animal Purchases page loaded")

tag = "SEL-" + time.strftime("%H%M%S")
driver.find_element(By.ID, "supplier").send_keys("Selenium Breeder")
driver.find_element(By.ID, "reference_no").send_keys("SEL-1")
Select(driver.find_element(By.ID, "payment_mode")).select_by_value("bill")

loc = Select(driver.find_element(By.ID, "location_id"))
if len(loc.options) > 1 and not loc.first_selected_option.get_attribute("value"):
    loc.select_by_index(1)
atype = Select(driver.find_element(By.ID, "animal_type_id"))
if len(atype.options) > 1:
    atype.select_by_index(1)

row = driver.find_elements(By.CSS_SELECTOR, "#rows tr")[0]
row.find_element(By.CSS_SELECTOR, ".f-tag").send_keys(tag)
Select(row.find_element(By.CSS_SELECTOR, ".f-sex")).select_by_value("F")
row.find_element(By.CSS_SELECTOR, ".f-weight").send_keys("25")
row.find_element(By.CSS_SELECTOR, ".f-cost").send_keys("6500")

save = driver.find_element(By.ID, "btn_save")
driver.execute_script("arguments[0].scrollIntoView(true);", save)
driver.execute_script("arguments[0].click();", save)
try:
    toast = wait.until(EC.visibility_of_element_located((By.ID, "toast")))
    print(f"  Animal purchase — {toast.text}")
except Exception:
    print("  No message after the animal purchase")
time.sleep(2)

# ═════════════════════════════════════════════════════════════════════════════
# STEP 3: Accounting → Inventory Center and the Receive Items form (stock is bought here)
# ═════════════════════════════════════════════════════════════════════════════
print("\n Opening Accounting → Inventory Center...")
driver.get(INV_CENTER)
wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, ".page-bar h1")))
print("  " + driver.find_element(By.CSS_SELECTOR, ".page-bar h1").text + " loaded")
time.sleep(1)

print("\n Opening Accounting → Receive Items...")
driver.get(RECEIVE_ITEMS)
wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, ".page-bar h1")))
print("  " + driver.find_element(By.CSS_SELECTOR, ".page-bar h1").text + " form loaded")
time.sleep(1)

# ═════════════════════════════════════════════════════════════════════════════
# STEP 4: Medication page lists the medicines on hand in the books
# ═════════════════════════════════════════════════════════════════════════════
print("\n Going to Medication...")
driver.get(MEDICATION)
time.sleep(2)
print("  Medication page loaded: " + driver.title)

print("\n Done.")
time.sleep(2)
driver.quit()
