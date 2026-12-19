#!/bin/bash
# Fails while networking.md still has the irrelevant "IPv6 access" section
! grep -q "^## IPv6 access" WSL/networking.md || { echo "FAIL: IPv6 access section present"; exit 1; }
