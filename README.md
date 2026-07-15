# The Heirloom Archive（家庭库存管理智能平台）

<<<<<<< HEAD
一个基于 **Flutter** 构建的家庭库存管理应用，聚焦“**导入 → 复核 → 入库 → 管理 → 提醒 → 补货**”的本地闭环体验。

当前版本已经具备较完整的高保真原型能力：支持本地登录与会话、AI 图片导入、批量复核、库存管理、购物清单、统计分析、家庭模型与本地通知；同时仍保留若干原型阶段边界，例如真实云同步、正式后端认证、语音录入落地与发布工程化收尾尚未完成。

---

## 一、项目定位

**The Heirloom Archive** 的目标不是做一个简单的物品列表，而是做一个适合家庭长期使用的“家庭库存中台”：
=======
## 项目概述

`The Heirloom Archive` 是一个面向家庭场景的物品智能管理应用，强调“拍照导入 + 批量复核 + 持续库存管理”这条主链路。

当前版本已经不是 Flutter 初始模板，而是一个具备完整本地业务闭环的原型产品：

- 可通过 AI 识别快速录入家庭物品
- 可维护库存、位置、单位、价格、备注、生产日期、过期日期
- 可追踪低库存和临期状态
- 可生成购物清单和基础统计
- 可通过本地通知做库存提醒

## 当前产品范围

### 已支持

- 实物拍照识别
- 相册图片识别
- 电商订单截图识别
- 购物小票识别
- 标签补充信息识别
- 批量识别结果复核与二次裁切
- 手动新增 / 编辑 / 删除物品
- 快速消耗与入库合并
- 家庭成员本地模型
- 购物清单
- 月度统计与分类占比
- 本地临期 / 低库存通知
- 中英文切换

### 已移除

- 条形码扫码录入

### 仍为本地或 mock 的部分

- 认证是本地会话模型，不是真实后端
- 家庭协同是本地数据模型，不是真实多端同步
- 语音录入仍为 mock
- 统计不是严格财务账本，只是基于本地库存快照和价格推导
>>>>>>> e9c6c10327aba5504810ef8a85f428a121e2300d

- 帮助用户记录食品、药品、日用品等家庭物品
- 通过 AI 降低录入成本
- 通过批量复核保证入库质量
- 通过低库存与临期提醒减少浪费与断货
- 通过购物清单与统计视图形成后续管理闭环

<<<<<<< HEAD
当前实现是 **本地优先（local-first）原型架构**，更适合：

- 产品原型演示
- 功能验证与交互打磨
- 单设备或轻量本地使用
- 后续服务化改造前的业务闭环验证

---

## 二、当前已实现能力

### 1. 认证与本地会话
- 本地密码登录
- 手机验证码登录/注册
- 首次登录资料补全
- 本地 session 恢复

### 2. AI 导入与录入
- 实物拍照识别
- 电商订单截图识别
- 小票识别
- 标签/日期信息识别
- 手动新增物品
- AI 识别结果批量复核后再入库

### 3. 库存管理
- 库存列表
- 搜索与分类筛选
- 物品详情
- 编辑/删除
- 快速消耗
- 同名同品牌同分类自动合并入库
- 出入库事务记录

### 4. 提醒与补货
- 低库存提醒
- 临期提醒
- 一键加入购物清单
- 本地通知点击跳转详情

### 5. 其他业务模块
- 首页总览
- 购物清单
- 统计分析
- 家庭模型与成员管理（本地）
- 中英文切换
- Light / Dark / System 主题模式

---

## 三、当前不包含 / 尚未正式完成

以下内容**不要视为当前已完成能力**：

- 真实云端账号体系
- 多端实时同步 / 云协同
- 服务端家庭组织与共享
- 真实语音录入链路（当前仍为 mock / 占位）
- 条码扫描入库（已移除）
- Android 正式发布配置收尾
- Web 对外发布元信息完善
- 高覆盖率自动化测试体系

---

## 四、技术栈

| 领域 | 技术 / 方案 |
|---|---|
| UI 框架 | Flutter 3.x |
| 状态管理 | Riverpod |
| 路由 | GoRouter |
| 本地数据 | Hive |
| 本地配置 / 会话 | SharedPreferences |
| 网络请求 | Dio |
| 图表 | fl_chart |
| 本地通知 | flutter_local_notifications |
| 图片处理 | image_picker / image_cropper / image |
| AI 接入 | DashScope OpenAI-compatible endpoint / Qwen VL |
| 国际化 | flutter_localizations + 自定义 l10n provider |

项目描述来源：`pubspec.yaml`

---

## 五、AI 能力现状

当前代码中的 AI 识别服务实际接入：

