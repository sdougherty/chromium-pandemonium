# well-architected-tool

**Headless Chrome Docker Setup with Interactive Bash Interface**

A complete Docker-based solution for running headless Chrome with a REST API and convenient bash script for browser automation, web scraping, and testing.

## 🚀 Features

- **Headless Chrome**: Based on official `selenium/standalone-chrome` Docker image
- **REST API**: Python Flask API for programmatic control
- **Interactive CLI**: Bash script for easy command-line interaction
- **Multiple Output Formats**: HTML, JSON, and pretty-printed formats
- **Rich Functionality**:
  - Navigate to URLs and retrieve page content
  - Take screenshots
  - Execute JavaScript
  - Extract data with CSS selectors
  - Manage cookies
  - Wait for dynamic content

## 📋 Prerequisites

- Docker (20.10+)
- Docker Compose (2.0+)
- curl (for bash script)
- jq (optional, for better JSON formatting)

## 🏗️ Architecture

```
┌─────────────────┐
│   chrome.sh     │  ← Interactive Bash Script
│  (CLI Interface)│
└────────┬────────┘
         │ HTTP
         ↓
┌─────────────────┐
│  Chrome API     │  ← Flask REST API (Port 5000)
│  (Python/Flask) │
└────────┬────────┘
         │ Selenium WebDriver
         ↓
┌─────────────────┐
│ Headless Chrome │  ← Selenium Standalone Chrome (Port 4444)
│  (selenium/*)   │
└─────────────────┘
```

## 🛠️ Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd well-architected-tool
```

### 2. Start the Services

```bash
# Start Chrome and API containers
docker-compose up -d

# Check logs
docker-compose logs -f

# Wait for services to be healthy (takes ~10-30 seconds)
```

### 3. Verify Installation

```bash
# Check API health
./chrome.sh health

# Or directly with curl
curl http://localhost:5000/health
```

## 📖 Usage

### Using the Bash Script (Recommended)

The `chrome.sh` script provides an easy interface to interact with headless Chrome.

#### Basic Navigation

```bash
# Navigate to a URL and get page information
./chrome.sh navigate https://example.com

# Get raw HTML output
CHROME_OUTPUT_FORMAT=html ./chrome.sh navigate https://example.com

# Get JSON output
CHROME_OUTPUT_FORMAT=json ./chrome.sh navigate https://example.com
```

#### Screenshots

```bash
# Take a screenshot
./chrome.sh screenshot https://example.com screenshot.png

# Screenshot with default name (screenshot.png)
./chrome.sh screenshot https://github.com
```

#### Execute JavaScript

```bash
# Get page title
./chrome.sh execute https://example.com "return document.title"

# Get all links count
./chrome.sh execute https://example.com "return document.querySelectorAll('a').length"

# Get complex data
./chrome.sh execute https://example.com "return {title: document.title, links: document.querySelectorAll('a').length}"
```

#### Extract Data

```bash
# Extract specific elements (first match)
./chrome.sh extract https://example.com title=h1 description="p"

# Extract all matching elements
./chrome.sh extract-all https://example.com links=a headers="h1,h2,h3"

# Complex selectors
./chrome.sh extract https://github.com \
  title="h1.h2" \
  description="meta[name='description']" \
  logo="img.avatar"
```

#### Get Cookies

```bash
# Retrieve all cookies from a page
./chrome.sh cookies https://example.com
```

#### Wait for Dynamic Content

```bash
# Wait for specific element to load before returning
./chrome.sh navigate https://example.com "div.loaded-content" 30

# Arguments: URL, CSS_SELECTOR, TIMEOUT_SECONDS
```

### Using the REST API Directly

The API runs on `http://localhost:5000` and accepts JSON requests.

#### Health Check

```bash
curl http://localhost:5000/health
```

#### Navigate to URL

```bash
curl -X POST http://localhost:5000/navigate \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://example.com",
    "timeout": 10
  }'
```

#### Take Screenshot

```bash
curl -X POST http://localhost:5000/screenshot \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://example.com"
  }' | jq -r '.screenshot' | base64 -d > screenshot.png
```

#### Execute JavaScript

```bash
curl -X POST http://localhost:5000/execute \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://example.com",
    "script": "return document.title"
  }'
```

#### Extract Data

```bash
curl -X POST http://localhost:5000/extract \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://example.com",
    "selectors": {
      "title": "h1",
      "description": "p"
    },
    "multiple": false
  }'
```

#### Get Cookies

```bash
curl -X POST http://localhost:5000/cookies \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://example.com"
  }'
```

## 🔧 Configuration

### Environment Variables

#### chrome.sh Script

```bash
# API URL (default: http://localhost:5000)
export CHROME_API_URL="http://localhost:5000"

# Output format: pretty, json, html (default: pretty)
export CHROME_OUTPUT_FORMAT="json"
```

#### docker-compose.yml

