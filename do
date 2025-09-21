import csv
import time
import subprocess
import os
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.service import Service
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from webdriver_manager.chrome import ChromeDriverManager

# OPTIONAL: You can still manually run this if needed.
# Do NOT call this from main().
def launch_chrome_with_debugging():
    chrome_path = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
    user_data_dir = "/tmp/chrome-debug"

    if not os.path.exists(user_data_dir):
        os.makedirs(user_data_dir)

    subprocess.Popen([
        chrome_path,
        "--remote-debugging-port=9222",
        f"--user-data-dir={user_data_dir}"
    ])
    print("🟡 Launching Chrome with remote debugging...")
    time.sleep(3)  # Give Chrome time to launch

# Read accounts from CSV
def get_accounts(csv_file):
    accounts = []
    with open(csv_file, mode="r", newline="", encoding="utf-8") as file:
        reader = csv.reader(file)
        header = next(reader)
        if header != ["username", "password"]:
            print("Error: CSV headers must be 'username,password'")
            return []
        for row in reader:
            if len(row) == 2:
                accounts.append((row[0].strip(), row[1].strip()))
    return accounts

# Connect to Chrome Debugging session
def connect_to_debugging_chrome():
    options = webdriver.ChromeOptions()
    options.debugger_address = "localhost:9222"
    driver = webdriver.Chrome(service=Service(ChromeDriverManager().install()), options=options)
    return driver

# Login
def login_lazada(driver, username, password):
    print(f"\n🔵 Logging in with: {username}")
    driver.get("https://sellercenter.lazada.co.th/apps/seller/login?spm=a1zawg.15023480.sign_up_container.d_local_login.14667a7eLmLzLF&login=1")
    time.sleep(3)
    try:
        driver.find_element(By.NAME, "account").send_keys(username)
        driver.find_element(By.NAME, "password").send_keys(password)
        driver.find_element(By.CSS_SELECTOR, "button[type='submit']").click()
        print(f"✅ Successfully logged in: {username}")
        WebDriverWait(driver, 60).until(lambda d: "sellercenter.lazada.co.th" in d.current_url and "login" not in d.current_url)
        time.sleep(3)
        return True
    except Exception as e:
        print(f"❌ Error logging in {username}: {e}")
        return False

# Download report
def download_report(driver):
    report_url = "https://sellercenter.lazada.co.th/sponsor/solutions/ads/report/?spm=a2a3k.product_ads_campaign_list.doverview_report.1.40ba48b1LLUJIN#!/campaignReport/600"
    driver.get(report_url)
    print(f"✅ Navigated to Report Page: {report_url}")
    WebDriverWait(driver, 15).until(EC.presence_of_element_located((By.TAG_NAME, "body")))
    print("✅ Report page loaded.")
    try:
        driver.execute_script("document.querySelectorAll('div[style*=\"z-index\"]').forEach(el => el.remove());")
        print("✅ Removed any pop-ups or overlays.")
    except Exception as e:
        print("⚠️ No overlays found or failed to remove:", e)

    try:
        campaign_dropdown = WebDriverWait(driver, 10).until(
            EC.element_to_be_clickable((By.XPATH, '//*[@id="one-report"]/div[1]/div/div/div/div/div[2]/div/div[2]/div[2]/div/div[3]/div[2]/div[2]/div/div/div[1]/div[1]/span[2]/span[1]/span[1]'))
        )
        campaign_dropdown.click()
        print("✅ Campaign Type Dropdown Opened.")

        all_campaigns_option = WebDriverWait(driver, 10).until(
            EC.element_to_be_clickable((By.XPATH, "//li[@role='option' and @title='All Campaign Types']"))
        )
        all_campaigns_option.click()
        print("✅ Selected 'All Campaign Types'.")
    except Exception as e:
        print("❌ Error selecting campaign type:", e)

    try:
        download_button = WebDriverWait(driver, 10).until(
            EC.element_to_be_clickable((By.XPATH, '//*[@id="one-report"]/div[1]/div/div/div/div/div[2]/div/div[2]/div[2]/div/div[3]/div[2]/div[2]/div/div/div[2]/button'))
        )
        download_button.click()
        print("✅ Download button clicked. File should be downloading now.")
        time.sleep(1)
    except Exception as e:
        print("❌ Error clicking download button:", e)

# Export dashboard data
def export_dashboard_data(driver):
    dashboard_url = "https://sellercenter.lazada.co.th/ba/dashboard"
    driver.get(dashboard_url)
    print(f"✅ Navigated to Dashboard: {dashboard_url}")
    try:
        dropdown_trigger = WebDriverWait(driver, 10).until(
            EC.element_to_be_clickable((By.CLASS_NAME, "SCBADatepicker_dropdownTriggerWrapper__Tb5dy"))
        )
        dropdown_trigger.click()
        time.sleep(2)

        last_7_days_option = WebDriverWait(driver, 10).until(
            EC.element_to_be_clickable((By.XPATH, "//div[contains(@class, 'Dropdown_option') and .//span[text()='Last 7 days']]"))
        )
        last_7_days_option.click()
        print("✅ Selected 'Last 7 Days'.")

        try:
            checkbox = WebDriverWait(driver, 10).until(
                EC.presence_of_element_located((By.XPATH, "//span[contains(@class, 'ant-checkbox')]/input[@type='checkbox']"))
            )
            parent_span = checkbox.find_element(By.XPATH, "./ancestor::span")
            class_attr = parent_span.get_attribute("class")
            if class_attr and "ant-checkbox-checked" in class_attr:
                checkbox.click()
                print("✅ Checkbox was checked. It has been unchecked.")
            else:
                print("✅ Checkbox was already unchecked.")
        except Exception:
            print("⚠️ No checkbox found or already unchecked.")
            time.sleep(3)

        export_button = WebDriverWait(driver, 10).until(
            EC.element_to_be_clickable((By.XPATH, "//div[contains(@class, 'PDg9HD') and @role='button']"))
        )
        export_button.click()
        print("✅ 'Export' button clicked.")
    except Exception as e:
        print("❌ Error exporting dashboard data:", e)

# Logout
def logout(driver):
    try:
        time.sleep(4)  # <-- ADDED 4-second wait before logout
        logout_button = WebDriverWait(driver, 10).until(
            EC.element_to_be_clickable((By.XPATH, "//i[contains(@class, 'icon-layout-logout')]"))
        )
        logout_button.click()
        print("✅ Logout successful.")
    except Exception as e:
        print("❌ Error logging out:", e)

# Main function
def main():
    # ❗ Do NOT launch Chrome here. It must already be open with --remote-debugging-port=9222
    # launch_chrome_with_debugging()

    accounts = get_accounts("credentials.csv")
    if not accounts:
        print("❌ Error: No valid accounts found in CSV.")
        return

    driver = connect_to_debugging_chrome()
    print("🟢 Connected to Chrome Debugging Mode.")

    if login_lazada(driver, accounts[0][0], accounts[0][1]):
        download_report(driver)
        export_dashboard_data(driver)
        logout(driver)

    for username, password in accounts[1:8]:
        try:
            if login_lazada(driver, username, password):
                download_report(driver)
                export_dashboard_data(driver)
                logout(driver)
        except Exception as e:
            print(f"❌ Error processing account {username}: {e}")

    print("\n🎯 All accounts processed! Check Chrome for results.")

# Run the script
if __name__ == "__main__":
    main()
