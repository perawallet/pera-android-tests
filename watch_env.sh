#!/bin/bash
# Auto-encrypts .env when modified (for local development)

ENV_FILE=".env"
ENCRYPTED_FILE=".env.enc"

# Verify dependencies
command -v openssl >/dev/null || { echo "Install openssl first"; exit 1; }
command -v inotifywait >/dev/null || { 
  echo "Install inotify-tools:";
  echo "  Linux: sudo apt-get install inotify-tools";
  echo "  Mac: brew install fswatch";
  exit 1;
}

# Get password (matches GitHub Secrets)
read -sp "Enter encryption password: " password
echo

# Initial encryption
[ -f "$ENV_FILE" ] && openssl aes-256-cbc -salt -pbkdf2 -iter 10000 \
  -in "$ENV_FILE" -out "$ENCRYPTED_FILE" -pass pass:"$password"

# Watch for changes (Linux/Mac compatible)
echo "🔍 Watching $ENV_FILE..."
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
  inotifywait -qm -e close_write --format "%w%f" "$ENV_FILE" | while read -r file
  do
    encrypt_env
  done
else # MacOS
  fswatch -o "$ENV_FILE" | while read -r 
  do
    encrypt_env
  done
fi

encrypt_env() {
  openssl aes-256-cbc -salt -pbkdf2 -iter 10000 \
    -in "$ENV_FILE" -out "$ENCRYPTED_FILE" -pass pass:"$password"
  echo "✅ Encrypted at $(date +%H:%M:%S)"
}