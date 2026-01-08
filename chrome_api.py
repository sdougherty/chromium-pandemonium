"""
Chrome Controller API Server
Provides REST API to interact with headless Chrome via Selenium
"""

from flask import Flask, request, jsonify
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC
from selenium.common.exceptions import TimeoutException, WebDriverException
import os
import json
import logging

app = Flask(__name__)

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Chrome/Selenium configuration
CHROME_HOST = os.getenv('CHROME_HOST', 'chrome')
CHROME_PORT = os.getenv('CHROME_PORT', '4444')
SELENIUM_URL = f'http://{CHROME_HOST}:{CHROME_PORT}'


def get_driver():
    """Create and return a new Chrome WebDriver instance"""
    options = webdriver.ChromeOptions()
    options.add_argument('--headless')
    options.add_argument('--no-sandbox')
    options.add_argument('--disable-dev-shm-usage')
    options.add_argument('--disable-gpu')

    try:
        driver = webdriver.Remote(
            command_executor=SELENIUM_URL,
            options=options
        )
        return driver
    except Exception as e:
        logger.error(f"Failed to create driver: {e}")
        raise


@app.route('/health', methods=['GET'])
def health():
    """Health check endpoint"""
    try:
        driver = get_driver()
        driver.quit()
        return jsonify({
            'status': 'healthy',
            'chrome_url': SELENIUM_URL
        }), 200
    except Exception as e:
        return jsonify({
            'status': 'unhealthy',
            'error': str(e)
        }), 503


@app.route('/navigate', methods=['POST'])
def navigate():
    """
    Navigate to a URL and return page information

    Request body:
    {
        "url": "https://example.com",
        "wait_for": "element_selector",  # optional
        "timeout": 10  # optional, default 10 seconds
    }

    Returns:
    {
        "url": "current_url",
        "title": "page_title",
        "html": "page_html",
        "status": "success"
    }
    """
    driver = None
    try:
        data = request.get_json()
        url = data.get('url')
        wait_for = data.get('wait_for')
        timeout = data.get('timeout', 10)

        if not url:
            return jsonify({'error': 'URL is required'}), 400

        driver = get_driver()
        logger.info(f"Navigating to: {url}")

        driver.get(url)

        # Wait for specific element if requested
        if wait_for:
            WebDriverWait(driver, timeout).until(
                EC.presence_of_element_located((By.CSS_SELECTOR, wait_for))
            )

        # Get page information
        result = {
            'status': 'success',
            'url': driver.current_url,
            'title': driver.title,
            'html': driver.page_source
        }

        return jsonify(result), 200

    except TimeoutException:
        return jsonify({
            'status': 'error',
            'error': 'Timeout waiting for element'
        }), 408
    except Exception as e:
        logger.error(f"Error navigating: {e}")
        return jsonify({
            'status': 'error',
            'error': str(e)
        }), 500
    finally:
        if driver:
            driver.quit()


@app.route('/screenshot', methods=['POST'])
def screenshot():
    """
    Take a screenshot of a URL

    Request body:
    {
        "url": "https://example.com",
        "timeout": 10  # optional
    }

    Returns:
    {
        "screenshot": "base64_encoded_png",
        "status": "success"
    }
    """
    driver = None
    try:
        data = request.get_json()
        url = data.get('url')
        timeout = data.get('timeout', 10)

        if not url:
            return jsonify({'error': 'URL is required'}), 400

        driver = get_driver()
        driver.set_page_load_timeout(timeout)
        driver.get(url)

        screenshot_base64 = driver.get_screenshot_as_base64()

        return jsonify({
            'status': 'success',
            'url': driver.current_url,
            'screenshot': screenshot_base64
        }), 200

    except Exception as e:
        logger.error(f"Error taking screenshot: {e}")
        return jsonify({
            'status': 'error',
            'error': str(e)
        }), 500
    finally:
        if driver:
            driver.quit()


@app.route('/execute', methods=['POST'])
def execute_script():
    """
    Execute JavaScript on a page

    Request body:
    {
        "url": "https://example.com",
        "script": "return document.title;",
        "timeout": 10  # optional
    }

    Returns:
    {
        "result": script_result,
        "status": "success"
    }
    """
    driver = None
    try:
        data = request.get_json()
        url = data.get('url')
        script = data.get('script')
        timeout = data.get('timeout', 10)

        if not url or not script:
            return jsonify({'error': 'URL and script are required'}), 400

        driver = get_driver()
        driver.set_page_load_timeout(timeout)
        driver.get(url)

        result = driver.execute_script(script)

        return jsonify({
            'status': 'success',
            'result': result
        }), 200

    except Exception as e:
        logger.error(f"Error executing script: {e}")
        return jsonify({
            'status': 'error',
            'error': str(e)
        }), 500
    finally:
        if driver:
            driver.quit()


@app.route('/extract', methods=['POST'])
def extract_data():
    """
    Extract data from a page using CSS selectors

    Request body:
    {
        "url": "https://example.com",
        "selectors": {
            "title": "h1",
            "links": "a"
        },
        "multiple": true,  # return all matches vs first match
        "timeout": 10
    }

    Returns:
    {
        "data": {
            "title": "extracted_text",
            "links": ["link1", "link2"]
        },
        "status": "success"
    }
    """
    driver = None
    try:
        data = request.get_json()
        url = data.get('url')
        selectors = data.get('selectors', {})
        multiple = data.get('multiple', False)
        timeout = data.get('timeout', 10)

        if not url or not selectors:
            return jsonify({'error': 'URL and selectors are required'}), 400

        driver = get_driver()
        driver.set_page_load_timeout(timeout)
        driver.get(url)

        extracted = {}

        for key, selector in selectors.items():
            try:
                if multiple:
                    elements = driver.find_elements(By.CSS_SELECTOR, selector)
                    extracted[key] = [elem.text for elem in elements]
                else:
                    element = driver.find_element(By.CSS_SELECTOR, selector)
                    extracted[key] = element.text
            except Exception as e:
                logger.warning(f"Could not extract {key}: {e}")
                extracted[key] = None

        return jsonify({
            'status': 'success',
            'data': extracted,
            'url': driver.current_url
        }), 200

    except Exception as e:
        logger.error(f"Error extracting data: {e}")
        return jsonify({
            'status': 'error',
            'error': str(e)
        }), 500
    finally:
        if driver:
            driver.quit()


@app.route('/cookies', methods=['POST'])
def get_cookies():
    """
    Get cookies from a page

    Request body:
    {
        "url": "https://example.com"
    }

    Returns:
    {
        "cookies": [...],
        "status": "success"
    }
    """
    driver = None
    try:
        data = request.get_json()
        url = data.get('url')

        if not url:
            return jsonify({'error': 'URL is required'}), 400

        driver = get_driver()
        driver.get(url)

        cookies = driver.get_cookies()

        return jsonify({
            'status': 'success',
            'cookies': cookies,
            'url': driver.current_url
        }), 200

    except Exception as e:
        logger.error(f"Error getting cookies: {e}")
        return jsonify({
            'status': 'error',
            'error': str(e)
        }), 500
    finally:
        if driver:
            driver.quit()


if __name__ == '__main__':
    app.run(host='0.0.0.0', port=5000, debug=False)
