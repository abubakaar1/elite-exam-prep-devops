"""
Selenium Automated Tests (Section D) - Elite Exam Prep
Minimum 3 test cases required; 5 are provided.

Run:
    pip install selenium
    python test_app.py
App must be running first (docker compose up) at http://localhost:8080
Override with:  APP_URL=http://localhost:30080 python test_app.py
"""
import os
import time
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC

APP_URL = os.environ.get("APP_URL", "http://localhost:8080")


def make_driver():
    options = Options()
    if os.environ.get("HEADLESS", "1") == "1":
        options.add_argument("--headless=new")
    options.add_argument("--no-sandbox")
    options.add_argument("--disable-dev-shm-usage")
    options.add_argument("--window-size=1280,900")
    if os.environ.get("CHROME_BIN"):
        options.binary_location = os.environ["CHROME_BIN"]
    return webdriver.Chrome(options=options)


def test_1_homepage_loads(driver):
    """Verify homepage loads with correct heading."""
    driver.get(APP_URL)
    heading = WebDriverWait(driver, 10).until(
        EC.presence_of_element_located((By.ID, "main-heading")))
    assert "Elite Exam Prep" in heading.text, heading.text
    assert "Elite Exam Prep" in driver.title
    print("PASS: Test 1 - Homepage loads")


def test_2_frontend_backend_api(driver):
    """Check frontend-to-backend API response (papers table fills from API)."""
    driver.get(APP_URL)
    WebDriverWait(driver, 10).until(
        lambda d: "Mathematics" in d.find_element(By.ID, "papers-body").text)
    status = driver.find_element(By.ID, "api-status").text
    assert "connected" in status.lower(), status
    print("PASS: Test 2 - Frontend connected to backend API, papers loaded")


def test_3_search_filter(driver):
    """Validate search/filter behaviour."""
    driver.get(APP_URL)
    WebDriverWait(driver, 10).until(
        EC.presence_of_element_located((By.ID, "search-input")))
    box = driver.find_element(By.ID, "search-input")
    box.clear(); box.send_keys("Physics")
    driver.find_element(By.ID, "search-btn").click()
    time.sleep(1.5)
    rows = driver.find_element(By.ID, "papers-body").text
    assert "Physics" in rows and "Chemistry" not in rows, rows
    print("PASS: Test 3 - Search filter works")


def test_4_login_form(driver):
    """Validate login form behaviour with demo account."""
    driver.get(APP_URL)
    driver.find_element(By.ID, "login-email").clear()
    driver.find_element(By.ID, "login-email").send_keys("student@elite.edu")
    driver.find_element(By.ID, "login-password").clear()
    driver.find_element(By.ID, "login-password").send_keys("exam123")
    driver.find_element(By.ID, "login-btn").click()
    WebDriverWait(driver, 10).until(
        lambda d: "Login successful" in d.find_element(By.ID, "login-msg").text)
    print("PASS: Test 4 - Login form works")


def test_5_navigation_and_add_paper(driver):
    """Validate navigation links and add-paper form."""
    driver.get(APP_URL)
    driver.find_element(By.ID, "nav-papers").click()
    time.sleep(0.5)
    driver.find_element(By.ID, "add-subject").send_keys("English")
    driver.find_element(By.ID, "add-btn").click()
    WebDriverWait(driver, 10).until(
        lambda d: "added successfully" in d.find_element(By.ID, "add-msg").text)
    print("PASS: Test 5 - Navigation + Add Paper form works")


if __name__ == "__main__":
    driver = make_driver()
    tests = [test_1_homepage_loads, test_2_frontend_backend_api,
             test_3_search_filter, test_4_login_form, test_5_navigation_and_add_paper]
    passed = failed = 0
    try:
        for t in tests:
            try:
                t(driver); passed += 1
            except Exception as e:
                failed += 1; print(f"FAIL: {t.__name__} - {e}")
        driver.save_screenshot("selenium-result.png")
        print("Screenshot saved: selenium-result.png")
    finally:
        driver.quit()
    print(f"\nSelenium Tests: {passed} passed, {failed} failed")
    raise SystemExit(1 if failed else 0)
