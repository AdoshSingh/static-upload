#!/bin/bash

set -eu

# ---------- Colors ----------
GREEN="\033[0;32m"
BLUE="\033[0;34m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
CYAN="\033[0;36m"
RESET="\033[0m"

timestamp() {
  date '+%H:%M:%S'
}

log() {
  printf "\n${CYAN}[%s]${RESET} %b\n" "$(timestamp)" "$1"
}

success() {
  printf "${GREEN}[%s]${RESET} %b\n" "$(timestamp)" "$1"
}

warn() {
  printf "\n${YELLOW}[%s]${RESET} %b\n" "$(timestamp)" "$1"
}

error() {
  printf "${RED}[%s]${RESET} %b\n" "$(timestamp)" "$1"
}

# ---------- Start ----------
log "${BLUE}Starting application for development...${RESET}"

export $(grep -v '^#' .env | xargs)

SERVER_PID=""
WATCHER1_PID=""
WATCHER2_PID=""

BACKEND_WATCH="./src"
FRONTEND_WATCH="./public/src"

start_server() {
  log "${BLUE}Starting server...${RESET}"
  npm run dev &
  SERVER_PID=$!
  success "Backend running (PID: $SERVER_PID)"
}

stop_server() {
  if [ -n "${SERVER_PID:-}" ] && kill -0 "$SERVER_PID" 2>/dev/null; then
    warn "Stopping backend (PID: $SERVER_PID)..."
    kill "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
    success "Backend stopped"
  fi
  SERVER_PID=""
}

build_frontend() {
  log "${BLUE}Building frontend...${RESET}"
  (
    cd public || exit 1
    npm run build
  )
  success "Frontend build complete"
}

restart_backend() {
  warn "Backend change detected"
  log "${BLUE}Restarting backend...${RESET}"
  stop_server
  start_server
}

cleanup() {
  trap - INT TERM EXIT

  warn "Shutting down..."

  stop_server

  [ -n "${WATCHER1_PID:-}" ] && kill "$WATCHER1_PID" 2>/dev/null || true
  [ -n "${WATCHER2_PID:-}" ] && kill "$WATCHER2_PID" 2>/dev/null || true

  pkill -P $$ 2>/dev/null || true

  success "All processes stopped"
  exit 0
}

trap cleanup INT TERM EXIT

build_frontend
start_server

backend_watch() {
  while true; do
    inotifywait -q -r -e modify,move,create,delete "$BACKEND_WATCH" >/dev/null
    sleep 0.5
    restart_backend
  done
}

frontend_watch() {
  while true; do
    inotifywait -q -r -e modify,move,create,delete "$FRONTEND_WATCH" >/dev/null
    sleep 0.5
    warn "Frontend change detected"
    build_frontend
  done
}

backend_watch &
WATCHER1_PID=$!
success "Watching backend files..."

frontend_watch &
WATCHER2_PID=$!
success "Watching frontend files..."

wait