- Endpoint：`https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions`
- Model：`qwen-vl-max`

需要特别说明：

- 代码和部分旧文档中仍保留 `glm*` / `GlmVisionService` 命名
- 这些命名属于**历史遗留**，不代表当前仍在使用 GLM
- 理解当前实现时，应以 `lib/core/config/api_config.dart` 与 `lib/core/services/glm_vision_service.dart` 为准

---

## 六、项目状态判断

基于当前代码、现有测试与近期提交记录，本项目可判断为：

> **高完成度本地原型 / 可演示 Beta 前阶段**

### 主要依据
- 已具备登录、导入、复核、入库、库存、通知、购物、统计、家庭等完整页面和主业务链路
- 应用初始化、路由、Provider、Repository 分层已经成型
- UI 主题、国际化、通知跳转等产品化细节已接入
- 近期提交记录显示项目经历了“前端粗版 → 功能补齐 → AI 优化 → 交互优化 → 阶段一完成”的连续演进

### 当前仍需治理的工程化问题
- Android `applicationId` 仍为 `com.example.home_management_app`
- release 构建仍使用 debug signing
- Web `manifest.json` 仍保留默认描述
- 自动化测试覆盖有限
- API key 管理与命名治理仍需后续处理

---

## 七、快速启动

### 1. 安装依赖

```bash
flutter pub get
```

### 2. 静态检查

```bash
flutter analyze
```

### 3. 运行测试

```bash
flutter test
```

### 4. 启动应用

```bash
flutter run
```

---

## 八、目录结构
=======
| 层级 | 技术 |
|------|------|
| 框架 | Flutter 3.x |
| 状态管理 | Riverpod |
| 路由 | GoRouter |
| 本地数据库 | Hive |
| 本地轻量配置 | SharedPreferences |
| 网络请求 | Dio |
| AI 视觉识别 | Qwen VL |
| 图片输入 | image_picker |
| 图片裁切 | image_cropper |
| 图表 | fl_chart |
| 本地通知 | flutter_local_notifications |

## AI 识别现状

### 当前模型

项目当前已经转向千问视觉模型，不再使用旧文档中的 GLM 方案。

实际配置位于 [api_config.dart](/E:/Android_APP/home_management_app/lib/core/config/api_config.dart:1)：

- 接口地址：`https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions`
- 模型：`qwen-vl-max`
- 鉴权字段：`Bearer <apiKey>`

### 代码中的历史命名

虽然当前实际接入的是千问模型，但以下命名仍是历史遗留：

- `ApiConfig.glmApiKey`
- `ApiConfig.glmBaseUrl`
- `ApiConfig.glmModel`
- `GlmVisionService`

这些命名目前不影响功能，但文档需要以“千问模型”作为真实描述。

### 支持的识别模式

`ScanMode` 当前仅用于以下 4 种视觉识别场景：

| 模式 | 用途 |
|------|------|
| `object` | 实物拍照识别 |
| `order` | 电商订单截图识别 |
| `receipt` | 购物小票识别 |
| `label` | 标签补充信息识别 |

### 识别链路

1. 用户选择图片来源
2. 图片转 base64
3. 通过 DashScope OpenAI-compatible 接口调用千问视觉模型
4. 返回结构化 JSON
5. 进入批量复核页修正分类、数量、单位、位置和裁切结果
6. 调用 `ItemsNotifier.addItem()` / `addItems()` 正式入库

核心实现文件：

- [glm_vision_service.dart](/E:/Android_APP/home_management_app/lib/core/services/glm_vision_service.dart:1)
- [batch_review_screen.dart](/E:/Android_APP/home_management_app/lib/features/add_item/screens/batch_review_screen.dart:1)
- [items_provider.dart](/E:/Android_APP/home_management_app/lib/data/providers/items_provider.dart:1)

## 当前架构

### 入口与应用壳

- [main.dart](/E:/Android_APP/home_management_app/lib/main.dart:1)
- [app.dart](/E:/Android_APP/home_management_app/lib/app.dart:1)

启动时会初始化：

- `ItemRepository`
- `TransactionRepository`
- `AuthRepository`
- `FamilyRepository`
- `ShoppingRepository`
- `ImportPreferencesRepository`
- `NotificationService`

随后通过 `ProviderScope` 注入仓储实例，并交给 `GoRouter` 管理页面跳转。

### 核心目录
>>>>>>> e9c6c10327aba5504810ef8a85f428a121e2300d

