#!/bin/bash

# Ollama Web Search/Fetch CLI
# Usage: ./ollama-search.sh [-k API_KEY] <search|fetch|help> [args...]

API_BASE="https://ollama.com/api"
API_KEY="${OLLAMA_API_KEY}"

usage() {
  cat <<EOF
Usage: $(basename "$0") [-k API_KEY] <subcommand> [args...]

Subcommands:
  search <query> [max_results]  Search the web (max_results defaults to 5)
  fetch <url>                   Fetch web page content
  help                          Show this help

Options:
  -k API_KEY                    Ollama API Key (can also be set via OLLAMA_API_KEY env var)

Example:
  $(basename "$0") search "ollama news" 3 | jq .
  $(basename "$0") fetch "https://example.com" | jq -r .content
EOF
}

# Parse options
while getopts "k:" opt; do
  case $opt in
    k) API_KEY="$OPTARG" ;;
    *) usage; exit 1 ;;
  esac
done
shift $((OPTIND-1))

SUBCOMMAND=$1
shift

if [ -z "$SUBCOMMAND" ] || [ "$SUBCOMMAND" = "help" ]; then
  usage
  exit 0
fi

# Ensure API Key is set
if [ -z "$API_KEY" ]; then
  echo "Error: API key is required. Use -k or set OLLAMA_API_KEY." >&2
  exit 1
fi

case "$SUBCOMMAND" in
  search)
    QUERY="$1"
    MAX_RESULTS="${2:-5}"
    if [ -z "$QUERY" ]; then
      echo "Error: Search query is required." >&2
      exit 1
    fi
    
    # Simple JSON escaping for double quotes
    ESCAPED_QUERY=$(echo "$QUERY" | sed 's/"/\\"/g')
    JSON_DATA=$(printf '{"query": "%s", "max_results": %d}' "$ESCAPED_QUERY" "$MAX_RESULTS")
    
    curl -s -X POST "${API_BASE}/web_search" \
      -H "Authorization: Bearer ${API_KEY}" \
      -H "Content-Type: application/json" \
      -d "$JSON_DATA"
    ;;

  fetch)
    URL="$1"
    if [ -z "$URL" ]; then
      echo "Error: URL is required." >&2
      exit 1
    fi

    # Simple JSON escaping for double quotes
    ESCAPED_URL=$(echo "$URL" | sed 's/"/\\"/g')
    JSON_DATA=$(printf '{"url": "%s"}' "$ESCAPED_URL")

    curl -s -X POST "${API_BASE}/web_fetch" \
      -H "Authorization: Bearer ${API_KEY}" \
      -H "Content-Type: application/json" \
      -d "$JSON_DATA"
    ;;

  *)
    echo "Error: Unknown subcommand '$SUBCOMMAND'" >&2
    usage
    exit 1
    ;;
esac
