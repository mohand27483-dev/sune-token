#!/bin/bash
set -e
xcodegen generate
xcodebuild -project Sune.xcodeproj -scheme Sune -destination "generic/platform=iOS" \
  -configuration Release -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
APP="build/Build/Products/Release-iphoneos/Sune.app"
mkdir -p Payload && cp -R "$APP" Payload/
zip -r -q Sune.ipa Payload