```text
lib/
  app.dart                     # 应用路由、主题、国际化入口
  main.dart                    # 应用启动与仓储初始化
  core/
<<<<<<< HEAD
    config/                    # AI / 配置项
    constants/                 # 路由、分类、默认值等常量
    l10n/                      # 中英文文案与语言切换
    services/                  # AI、图片裁切、通知等服务
    theme/                     # 主题、颜色、排版、动效
  data/
    models/                    # Item / User / Family / Shopping 等模型
    providers/                 # Riverpod 状态层
    repositories/              # Hive / SharedPreferences 持久化层
=======
    config/
      api_config.dart
    constants/
      app_constants.dart
    l10n/
      l10n_provider.dart
    services/
      glm_vision_service.dart
      image_crop_service.dart
      notification_service.dart
    theme/
      app_theme.dart
      colors.dart
      motion.dart
      typography.dart
  data/
    models/
      item.dart
      item_adapter.dart
      item_transaction.dart
      shopping_list_item.dart
      family.dart
      user.dart
    providers/
      app_providers.dart
      auth_providers.dart
      items_provider.dart
      session_providers.dart
      statistics_provider.dart
    repositories/
      auth_repository.dart
      family_repository.dart
      import_preferences_repository.dart
      item_repository.dart
      shopping_repository.dart
      transaction_repository.dart
>>>>>>> e9c6c10327aba5504810ef8a85f428a121e2300d
  features/
    add_item/                  # 手动新增、AI 导入、批量复核
    auth/                      # 登录、注册、资料补全
    explore/                   # 探索页
    family/                    # 家庭与成员
    home/                      # 首页总览
    inventory/                 # 库存列表与筛选
    item_detail/               # 物品详情与行为闭环
    profile/                   # 个人中心与设置
    shopping/                  # 购物清单
    statistics/                # 统计分析
  widgets/                     # 通用组件

docs/                          # 正式项目文档目录
prototype/                     # 历史原型与探索稿（已归档说明）
```

<<<<<<< HEAD
---

## 九、文档导航

为便于后续接手与维护，项目文档已统一收敛到 `docs/`：

### 概览
- [项目总览](docs/overview/project-overview.md)
- [开发进度与当前状态](docs/overview/development-status.md)
- [路线图与已知缺口](docs/overview/roadmap-and-known-gaps.md)

### 架构
- [当前架构说明](docs/architecture/current-architecture.md)
- [AI 导入链路](docs/architecture/ai-import-flow.md)
- [数据模型与本地存储](docs/architecture/data-model-and-storage.md)

### 产品与限制
- [功能范围说明](docs/product/feature-scope.md)
- [平台支持与限制](docs/product/supported-platforms-and-limitations.md)

### 开发与质量
- [本地开发说明](docs/contributing/local-development.md)
- [测试与质量现状](docs/contributing/testing-and-quality.md)

### 历史归档
- [历史架构文档归档](docs/archive/prototype-architecture-history.md)
- [历史设计探索归档](docs/archive/prototype-design-history.md)

---

## 十、重要说明

1. **请优先以 `docs/` 下文档理解项目现状**。  
2. `prototype/` 下文档主要用于保留历史探索痕迹，不应直接作为当前实现依据。  
3. 如需判断“代码真实做到了什么”，请以以下文件为准：
   - `pubspec.yaml`
   - `lib/main.dart`
   - `lib/app.dart`
   - `lib/core/config/api_config.dart`
   - `android/app/build.gradle.kts`
   - `web/manifest.json`
   - `test/widget_test.dart`

---

## 十一、当前仓库适合的使用方式

如果你是：

- **新接手开发者**：建议先读 README → `docs/overview` → `docs/architecture`
- **产品/项目负责人**：重点看 `docs/overview/development-status.md`
- **准备继续开发的人**：重点看 `docs/overview/roadmap-and-known-gaps.md` 与 `docs/contributing/local-development.md`
- **想追溯历史设计的人**：看 `docs/archive/`
=======
## 数据层说明

### Item 模型

核心模型位于 [item.dart](/E:/Android_APP/home_management_app/lib/data/models/item.dart:1)，包含以下主字段：

- `itemId`
- `familyId`
- `name`
- `brand`
- `category`
- `quantity`
- `maxQuantity`
- `unit`
- `location`
- `produceDate`
- `expireDate`
- `lowStockThreshold`
- `status`
- `addedBy`
- `ownerId`
- `imageUrl`
- `notes`
- `price`
- `barcode`
- `createdAt`
- `updatedAt`

说明：
虽然扫码录入功能已移除，但 `barcode` 字段仍保留在数据模型中，暂未作为产品功能入口使用。

### 仓储分层

