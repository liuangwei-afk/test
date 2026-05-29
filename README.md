# Mac Performance Monitor

一个 macOS 性能监控插件，用于实时监控系统性能指标。

## 功能特性

- CPU 使用率监控
- 内存使用情况监控
- 磁盘 I/O 监控
- 网络流量监控
- GPU 使用率监控

## 项目结构

```
mac-performance-monitor/
├── Sources/
│   ├── Main/
│   │   └── PerformanceMonitorApp.swift
│   ├── Models/
│   │   ├── CPUStats.swift
│   │   ├── MemoryStats.swift
│   │   ├── DiskStats.swift
│   │   └── NetworkStats.swift
│   ├── Services/
│   │   ├── SystemMonitor.swift
│   │   └── DataCollector.swift
│   └── Views/
│       ├── DashboardView.swift
│       └── StatsCardView.swift
├── Resources/
│   └── Assets.xcassets/
├── Tests/
├── Package.swift
├── README.md
└── .gitignore
```

## 开发环境要求

- macOS 13.0+
- Xcode 15.0+
- Swift 5.9+

## 构建与运行

```bash
# 生成 Xcode 项目
swift package generate-xcodeproj

# 构建项目
swift build

# 运行测试
swift test
```

## 许可证

MIT License
