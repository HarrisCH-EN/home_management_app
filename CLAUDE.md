# CLAUDE.md

## 项目定位

这是一个 **Flutter 家庭库存管理应用**，当前定位是：

- **本地优先（local-first）的高保真原型 / 可演示 Beta 前版本**
- 重点验证“**导入 → 复核 → 入库 → 管理 → 提醒 → 补货 → 统计**”闭环
- **不是**已完成服务化的云端协同产品

## 当前真实现状

请始终以代码和 `docs/` 下正式文档为准。当前项目已实现的核心能力包括：

- 本地密码登录 / 手机验证码登录 / 注册 / 资料补全
- AI 图片导入（实物、订单截图、小票、标签信息）
- 批量复核后再入库
- 库存管理、物品详情、快速消耗
- 购物清单、统计分析、家庭本地模型
- 本地通知、中英文切换、`light / dark / system` 主题模式

## 关键边界

以下内容**不要误判为当前已完成能力**：

- 真实后端认证
- 云同步 / 多端实时协作
- 服务端家庭共享
- 真实语音录入（当前仍为 mock / 占位）
- 条码扫描入库（已移除）
- 完整发布工程化（Android 包名 / 签名、Web 元信息仍需治理）

## AI 相关注意事项

代码中仍保留历史命名：

- `qwenApiKey`
- `qwenBaseUrl`
- `qwenModel`
- `QwenVisionService`

**当前 AI 视觉服务命名已经统一为千问。**  
当前真实实现是：

- DashScope OpenAI-compatible endpoint
- `qwen-vl-max`

理解 AI 能力时，请以以下文件为准：

- `lib/core/config/api_config.dart`
- `lib/core/services/qwen_vision_service.dart`

## 文档约定

优先阅读 `docs/` 下正式文档，不要把 `prototype/` 下历史文档当成现状依据：

- `README.md`
- `docs/overview/project-overview.md`
- `docs/overview/development-status.md`
- `docs/architecture/current-architecture.md`
- `docs/product/feature-scope.md`

`prototype/` 下文档主要用于历史归档与设计追溯。

## 配置与安全

- API Key 相关文件：
  - `lib/core/config/api_key.dart`
  - `lib/core/config/api_key.dart.example`
- **不要提交真实 API Key**
- 不要在文档、注释、提交信息中泄露敏感配置值

## 常用命令

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## 修改时的工作约束

1. 优先做**精准修改**，不要顺手大改无关代码
2. 优先复用现有 Provider / Repository / Service 结构
3. 不要把历史规划文档中的能力“补写”成当前事实
4. 涉及文档时，优先更新 `docs/`，保持 README 与详细文档一致
5. 完成代码或文档改动后，优先运行：
   - `flutter analyze`
   - `flutter test`

## 额外提醒

如果需要快速判断项目当前状态：

- 这是一个**已完成本地闭环原型**的项目
- 当前重点更适合放在：
  - 文档治理
  - 工程化收尾
  - 测试补强
  - 配置与命名治理
  - 后续服务化升级准备
