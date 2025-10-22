#!/bin/bash

echo "🌤️  WeatherCN - 中国天气应用"
echo "================================"
echo ""

# Build the application
echo "📦 编译应用中..."
swift build -c release

if [ $? -ne 0 ]; then
    echo "❌ 编译失败，请检查错误信息"
    exit 1
fi

echo "✅ 编译成功！"
echo ""

# Check if we're in a graphical environment
if [[ -z "$DISPLAY" ]] && [[ "$TERM_PROGRAM" != "Apple_Terminal" ]] && [[ "$TERM_PROGRAM" != "iTerm.app" ]]; then
    echo "⚠️  注意：这是一个GUI应用，需要在图形环境中运行"
fi

echo "🚀 启动应用..."
echo ""
echo "提示："
echo "- 如果应用没有UI窗口显示，请使用 Xcode 打开项目运行"
echo "- 运行 ./create_xcode_project.sh 生成 Xcode 项目"
echo ""

# Run the app
./.build/release/WeatherCN
