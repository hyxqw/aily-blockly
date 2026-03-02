# ExpenseTracker - 个人日常消费记录汇总

一款使用 SwiftUI 开发的 iPhone 个人消费记录应用，帮助你轻松记录和统计日常消费行为。

## 功能特性

### 📋 消费记录
- 按月浏览消费记录，支持前后月份切换
- 按日期分组展示，直观清晰
- 支持左滑删除、点击编辑
- 显示本月总支出与日均支出

### ➕ 添加/编辑消费
- 输入金额（支持小数）
- 自定义消费名称
- 选择消费分类（9大类别）
- 选择消费日期和时间
- 填写备注

### 📊 消费统计
- 本月总支出汇总
- 环形图展示各分类占比
- 各分类明细列表，含进度条和占比百分比

### 💾 数据持久化
- 使用 `UserDefaults` 本地存储，无需网络，数据安全私密

## 消费分类

| 分类 | 图标 |
|------|------|
| 餐饮 | 🍴 |
| 交通 | 🚗 |
| 购物 | 👜 |
| 娱乐 | 🎮 |
| 医疗健康 | ❤️ |
| 住房 | 🏠 |
| 教育 | 📚 |
| 旅行 | ✈️ |
| 其他 | ⭕ |

## 技术栈

- **语言**: Swift 5.9+
- **框架**: SwiftUI, Charts
- **数据存储**: UserDefaults（JSON 编码）
- **最低系统要求**: iOS 17.0+
- **架构**: MVVM

## 项目结构

```
ExpenseTracker/
├── ExpenseTrackerApp.swift        # 应用入口
├── ContentView.swift              # 主视图（TabView）
├── Models/
│   └── Expense.swift             # 数据模型（Expense, ExpenseCategory）
├── ViewModels/
│   └── ExpenseViewModel.swift    # 业务逻辑与数据管理
└── Views/
    ├── ExpenseListView.swift     # 消费列表视图
    ├── AddExpenseView.swift      # 添加/编辑消费视图
    └── SummaryView.swift         # 统计汇总视图
```

## 如何运行

1. 确保已安装 Xcode 15.0 或更高版本
2. 打开 `ExpenseTracker.xcodeproj`
3. 选择目标设备（iPhone 模拟器或真机）
4. 点击运行（⌘+R）

> **注意**: 首次运行真机需要在 Xcode 中配置有效的 Apple Developer 账号，或使用模拟器运行。

## 截图预览

| 消费列表 | 添加消费 | 消费统计 |
|---------|---------|---------|
| 按月浏览所有消费记录 | 快速录入消费信息 | 分类饼图与明细 |
