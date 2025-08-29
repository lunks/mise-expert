#!/usr/bin/env bash
set -euo pipefail

echo "Testing expert plugin..."

mise plugin link --force expert .


mise --debug install expert@nightly

inst_dir=$(mise where expert@nightly)
echo "Installed to: $inst_dir"
if [ ! -d "$inst_dir" ]; then
  echo "Install directory not found: $inst_dir" >&2
  exit 1
fi

if [ -x "$inst_dir/bin/expert" ] || [ -x "$inst_dir/bin/expert.exe" ]; then
  echo "Binary present under bin/"
else
  echo "Expected expert binary under $inst_dir/bin" >&2
  ls -la "$inst_dir" || true
  exit 1
fi

mise x expert -- which expert

echo "All tests passed!"
