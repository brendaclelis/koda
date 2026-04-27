#!/bin/bash
set -e
xcodebuild \
  -project leanring-buddy.xcodeproj \
  -scheme leanring-buddy \
  -configuration Debug \
  -allowProvisioningUpdates \
  build 2>&1 | tail -5