| 仓储 | 作用 |
|------|------|
| `ItemRepository` | Hive 中的库存 CRUD |
| `TransactionRepository` | 出入库事务记录 |
| `AuthRepository` | 本地认证与会话恢复 |
| `FamilyRepository` | 家庭信息与成员管理 |
| `ShoppingRepository` | 购物清单持久化 |
| `ImportPreferencesRepository` | 导入偏好与位置预设 |

### Provider 分层

| Provider | 作用 |
|------|------|
| `items_provider.dart` | 库存查询、增删改、批量入库、快速消耗 |
| `auth_providers.dart` | 登录状态、认证流程 |
| `session_providers.dart` | 当前用户、当前家庭、成员映射 |
| `statistics_provider.dart` | 统计聚合结果 |
| `app_providers.dart` | 购物清单与导入偏好 |

## 库存业务规则

### 合并入库

`ItemsNotifier.addItem()` 会按以下规则尝试合并库存：

- 同名
- 同品牌
- 同分类

如果命中已有物品：

- `quantity += incoming.quantity`
- `maxQuantity` 取更合理的上限值
- 日期、位置、图片、价格、备注按新值优先策略更新

如果未命中：

- 创建新物品
- 按表单或数量推导 `maxQuantity`

### 快速消耗

`consumeItem()` 会：

- 校验库存是否足够
- 扣减数量
- 写入一条 `stockOut` 事务
- 重新触发相关 Provider 刷新

### 通知

[notification_service.dart](/E:/Android_APP/home_management_app/lib/core/services/notification_service.dart:1) 负责：

- 临期提醒
- 低库存提醒
- 设置变更后的统一重排

## 页面结构

### 已启用页面

| 页面 | 文件 |
|------|------|
| 登录 | [login_screen.dart](/E:/Android_APP/home_management_app/lib/features/auth/screens/login_screen.dart:1) |
| 首页 | [home_screen.dart](/E:/Android_APP/home_management_app/lib/features/home/screens/home_screen.dart:1) |
| 搜索 | [home_search_screen.dart](/E:/Android_APP/home_management_app/lib/features/home/screens/home_search_screen.dart:1) |
| 库存列表 | [inventory_screen.dart](/E:/Android_APP/home_management_app/lib/features/inventory/screens/inventory_screen.dart:1) |
| 新增 / 编辑物品 | [add_item_screen.dart](/E:/Android_APP/home_management_app/lib/features/add_item/screens/add_item_screen.dart:1) |
| 批量复核 | [batch_review_screen.dart](/E:/Android_APP/home_management_app/lib/features/add_item/screens/batch_review_screen.dart:1) |
| 物品详情 | [item_detail_screen.dart](/E:/Android_APP/home_management_app/lib/features/item_detail/screens/item_detail_screen.dart:1) |
| 探索 | [explore_screen.dart](/E:/Android_APP/home_management_app/lib/features/explore/screens/explore_screen.dart:1) |
| 购物清单 | [shopping_screen.dart](/E:/Android_APP/home_management_app/lib/features/shopping/screens/shopping_screen.dart:1) |
| 个人中心 | [profile_screen.dart](/E:/Android_APP/home_management_app/lib/features/profile/screens/profile_screen.dart:1) |
| 家庭管理 | [family_screen.dart](/E:/Android_APP/home_management_app/lib/features/family/screens/family_screen.dart:1) |
| 统计 | [statistics_screen.dart](/E:/Android_APP/home_management_app/lib/features/statistics/screens/statistics_screen.dart:1) |

### 已删除页面

| 页面 | 状态 |
|------|------|
| 条形码扫码录入 | 已删除 |

## 录入方式

当前仍保留的录入方式如下：

| 方式 | 说明 |
|------|------|
| 手动录入 | 直接填写表单 |
| 实物拍照识别 | 拍照后由 AI 识别物品 |
| 相册识别 | 从相册选图后识别 |
| 订单截图识别 | 从电商订单截图提取商品 |
| 小票识别 | 从购物小票提取商品与价格 |
| 标签补充信息 | 识别生产日期、过期日期、产地、备注 |

## 多语言

- 支持中文和英文
- 默认语言为中文
- 语言状态通过 `SharedPreferences` 持久化
- 本地化入口：[l10n_provider.dart](/E:/Android_APP/home_management_app/lib/core/l10n/l10n_provider.dart:1)

## 运行方式

```bash
flutter pub get
flutter run
```

## 当前限制

- 语音录入仍未接真实语音识别服务
- 认证与家庭体系目前仍是本地实现
- 统计结果更偏运营洞察，不是严格财务账
- `api_config.dart` 中仍是硬编码配置方式，后续应迁移到更安全的注入方案
>>>>>>> e9c6c10327aba5504810ef8a85f428a121e2300d
