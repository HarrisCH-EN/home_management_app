# 当前架构说明

[返回 README](../../README.md)

## 一、架构定位

当前项目采用的是一个 **Flutter 本地优先（local-first）单仓应用架构**，目标是以较低成本先验证业务闭环和交互体验，而不是一开始就构建复杂的云端系统。

其核心特征是：

- 前端 UI、业务状态、路由都在 Flutter 客户端内完成
- 核心业务数据主要保存在本地
- 通过 Repository 封装持久化访问
- 通过 Riverpod 管理状态与依赖注入
- 通过 GoRouter 管理页面跳转
- 通过本地通知与本地会话补齐原型完整度

---

## 二、整体分层

可以把当前项目理解为四层：

### 1. App 入口层
负责应用启动、仓储初始化、全局依赖注入、MaterialApp 配置。

关键文件：
- `lib/main.dart`
- `lib/app.dart`

### 2. Core 基础能力层
负责承载全局共享能力：
- 配置
- 常量
- 国际化
- AI 服务
- 图片裁切
- 通知服务
- 主题体系

关键目录：
- `lib/core/config`
- `lib/core/constants`
- `lib/core/l10n`
- `lib/core/services`
- `lib/core/theme`

### 3. Data 数据层
负责模型、状态、仓储：
- models：领域模型
- providers：Riverpod 状态与依赖
- repositories：持久化访问与本地数据封装

关键目录：
- `lib/data/models`
- `lib/data/providers`
- `lib/data/repositories`

### 4. Features 页面与业务层
按业务能力拆分功能目录，每个 feature 内主要承载 screen 级页面实现。

关键目录：
- `lib/features/auth`
- `lib/features/home`
- `lib/features/inventory`
- `lib/features/add_item`
- `lib/features/item_detail`
- `lib/features/shopping`
- `lib/features/statistics`
- `lib/features/family`
- `lib/features/profile`
- `lib/features/explore`

---

## 三、启动流程

`lib/main.dart` 是应用实际启动入口，主要流程如下：

1. `WidgetsFlutterBinding.ensureInitialized()`
2. 初始化本地仓储：
   - `ItemRepository`
   - `TransactionRepository`
   - `AuthRepository`
   - `FamilyRepository`
   - `ShoppingRepository`
   - `ImportPreferencesRepository`
3. 初始化 `NotificationService`
4. 如果通知已启用，则基于现有库存执行 `rescheduleAll`
5. 使用 `ProviderScope` 注入 repositories
6. 启动 `App()`

这个结构说明：
- 项目把本地存储与通知恢复视为启动时的核心工作
- 当前数据闭环是围绕本地仓储构建的

---

## 四、路由结构

`lib/app.dart` 中通过 `GoRouter` 统一管理路由。

### 核心路由
- `/login`
- `/`（首页）
- `/inventory`
- `/explore`
- `/shopping`
- `/profile`
- `/search`
- `/item/:itemId`
- `/add-item`
- `/edit-item/:itemId`
- `/batch-review`
- `/statistics`
- `/storage-presets`
- `/family`

### 壳层路由
首页、库存、探索、购物、个人中心通过 `ShellRoute` 共享底部导航。

### 路由守卫逻辑
路由会根据以下状态进行重定向：
- 是否已登录
- 是否仍需资料补全
- auth state 是否加载中或出错

因此当前应用并不是“任意页面自由跳转”的 demo，而是带有基础会话状态控制的应用。

---

## 五、状态管理方式

项目使用 **Riverpod** 作为状态管理与依赖注入工具。

### Riverpod 主要承担两类职责

#### 1. Repository 注入
在 `main.dart` 中初始化实例后，通过 provider override 注入：
- item repository
- transaction repository
- auth repository
- family repository
- shopping repository
- import preferences repository

#### 2. 业务状态组织
在 `lib/data/providers/` 中承载主要状态逻辑，例如：
- 认证状态
- 当前用户与 session 状态
- 物品列表状态
- 统计聚合状态
- 应用层 provider 组合

