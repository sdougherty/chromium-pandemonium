#!/bin/bash

# Chrome Controller - Interactive Bash Script
# This script provides easy command-line access to headless Chrome

set -e

# Configuration
API_URL="${CHROME_API_URL:-http://localhost:5000}"
OUTPUT_FORMAT="${CHROME_OUTPUT_FORMAT:-pretty}"  # pretty, json, html

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
print_error() {
    echo -e "${RED}Error: $1${NC}" >&2
}

print_success() {
    echo -e "${GREEN}$1${NC}"
}

print_info() {
    echo -e "${BLUE}$1${NC}"
}

print_warning() {
    echo -e "${YELLOW}$1${NC}"
}

check_dependencies() {
    if ! command -v curl &> /dev/null; then
        print_error "curl is required but not installed"
        exit 1
    fi

    if ! command -v jq &> /dev/null; then
        print_warning "jq is not installed. Install it for better JSON formatting"
    fi
}

check_api_health() {
    if ! curl -s -f "${API_URL}/health" > /dev/null 2>&1; then
        print_error "Chrome API is not responding at ${API_URL}"
        print_info "Make sure Docker containers are running: docker-compose up -d"
        exit 1
    fi
}

format_output() {
    local response="$1"

    if command -v jq &> /dev/null; then
        echo "$response" | jq '.'
    else
        echo "$response"
    fi
}

# Command functions
cmd_health() {
    print_info "Checking Chrome API health..."
    response=$(curl -s "${API_URL}/health")
    format_output "$response"
}

cmd_navigate() {
    local url="$1"
    local wait_for="${2:-}"
    local timeout="${3:-10}"

    if [ -z "$url" ]; then
        print_error "URL is required"
        echo "Usage: $0 navigate <url> [wait_for_selector] [timeout]"
        exit 1
    fi

    print_info "Navigating to: $url"

    if [ -n "$wait_for" ]; then
        data=$(jq -n \
            --arg url "$url" \
            --arg wait "$wait_for" \
            --argjson timeout "$timeout" \
            '{url: $url, wait_for: $wait, timeout: $timeout}')
    else
        data=$(jq -n \
            --arg url "$url" \
            --argjson timeout "$timeout" \
            '{url: $url, timeout: $timeout}')
    fi

    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d "$data" \
        "${API_URL}/navigate")

    if [ "$OUTPUT_FORMAT" = "html" ]; then
        echo "$response" | jq -r '.html // empty'
    elif [ "$OUTPUT_FORMAT" = "json" ]; then
        format_output "$response"
    else
        # Pretty format
        echo "$response" | jq -r '
            "Status: \(.status)",
            "URL: \(.url)",
            "Title: \(.title)",
            "HTML Length: \(.html | length) characters"
        '
    fi
}

cmd_screenshot() {
    local url="$1"
    local output_file="${2:-screenshot.png}"

    if [ -z "$url" ]; then
        print_error "URL is required"
        echo "Usage: $0 screenshot <url> [output_file]"
        exit 1
    fi

    print_info "Taking screenshot of: $url"

    data=$(jq -n --arg url "$url" '{url: $url}')

    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d "$data" \
        "${API_URL}/screenshot")

    screenshot_b64=$(echo "$response" | jq -r '.screenshot // empty')

    if [ -n "$screenshot_b64" ]; then
        echo "$screenshot_b64" | base64 -d > "$output_file"
        print_success "Screenshot saved to: $output_file"
    else
        print_error "Failed to capture screenshot"
        format_output "$response"
        exit 1
    fi
}

cmd_execute() {
    local url="$1"
    local script="$2"

    if [ -z "$url" ] || [ -z "$script" ]; then
        print_error "URL and script are required"
        echo "Usage: $0 execute <url> <javascript>"
        exit 1
    fi

    print_info "Executing script on: $url"

    data=$(jq -n \
        --arg url "$url" \
        --arg script "$script" \
        '{url: $url, script: $script}')

    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d "$data" \
        "${API_URL}/execute")

    format_output "$response"
}

