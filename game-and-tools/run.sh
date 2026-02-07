#!/bin/sh
set -e

MODE="$1"
shift || true

if [ -z "$MODE" ]; then
  echo "Usage:"
  echo "  ./run.sh game"
  echo "  ./run.sh terrain"
  echo "  ./run.sh collision"
  exit 1
fi

zig build run -- "$MODE" "$@"