当前这种结构适合本地优先原型：
- 依赖关系清晰
- 页面不直接操作底层存储
- 后续如果要替换为远端 API，也有一定演进空间

---

## 六、持久化职责划分

### Hive
适合结构化、量较大、需要列表查询的数据。

当前主要用于：
- `ItemRepository`：库存物品数据
- `TransactionRepository`：出入库事务记录

### SharedPreferences
适合轻量配置、本地会话、小规模 JSON 数据。

当前主要用于：
- `AuthRepository`：登录态、本地用户模型、验证码状态
- `FamilyRepository`：家庭与成员本地模型
- `ShoppingRepository`：购物清单
- `ImportPreferencesRepository`：导入偏好
- `NotificationService`：通知设置

这说明当前架构做了一个很务实的选择：

> 用 Hive 管复杂数据，用 SharedPreferences 管轻量状态与原型级业务模型。

---

## 七、AI 能力在架构中的位置

AI 服务位于：
- `lib/core/services/glm_vision_service.dart`

它承担的是：
- 图片读取与编码
- 构造多模态请求
- 接收模型响应
- 解析结构化识别结果
- 规范化名称、数量、单位、分类、价格与裁切框
- 支持多种扫描模式：`object`、`order`、`receipt`、`label`

需要注意：
- 类名和字段名仍然保留 `glm*` 历史命名
- 实际接入已是 DashScope / Qwen VL，而不是旧 GLM

详见：[AI 导入链路](ai-import-flow.md)

---

## 八、通知能力在架构中的位置

通知服务位于：
- `lib/core/services/notification_service.dart`

其主要职责：
- 初始化本地通知插件
- 从 SharedPreferences 读取通知设置
- 按物品状态调度临期提醒与低库存提醒
- 点击通知后通过 `onTapCallback` 回调跳转到物品详情页

这说明通知不是孤立功能，而是库存状态管理闭环的一部分。

---

## 九、主题与国际化

### 主题
项目在 `lib/core/theme/` 下组织了：
- 颜色
- 排版
- 动效
- 亮暗主题

并在 `app.dart` 中通过：
- `theme`
- `darkTheme`
- `themeModeProvider`
接入 MaterialApp。

### 国际化
项目在 `lib/core/l10n/l10n_provider.dart` 中维护语言状态和文本访问入口，当前支持：
- 中文（zh-CN）
- 英文（en）

---

## 十、当前架构的优点

### 1. 可读性较强
- 层次清晰
- 目录结构直观
- Feature 颗粒度合适

### 2. 非常适合原型快速迭代
- 本地优先
- 不依赖后端联调
- AI 接入已经能支撑核心体验验证

### 3. 已为后续扩展预留基础
- Provider / Repository 分层有利于后续替换持久化实现
- 路由结构已成型
- 通知、主题、国际化已接入

---

## 十一、当前架构的限制

### 1. 缺少真实后端边界
目前没有明确的远端 API 层、同步层、鉴权刷新层。

### 2. 家庭与协作仍是本地模型
如果未来要支持真实多人协作，需要重构数据同步与权限边界。

### 3. SharedPreferences 承担了部分原型业务模型职责
这在原型阶段很高效，但在长期演进中可能需要逐步抽离。

### 4. 命名存在历史遗留
例如 `GlmVisionService` 已不再准确表达当前实现。

---

## 十二、适合后续如何演进

如果未来继续推进，本架构比较自然的演进方向是：

1. 保留 Flutter + Riverpod + GoRouter 主体结构
2. 把本地原型型 repository 逐步替换为“本地缓存 + 远端同步”的组合仓储
3. 把认证、家庭、购物等本地模型逐步服务化
4. 把 AI 配置、密钥与错误治理从原型模式升级为更安全的工程模式

---

## 十三、相关文档

- [AI 导入链路](ai-import-flow.md)
- [数据模型与本地存储](data-model-and-storage.md)
- [功能范围说明](../product/feature-scope.md)