cmd_extract() {
    local url="$1"
    shift

    if [ -z "$url" ]; then
        print_error "URL is required"
        echo "Usage: $0 extract <url> <key1=selector1> [key2=selector2] ..."
        exit 1
    fi

    print_info "Extracting data from: $url"

    # Build selectors object
    selectors="{"
    first=true
    for pair in "$@"; do
        key="${pair%%=*}"
        selector="${pair#*=}"
        if [ "$first" = true ]; then
            selectors+="\"$key\":\"$selector\""
            first=false
        else
            selectors+=",\"$key\":\"$selector\""
        fi
    done
    selectors+="}"

    data=$(jq -n \
        --arg url "$url" \
        --argjson selectors "$selectors" \
        '{url: $url, selectors: $selectors, multiple: false}')

    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d "$data" \
        "${API_URL}/extract")

    format_output "$response"
}

cmd_extract_all() {
    local url="$1"
    shift

    if [ -z "$url" ]; then
        print_error "URL is required"
        echo "Usage: $0 extract-all <url> <key1=selector1> [key2=selector2] ..."
        exit 1
    fi

    print_info "Extracting all matching data from: $url"

    # Build selectors object
    selectors="{"
    first=true
    for pair in "$@"; do
        key="${pair%%=*}"
        selector="${pair#*=}"
        if [ "$first" = true ]; then
            selectors+="\"$key\":\"$selector\""
            first=false
        else
            selectors+=",\"$key\":\"$selector\""
        fi
    done
    selectors+="}"

    data=$(jq -n \
        --arg url "$url" \
        --argjson selectors "$selectors" \
        '{url: $url, selectors: $selectors, multiple: true}')

    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d "$data" \
        "${API_URL}/extract")

    format_output "$response"
}

cmd_cookies() {
    local url="$1"

    if [ -z "$url" ]; then
        print_error "URL is required"
        echo "Usage: $0 cookies <url>"
        exit 1
    fi

    print_info "Getting cookies from: $url"

    data=$(jq -n --arg url "$url" '{url: $url}')

    response=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d "$data" \
        "${API_URL}/cookies")

    format_output "$response"
}

cmd_help() {
    cat << EOF
Chrome Controller - Headless Chrome Interaction Script

Usage: $0 <command> [arguments]

Commands:
  health                           Check API health status
  navigate <url> [selector] [timeout]
                                   Navigate to URL and return page HTML
  screenshot <url> [output_file]   Take screenshot and save to file
  execute <url> <javascript>       Execute JavaScript on page
  extract <url> key=selector ...   Extract data using CSS selectors (first match)
  extract-all <url> key=selector   Extract data using CSS selectors (all matches)
  cookies <url>                    Get cookies from page
  help                             Show this help message

Environment Variables:
  CHROME_API_URL                   API URL (default: http://localhost:5000)
  CHROME_OUTPUT_FORMAT             Output format: pretty, json, html (default: pretty)

Examples:
  # Check health
  $0 health

  # Navigate to a page and get HTML
  $0 navigate https://example.com

  # Navigate and get raw HTML output
  CHROME_OUTPUT_FORMAT=html $0 navigate https://example.com

  # Wait for an element before returning
  $0 navigate https://example.com "h1"

  # Take a screenshot
  $0 screenshot https://example.com my-screenshot.png

  # Execute JavaScript
  $0 execute https://example.com "return document.title"

  # Extract specific data
  $0 extract https://example.com title=h1 description="meta[name=description]"

  # Extract all links
  $0 extract-all https://example.com links=a

  # Get cookies
  $0 cookies https://example.com

  # Get JSON output
  CHROME_OUTPUT_FORMAT=json $0 navigate https://example.com

Docker Management:
  # Start services
  docker-compose up -d

  # View logs
  docker-compose logs -f

  # Stop services
  docker-compose down

EOF
}

# Main script
main() {
    check_dependencies

    if [ $# -eq 0 ]; then
        cmd_help
        exit 0
    fi

    command="$1"
    shift

    # Only check API health for commands that need it
    if [ "$command" != "help" ]; then
        check_api_health
    fi

    case "$command" in
        health)
            cmd_health
            ;;
        navigate|browse|visit)
            cmd_navigate "$@"
            ;;
        screenshot|snap)
            cmd_screenshot "$@"
            ;;
        execute|exec|js)
            cmd_execute "$@"
            ;;
        extract|get)
            cmd_extract "$@"
            ;;
        extract-all|get-all)
            cmd_extract_all "$@"
            ;;
        cookies)
            cmd_cookies "$@"
            ;;
        help|--help|-h)
            cmd_help
            ;;
        *)
            print_error "Unknown command: $command"
            echo ""
            cmd_help
            exit 1
            ;;
    esac
}

main "$@"
