# The Heirloom Archive（家庭库存管理智能平台）

一个基于 **Flutter** 构建的家庭库存管理应用，聚焦“**导入 → 复核 → 入库 → 管理 → 提醒 → 补货**”的本地闭环体验。

当前版本已经具备较完整的高保真原型能力：支持本地登录与会话、AI 图片导入、批量复核、库存管理、购物清单、统计分析、家庭模型与本地通知；同时仍保留若干原型阶段边界，例如真实云同步、正式后端认证、语音录入落地与发布工程化收尾尚未完成。

---

## 一、项目定位

**The Heirloom Archive** 的目标不是做一个简单的物品列表，而是做一个适合家庭长期使用的“家庭库存中台”：

- 帮助用户记录食品、药品、日用品等家庭物品
- 通过 AI 降低录入成本
- 通过批量复核保证入库质量
- 通过低库存与临期提醒减少浪费与断货
- 通过购物清单与统计视图形成后续管理闭环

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

```text
lib/
  app.dart                     # 应用路由、主题、国际化入口
  main.dart                    # 应用启动与仓储初始化
  core/
    config/                    # AI / 配置项
    constants/                 # 路由、分类、默认值等常量
    l10n/                      # 中英文文案与语言切换
    services/                  # AI、图片裁切、通知等服务
    theme/                     # 主题、颜色、排版、动效
  data/
    models/                    # Item / User / Family / Shopping 等模型
    providers/                 # Riverpod 状态层
    repositories/              # Hive / SharedPreferences 持久化层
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
