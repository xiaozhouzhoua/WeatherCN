#!/bin/bash

# Build and run WeatherCN macOS App
echo "Building WeatherCN..."
swift build

if [ $? -eq 0 ]; then
    echo "Build successful! Running application..."
    ./.build/debug/WeatherCN
else
    echo "Build failed. Please check the errors above."
    exit 1
fi
