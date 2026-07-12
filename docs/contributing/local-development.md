# 本地开发说明

[返回 README](../../README.md)

## 一、适用范围

本文件面向：
- 重新接手该项目的开发者
- 需要本地运行与调试该项目的维护者
- 需要理解项目运行依赖与基础约定的协作者

---

## 二、项目基础

- 项目类型：Flutter 应用
- 核心技术栈：Flutter + Riverpod + GoRouter + Hive + SharedPreferences
- 当前定位：本地优先高保真原型

---

## 三、常用命令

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

如需针对特定设备运行，可结合 Flutter 常规参数使用。

---

## 四、启动时会初始化什么

应用启动入口是 `lib/main.dart`，启动时会初始化以下核心依赖：

- `ItemRepository`
- `TransactionRepository`
- `AuthRepository`
- `FamilyRepository`
- `ShoppingRepository`
- `ImportPreferencesRepository`
- `NotificationService`

其中：
- 仓储负责本地数据持久化
- 通知服务会根据库存与通知设置恢复提醒安排

这意味着：

> 本项目的“启动成功”不仅仅是页面打开，还包括本地数据与通知能力能够正常初始化。

---

## 五、本地数据说明

### Hive
用于保存：
- 物品库存数据
- 库存事务记录

### SharedPreferences
用于保存：
- 登录态与本地用户
- 家庭本地模型
- 购物清单
- 导入偏好
- 通知设置

如果你在调试过程中需要重置原型数据，通常应优先从本地数据清理角度考虑，而不是误以为存在远端状态残留。

---

## 六、AI 配置说明

当前 AI 能力依赖本地配置文件与代码配置：
- `lib/core/config/api_config.dart`
- 被引用的 `api_key.dart`

### 需要注意
1. 当前 AI 接入实际为 DashScope / Qwen VL。
2. 代码中的 `glm*` 命名属于历史遗留，不代表当前仍使用 GLM。
3. 文档或提交中不要复制敏感配置值。

如果后续继续治理配置方式，建议把它作为单独任务，而不是在日常文档修改中顺手混改。

---

## 七、调试时建议优先关注的路径

### 入口与导航
- `lib/main.dart`
- `lib/app.dart`

### AI 与导入
- `lib/core/services/glm_vision_service.dart`
- `lib/features/add_item/`

### 库存与详情
- `lib/data/repositories/item_repository.dart`
- `lib/features/inventory/`
- `lib/features/item_detail/`

### 登录与家庭
- `lib/data/repositories/auth_repository.dart`
- `lib/data/repositories/family_repository.dart`
- `lib/features/auth/`
- `lib/features/family/`

### 通知
- `lib/core/services/notification_service.dart`

---

## 八、当前开发时应有的预期

在本地开发这个项目时，建议带着以下正确预期：

### 1. 这是本地优先原型
所以很多能力是本地闭环，而不是联调真实后端。

### 2. 并非所有“看起来像产品方向”的入口都已完全落地
例如语音、云备份等能力应谨慎理解。

### 3. 历史文档与当前代码并不总是一致
理解当前实现时，应优先看 `docs/` 和代码。

### 4. 若要继续工程化推进，建议先补齐测试与配置治理
而不是直接扩大业务范围。

---

## 九、接手建议

如果你是很久没碰这个项目后重新回来，建议阅读顺序如下：

1. `README.md`
2. `docs/overview/project-overview.md`
3. `docs/overview/development-status.md`
4. `docs/architecture/current-architecture.md`
5. `docs/architecture/ai-import-flow.md`
6. `docs/product/feature-scope.md`

这样可以在较短时间内恢复项目全貌、当前状态与真实边界。
