#!/bin/bash

# Create an Xcode project for WeatherCN macOS App
echo "Creating Xcode project for WeatherCN..."

# Generate xcodeproj using swift package
swift package generate-xcodeproj

if [ $? -eq 0 ]; then
    echo "✅ Xcode project created successfully!"
    echo "📂 You can now open WeatherCN.xcodeproj in Xcode"
    echo ""
    echo "Next steps:"
    echo "1. Open WeatherCN.xcodeproj in Xcode"
    echo "2. Select WeatherCN target"
    echo "3. Change the executable type to App in Build Settings if needed"
    echo "4. Run the project (⌘+R)"
    
    # Try to open in Xcode if available
    if command -v xed &> /dev/null; then
        echo ""
        read -p "Would you like to open the project in Xcode now? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            xed WeatherCN.xcodeproj
        fi
    fi
else
    echo "❌ Failed to create Xcode project"
    exit 1
fi
