# WeatherCN - 中国天气应用

一个简洁优雅的 macOS 天气应用，专为中国用户设计。通过 wttr.in 获取实时天气数据，支持国内热门城市快速查询、搜索和收藏功能。

## 功能特点

- 🌦 **实时天气** - 通过 wttr.in API 获取准确的天气信息
- 🏙 **热门城市** - 预置40+中国主要城市，包括所有省会和热门旅游城市
- 🔍 **城市搜索** - 支持中英文搜索城市
- ⭐ **收藏功能** - 收藏常用城市，方便快速访问
- 💻 **原生体验** - 基于 SwiftUI 开发，完美适配 macOS 系统
- 🎨 **精美界面** - 清晰的天气卡片展示，包含温度、湿度、风速等详细信息

## 系统要求

- macOS 13.0 (Ventura) 或更高版本
- Swift 5.9 或更高版本

## 编译运行

### 方法1: 使用命令行

```bash
# 编译项目
swift build

# 运行应用
./.build/debug/WeatherCN
```

### 方法2: 使用提供的脚本

```bash
# 给脚本执行权限（仅第一次需要）
chmod +x run.sh

# 编译并运行
./run.sh
```

### 方法3: 使用 Xcode（推荐用于 GUI 应用）

由于这是一个 SwiftUI macOS 应用，建议创建一个 Xcode 项目以获得更好的开发体验：

1. 打开 Xcode
2. 选择 File > New > Project
3. 选择 macOS > App
4. 将 Sources/WeatherCN 中的所有文件添加到项目中
5. 运行项目

## 项目结构

```
WeatherCN/
├── Sources/
│   └── WeatherCN/
│       ├── App/
│       │   └── WeatherCNApp.swift      # 应用入口
│       ├── Models/
│       │   ├── City.swift              # 城市数据模型
│       │   └── WeatherData.swift       # 天气数据模型
│       ├── Services/
│       │   ├── WeatherService.swift    # 天气 API 服务
│       │   └── FavoritesManager.swift  # 收藏管理
│       ├── Views/
│       │   ├── ContentView.swift       # 主视图
│       │   └── Components/
│       │       ├── SearchBar.swift     # 搜索栏
│       │       ├── CityRow.swift       # 城市列表项
│       │       └── WeatherDetailView.swift # 天气详情
│       └── WeatherCN.swift             # 包兼容性文件
├── Package.swift                       # Swift 包配置
└── run.sh                             # 运行脚本
```

## 使用说明

1. **查看天气** - 从左侧列表选择城市，右侧会显示该城市的实时天气
2. **搜索城市** - 使用顶部搜索栏输入城市名称（支持中英文）
3. **收藏城市** - 点击城市天气详情页的星标按钮添加到收藏
4. **切换视图** - 使用分段控制器在"热门城市"和"收藏城市"之间切换

## 注意事项

- 本应用依赖 wttr.in 提供天气数据，需要网络连接
- 天气数据每5分钟缓存一次，避免频繁请求
- 收藏的城市信息保存在本地 UserDefaults 中

## 开发计划

- [ ] 添加天气预报功能（未来几天）
- [ ] 支持更多城市和地区
- [ ] 添加天气通知提醒
- [ ] 深色模式优化
- [ ] 天气动画效果

## 许可证

MIT License