```yaml
# Chrome container settings
environment:
  - SE_NODE_MAX_SESSIONS=5      # Max concurrent sessions
  - SE_NODE_SESSION_TIMEOUT=300  # Session timeout in seconds
  - SE_VNC_NO_PASSWORD=1         # VNC without password

# API container settings
environment:
  - CHROME_HOST=chrome           # Chrome container name
  - CHROME_PORT=4444             # Selenium port
```

## 📊 API Endpoints

| Endpoint | Method | Description | Request Body |
|----------|--------|-------------|--------------|
| `/health` | GET | Health check | - |
| `/navigate` | POST | Navigate to URL | `{url, wait_for?, timeout?}` |
| `/screenshot` | POST | Take screenshot | `{url, timeout?}` |
| `/execute` | POST | Execute JavaScript | `{url, script, timeout?}` |
| `/extract` | POST | Extract data | `{url, selectors, multiple?, timeout?}` |
| `/cookies` | POST | Get cookies | `{url}` |

## 🐛 Debugging

### View Logs

```bash
# All services
docker-compose logs -f

# Chrome only
docker-compose logs -f chrome

# API only
docker-compose logs -f chrome-api
```

### VNC Access (Visual Debugging)

The Chrome container includes a VNC server for visual debugging:

```bash
# Access via browser
open http://localhost:7900

# Default password: secret
# Or connect with any VNC client to localhost:7900
```

### Check Container Status

```bash
# View running containers
docker-compose ps

# Check health status
docker-compose ps chrome chrome-api
```

## 🛑 Common Issues

### API Not Responding

```bash
# Restart services
docker-compose restart

# Check if Chrome is healthy
curl http://localhost:4444/wd/hub/status
```

### Out of Memory

If you see Chrome crashes, increase shared memory:

```yaml
# In docker-compose.yml
shm_size: 4gb  # Increase from 2gb
```

### Timeout Errors

Increase timeout values:

```bash
# In bash script
./chrome.sh navigate https://slow-site.com "h1" 60

# Or in API call
{
  "url": "https://slow-site.com",
  "timeout": 60
}
```

## 🧪 Examples

### Web Scraping Example

```bash
# Scrape Hacker News front page
./chrome.sh extract-all https://news.ycombinator.com \
  titles=".titleline > a" \
  scores=".score"
```

### Testing Example

```bash
# Navigate and verify page loads
response=$(CHROME_OUTPUT_FORMAT=json ./chrome.sh navigate https://example.com)
title=$(echo "$response" | jq -r '.title')

if [[ "$title" == "Example Domain" ]]; then
  echo "✓ Page loaded correctly"
else
  echo "✗ Page title mismatch"
fi
```

### Screenshot Automation

```bash
# Take screenshots of multiple sites
urls=("https://github.com" "https://google.com" "https://stackoverflow.com")

for url in "${urls[@]}"; do
  filename=$(echo "$url" | sed 's/https:\/\///' | sed 's/\//-/g').png
  ./chrome.sh screenshot "$url" "$filename"
  echo "Captured: $filename"
done
```

## 🔒 Security Considerations

- **Isolation**: Chrome runs in a Docker container with limited resources
- **No Persistence**: Each browser session is isolated and destroyed after use
- **Network**: Containers run on a dedicated bridge network
- **Input Validation**: API validates and sanitizes all inputs

**Warning**: Do not expose the API (port 5000) to the public internet without authentication.

## 📦 Project Structure

```
well-architected-tool/
├── chrome_api.py         # Flask REST API server
├── chrome.sh             # Interactive bash script
├── docker-compose.yml    # Docker Compose configuration
├── Dockerfile            # API container image
├── requirements.txt      # Python dependencies
├── CLAUDE.md             # AI assistant guide
└── README.md             # This file
```

## 🚦 Starting and Stopping

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# Stop and remove volumes
docker-compose down -v

# Rebuild and start
docker-compose up -d --build

# View resource usage
docker stats
```

## 📝 License

This project is provided as-is for educational and development purposes.

## 🤝 Contributing

Contributions are welcome! Please ensure:
- Code follows PEP 8 (Python) and ShellCheck standards (Bash)
- All changes are tested
- Documentation is updated

## 📚 Additional Resources

- [Selenium Documentation](https://www.selenium.dev/documentation/)
- [Chrome DevTools Protocol](https://chromedevtools.github.io/devtools-protocol/)
- [Docker Compose Reference](https://docs.docker.com/compose/)
- [selenium/standalone-chrome on Docker Hub](https://hub.docker.com/r/selenium/standalone-chrome)

## 🆘 Support

For issues and questions:
1. Check the [Common Issues](#-common-issues) section
2. Review Docker logs: `docker-compose logs`
3. Open an issue on GitHub

---

**Base Image**: Built on [selenium/standalone-chrome](https://hub.docker.com/r/selenium/standalone-chrome) - Official Selenium Docker images maintained by the Selenium project.