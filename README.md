# The Heirloom Archive

一个基于 Flutter 的家庭库存管理应用，通过 AI 识别帮助用户高效管理家庭物品。

## 项目简介

**The Heirloom Archive** 是一个面向家庭场景的物品智能管理应用，核心目标是把家庭中食品、药品、日用品等物品的管理流程，从"靠记忆"转变为"可记录、可追踪、可提醒、可分析"的数字化闭环。

### 核心价值

- **AI 智能导入** - 拍照、订单截图、小票等多种方式快速录入物品
- **批量复核** - AI 识别结果人工校正，保证入库质量
- **库存管理** - 搜索、筛选、编辑、快速消耗，轻松管理家庭物品
- **智能提醒** - 低库存、临期物品自动提醒，减少浪费与断货
- **购物清单** - 一键加入购物清单，形成补货闭环
- **统计分析** - 月度支出、分类分布，洞察家庭消费习惯

## 功能特性

### 📦 物品录入
- 手动新增物品
- 实物拍照识别（AI）
- 电商订单截图识别
- 购物小票识别
- 标签/日期信息补充

### ✅ 批量复核
- 查看 AI 识别结果
- 修正名称、品牌、分类、数量、单位、价格
- 批量设置字段
- 调整裁切结果

### 📊 库存管理
- 库存列表与搜索
- 分类筛选
- 物品详情与编辑
- 快速消耗
- 同名同品牌自动合并入库

### 🔔 提醒与补货
- 低库存提醒
- 临期物品提醒
- 一键加入购物清单
- 本地通知跳转详情

### 📈 统计分析
- 月度支出统计
- 总物品数、低库存数
- 即将过期、已过期物品
- 分类分布与趋势

### 👨‍👩‍👧‍👦 家庭管理
- 家庭信息管理
- 邀请码机制
- 成员管理

### ⚙️ 其他功能
- 中英文切换
- Light / Dark / System 主题模式
- 本地通知配置

## 技术栈

| 领域 | 技术 |
|------|------|
| UI 框架 | Flutter 3.x |
| 状态管理 | Riverpod |
| 路由 | GoRouter |
| 本地数据 | Hive |
| 本地配置 | SharedPreferences |
| 网络请求 | Dio |
| AI 视觉识别 | Qwen VL (qwen-vl-max) |
| 图表 | fl_chart |
| 本地通知 | flutter_local_notifications |
| 图片处理 | image_picker / image_cropper |

## 快速开始

### 环境要求

- Flutter SDK >= 3.0
- Dart SDK >= 3.0

### 安装与运行

```bash
# 克隆仓库
git clone https://github.com/HarrisCH-EN/home_management_app.git
cd home_management_app

# 安装依赖
flutter pub get

# 静态检查
flutter analyze

# 运行测试
flutter test

# 启动应用
flutter run
```

## 项目结构

```
lib/
├── app.dart                     # 应用路由、主题、国际化入口
├── main.dart                    # 应用启动与仓储初始化
├── core/
│   ├── config/                  # AI 配置项
│   ├── constants/               # 路由、分类、默认值等常量
│   ├── l10n/                    # 中英文文案与语言切换
│   ├── services/                # AI、图片裁切、通知等服务
│   └── theme/                   # 主题、颜色、排版、动效
├── data/
│   ├── models/                  # Item / User / Family / Shopping 等模型
│   ├── providers/               # Riverpod 状态层
│   └── repositories/            # Hive / SharedPreferences 持久化层
├── features/
│   ├── add_item/                # 手动新增、AI 导入、批量复核
│   ├── auth/                    # 登录、注册、资料补全
│   ├── explore/                 # 探索页
│   ├── family/                  # 家庭与成员
│   ├── home/                    # 首页总览
│   ├── inventory/               # 库存列表与筛选
│   ├── item_detail/             # 物品详情与行为闭环
│   ├── profile/                 # 个人中心与设置
│   ├── shopping/                # 购物清单
│   └── statistics/              # 统计分析
└── widgets/                     # 通用组件
```

## 文档

详细文档请参考 `docs/` 目录：

- [项目总览](docs/overview/project-overview.md)
- [开发进度与当前状态](docs/overview/development-status.md)
- [当前架构说明](docs/architecture/current-architecture.md)
- [功能范围说明](docs/product/feature-scope.md)
- [路线图与已知缺口](docs/overview/roadmap-and-known-gaps.md)

## 项目状态

当前项目处于 **高完成度本地原型 / Beta 前阶段**：

- ✅ 核心业务闭环已形成（导入 → 复核 → 入库 → 管理 → 提醒 → 补货 → 统计）
- ✅ 页面结构较完整，具备完整应用骨架
- ✅ 本地数据闭环已跑通
- ✅ AI 导入能力已接入
- ⚠️ 当前为本地优先架构，非云端协同产品
- ⚠️ 发布配置、安全治理、测试覆盖仍需完善

## 许可证

本项目仅供学习与个人使用。

## 联系方式

- GitHub: [HarrisCH-EN](https://github.com/HarrisCH-EN)
