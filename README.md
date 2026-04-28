# The Heirloom Archive

家庭物品智能管理应用，基于 Flutter 构建，核心目标是让家庭库存录入、归档、消耗追踪、临期提醒和补货决策更顺滑。

## 当前能力

- AI 导入：支持实物拍照识别、相册图片识别、电商订单截图识别、购物小票识别
- 批量复核：AI 识别结果可逐条修正分类、数量、单位、位置和裁切图
- 库存管理：支持新增、编辑、删除、快速消耗、自动合并同类库存
- 到期与库存提醒：支持临期提醒、低库存提醒、本地通知重排
- 家庭视角：支持本地家庭成员、角色、邀请关系模型
- 统计视图：基于本地库存和价格信息计算月度支出、浪费金额、分类占比等指标

## 当前不包含

- 不再提供条形码扫码录入功能
- 语音录入仍为 mock 流程
- 认证、家庭、购物清单目前仍以本地存储为主，不是真实云端多端同步

## 技术栈

- Flutter 3.x
- Riverpod
- GoRouter
- Hive
- SharedPreferences
- Dio
- Qwen VL

## AI 识别说明

项目当前已从旧的 GLM 方案迁移到千问视觉模型，实际调用配置位于 [api_config.dart](/E:/Android_APP/home_management_app/lib/core/config/api_config.dart:1)：

- 接口：DashScope OpenAI-compatible endpoint
- 模型：`qwen-vl-max`
- 服务实现：[glm_vision_service.dart](/E:/Android_APP/home_management_app/lib/core/services/glm_vision_service.dart:1)

说明：
代码中的 `glmApiKey`、`GlmVisionService` 命名仍是历史遗留，但当前实际接入的已是千问模型。

## 运行

```bash
flutter pub get
flutter run
```

## 主要目录

```text
lib/
  app.dart
  main.dart
  core/
    config/
    constants/
    l10n/
    services/
    theme/
  data/
    models/
    providers/
    repositories/
  features/
    add_item/
    auth/
    explore/
    family/
    home/
    inventory/
    item_detail/
    profile/
    shopping/
    statistics/
  widgets/
```

## 文档

- 详细项目说明见 [PROJECT.md](/E:/Android_APP/home_management_app/PROJECT.md:1)
