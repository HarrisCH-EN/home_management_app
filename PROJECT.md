# The Heirloom Archive - 家庭库存管理应用

## 项目概述

一款基于 Flutter 的家庭库存管理应用，支持多方式录入物品（拍照识别/扫码/手动/语音）、AI 视觉识别、分类管理、过期提醒、购物清单等功能。

## 技术栈

| 层级 | 技术 |
|------|------|
| 框架 | Flutter 3.x |
| 状态管理 | Riverpod (flutter_riverpod) |
| 路由 | GoRouter |
| 本地存储 | Hive (NoSQL) |
| AI 视觉 | 智谱 GLM-4V-flash（免费） |
| HTTP | Dio |
| 图片选择 | ImagePicker |
| 图表 | fl_chart |
| 字体 | Newsreader + PlusJakartaSans + Google Fonts (Noto Serif SC / Noto Sans SC) |
| 国际化 | 自建 l10n 系统（中文/英文，默认中文） |

## 项目结构

```
lib/
├── main.dart                          # 入口，ProviderScope 初始化
├── app.dart                           # GoRouter 路由配置 + 主题
├── core/
│   ├── config/
│   │   └── api_config.dart            # 智谱 API Key 配置
│   ├── constants/
│   │   └── app_constants.dart         # 路由路径常量 + 分类/位置选项
│   ├── l10n/
│   │   └── l10n_provider.dart         # 中英文翻译系统 + 语言切换 Provider
│   ├── services/
│   │   └── glm_vision_service.dart    # 智谱 AI 视觉识别服务
│   ├── theme/
│   │   ├── app_colors.dart            # 颜色常量
│   │   ├── app_theme.dart             # Material 主题配置
│   │   └── typography.dart            # 字体配置（含中文字体 fallback）
│   └── utils/
│       └── date_utils.dart
├── data/
│   ├── models/
│   │   ├── item.dart                  # 物品数据模型（20 个字段）
│   │   ├── item_adapter.dart          # Hive 序列化适配器
│   │   ├── shopping_list_item.dart    # 购物清单项
│   │   └── shopping_list_adapter.dart
│   ├── providers/
│   │   ├── items_provider.dart        # 物品 CRUD Provider + 合并逻辑
│   │   └── app_providers.dart         # 购物清单 Provider + MockRepository
│   └── repositories/
│       ├── item_repository.dart       # Hive Box CRUD + findByName
│       ├── auth_repository.dart
│       ├── family_repository.dart
│       └── mock_repository.dart
├── features/
│   ├── home/screens/home_screen.dart          # 首页：快捷操作 + 分类筛选 + 预警
│   ├── inventory/screens/inventory_screen.dart # 物品档案：搜索 + 分类 + 列表
│   ├── add_item/screens/
│   │   ├── add_item_screen.dart               # 添加/编辑物品表单
│   │   └── batch_review_screen.dart           # 批量识别结果确认页
│   ├── item_detail/screens/item_detail_screen.dart # 物品详情
│   ├── explore/screens/explore_screen.dart    # 探索界面
│   ├── shopping/screens/shopping_screen.dart  # 购物清单
│   ├── profile/screens/profile_screen.dart    # 个人中心
│   ├── family/screens/family_screen.dart      # 家族管理
│   ├── auth/screens/login_screen.dart         # 登录
│   ├── statistics/screens/statistics_screen.dart # 统计
│   ├── barcode_scan/screens/barcode_scan_screen.dart # 扫码
│   └── voice_entry/screens/voice_entry_screen.dart   # 语音录入
├── widgets/
│   ├── bottom_nav.dart                # 底部导航栏
│   ├── nav_drawer.dart                # 侧边栏抽屉
│   └── item_card.dart                 # 物品卡片组件
```

## 数据模型

### Item（物品）— 20 个字段

| 字段 | 类型 | 说明 |
|------|------|------|
| itemId | String | UUID 主键 |
| familyId | String | 所属家庭 |
| name | String | 物品名称 |
| brand | String | 品牌 |
| category | String | 分类（Food/Dairy/Medicine/Household/Spices/Beverages/Clothing/Cosmetics/Pet） |
| quantity | int | 当前数量 |
| maxQuantity | int | 最大库存上限 |
| unit | String | 单位（jars/bottles/packs/kg/liters/tablets/units 等） |
| location | String | 存放位置（Kitchen/Pantry/Refrigerator/Freezer/Bathroom 等 10 个） |
| produceDate | DateTime? | 生产日期 |
| expireDate | DateTime? | 过期日期 |
| lowStockThreshold | int | 低库存阈值 |
| status | String | 状态（unopened/opened/in_use） |
| addedBy | String | 添加者 ID |
| ownerId | String | 所有者 |
| imageUrl | String? | 图片路径 |
| notes | String? | 备注 |
| price | double? | 单价（可为空） |
| createdAt | DateTime | 创建时间 |
| updatedAt | DateTime | 更新时间 |

