# Quick Start Guide

Get up and running with chromium-pandemonium in 5 minutes!

## Step 1: Start the Services

```bash
docker-compose up -d
```

Wait about 30 seconds for services to initialize.

## Step 2: Verify Everything Works

```bash
./chrome.sh health
```

You should see:
```json
{
  "status": "healthy",
  "chrome_url": "http://chrome:4444"
}
```

## Step 3: Try Your First Command

```bash
# Navigate to a webpage
./chrome.sh navigate https://example.com
```

Output:
```
Status: success
URL: https://example.com/
Title: Example Domain
HTML Length: 1256 characters
```

## Step 4: Get Raw HTML

```bash
CHROME_OUTPUT_FORMAT=html ./chrome.sh navigate https://example.com
```

## Step 5: Take a Screenshot

```bash
./chrome.sh screenshot https://github.com github.png
```

## Step 6: Extract Data

```bash
./chrome.sh extract https://example.com \
  title=h1 \
  description=p
```

Output:
```json
{
  "status": "success",
  "data": {
    "title": "Example Domain",
    "description": "This domain is for use in illustrative examples..."
  },
  "url": "https://example.com/"
}
```

## Common Commands

```bash
# Execute JavaScript
./chrome.sh execute https://example.com "return document.title"

# Get all links
./chrome.sh extract-all https://example.com links=a

# Get cookies
./chrome.sh cookies https://example.com

# JSON output
CHROME_OUTPUT_FORMAT=json ./chrome.sh navigate https://example.com
```

## Stopping the Services

```bash
docker-compose down
```

## Troubleshooting

### Services won't start
```bash
# View logs
docker-compose logs -f

# Restart
docker-compose restart
```

### Need to rebuild
```bash
docker-compose down
docker-compose up -d --build
```

### Check what's running
```bash
docker-compose ps
```

## Next Steps

- Read the full [README.md](README.md) for detailed documentation
- Explore all API endpoints
- Build automation scripts
- Integrate with your application

## Example: Web Scraping Script

Create a file `scrape.sh`:

```bash
#!/bin/bash

# Scrape multiple pages
urls=(
  "https://example.com"
  "https://github.com"
  "https://stackoverflow.com"
)

for url in "${urls[@]}"; do
  echo "Scraping: $url"
  ./chrome.sh extract "$url" title=h1 > "${url//\//_}.json"
done

echo "Done! Check the JSON files."
```

Make it executable and run:
```bash
chmod +x scrape.sh
./scrape.sh
```

Happy browsing! 🚀