### 库存逻辑

| 操作 | quantity | maxQuantity |
|------|----------|-------------|
| 首次入库 | 入库数 | 入库数 |
| 再次入库同物品 | 剩余 + 新入库数 | 剩余 + 新入库数 |
| 使用一件 | -1 | 不变 |
| 编辑物品 | 修改后值 | 修改后值 |

### 库存合并逻辑（ItemsNotifier.addItem）

```
findByName(name, category) → 存在？
├─ 是 → quantity = existing + new, maxQuantity = existing + new
└─ 否 → 新建 Item: quantity = new, maxQuantity = new
```

## 录入方式

| 方式 | 入口 | 流程 |
|------|------|------|
| 物品拍照识别 | 添加物品 → 物品拍照 | 拍摄实物 → AI 返回物品列表 → 批量确认 → 入库 |
| 订单截图识别 | 添加物品 → 订单截图 | 截图电商订单 → AI 提取商品 → 批量确认 → 入库 |
| 购物小票识别 | 添加物品 → 购物小票 | 拍摄小票 → AI 提取商品+价格 → 批量确认 → 入库 |
| 相册选择 | 添加物品 → 从相册选择 | 选择图片 → AI 识别 → 批量确认 → 入库 |
| 扫码录入 | 首页/库存 → 扫码按钮 | 扫描条码 → 匹配商品库 → 填写信息 → 入库 |
| 语音录入 | 首页 → 语音按钮 | 语音输入（mock）→ 解析 → 入库 |
| 手动填写 | 添加物品 → 填表 | 手动输入各字段 → 存入档案 |

## AI 视觉识别

### 服务配置

- API: 智谱 GLM-4V-flash（免费）
- 配置位置: `lib/core/config/api_config.dart`
- 请求格式: OpenAI 兼容（Dio POST）
- 返回格式: JSON（response_format: json_object）

### 3 种扫描模式（ScanMode）

| 模式 | 用途 | Prompt 重点 |
|------|------|------------|
| object | 实物拍照 | 识别实物，提取名称/品牌/分类/数量/单位/价格 |
| order | 订单截图 | 从电商订单提取商品列表，忽略地址/运费 |
| receipt | 购物小票 | 从收据提取商品列表，忽略小计/总计/税费 |

### 识别流程

```
拍照/选图 → 图片转 base64 → POST 智谱 API → 解析 JSON → List<RecognizedItem>
→ BatchReviewScreen 展示 → 用户编辑确认 → ItemsNotifier.addItem() ×N → Hive
```

## 界面功能清单

| 界面 | 功能 | 状态 |
|------|------|------|
| 首页 | 快捷操作、分类筛选、即将过期预警、库存不足预警、最近添加 | ✅ 完成 |
| 库存 | 搜索、分类筛选、物品列表、滑动编辑/删除、空状态 | ✅ 完成 |
| 添加物品 | 4 种录入方式、表单填写、拍照识别、编辑模式 | ✅ 完成 |
| 批量识别 | AI 识别结果列表、逐个编辑、批量入库 | ✅ 完成 |
| 物品详情 | 使用一件、加入清单、编辑、删除、价格显示 | ✅ 完成 |
| 购物清单 | 手动添加、checkbox 标记、删除、自动补充低库存 | ✅ 完成 |
| 个人中心 | 家族管理、贡献统计、导出/备份/主题/通知/语言/退出 | ✅ 完成 |
| 家族管理 | 邀请码复制、添加/移除成员、角色管理 | ✅ 完成 |
| 登录 | 手机号+验证码登录 | ✅ 完成 |
| 统计 | 月度支出、物品总数、过期浪费 | ✅ 基础完成 |
| 扫码 | 条码扫描（mock 商品库） | ✅ 基础完成 |
| 语音 | 语音录入（mock 解析） | ✅ 基础完成 |
| 探索 | 卡片堆叠浏览、筛选 | ✅ 完成 |

## 多语言

- 支持中文（默认）和英文
- 切换位置: 个人中心 → 档案工具 → 语言
- 持久化: SharedPreferences
- 字体: 标题 Newsreader + Noto Serif SC / 正文 PlusJakartaSans + Noto Sans SC

## 配置说明

### API Key 配置

编辑 `lib/core/config/api_config.dart`：

```dart
static const String glmApiKey = '你的智谱API Key';
```

获取方式：[bigmodel.cn](https://open.bigmodel.cn) 注册 → API Key 管理

### 运行

```bash
flutter pub get
flutter run
```

## 已知限制

- 语音识别为 mock（需接入语音 API）
- 扫码仅识别 5 种 mock 商品（需接商品 API）
- 统计数据部分为 mock（无支出/浪费历史数据）
- 购物清单为内存存储（未持久化到 Hive）
