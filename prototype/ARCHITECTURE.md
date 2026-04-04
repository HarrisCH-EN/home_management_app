# 家庭库存管理 App — 完整架构文档（合并版）

> 版本：v3.1
> 日期：2026-04-04
> 平台：Android + iOS（Flutter 跨平台）
> 后端：阿里云 Serverless（函数计算 + 表格存储 + 对象存储 OSS）
> AI：MiniMax（国内厂商）

---

## 一、项目概述

### 1.1 项目定位

本 App 不仅仅是"库存管理工具"，而是一个 **基于物品数据的智能生活平台**。

底层是完整的库存管理系统（扫码入库、过期追踪、库存预警），上层是可插拔的 **智能推荐插件**，基于库存数据 + AI 推荐 + 第三方 API，为用户提供生活场景化服务。

### 1.2 目标用户

家庭用户，尤其是有多个成员需要共同管理家中物品的家庭（药品、食品、日用品等）。

### 1.3 核心价值

- **防浪费**：追踪保质期，避免食品/药品过期浪费
- **防缺货**：追踪使用消耗，及时提醒补货，避免临时缺货
- **协同管理**：家庭成员共享库存信息，谁买的谁负责录入
- **智能推荐**：基于库存数据 + AI，提供食谱、穿搭、护肤等场景化服务

### 1.4 三层架构

```
┌─────────────────────────────────────────────────┐
│           Extension Layer（插件层）               │
│  ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐ ┌──────┐  │
│  │ 穿搭  │ │ 食谱  │ │ 护肤  │ │ 化妆  │ │ 更多  │  │
│  └──┬───┘ └──┬───┘ └──┬───┘ └──┬───┘ └──┬───┘  │
├─────┼────────┼────────┼────────┼────────┼───────┤
│     └────────┴────────┴────────┴────────┘       │
│              Extension Registry                 │
│           （插件注册 / 查询 / 调度中心）            │
├─────────────────────────────────────────────────┤
│              Core Services（核心服务）             │
│  ┌──────────┐ ┌──────────┐ ┌──────────────────┐ │
│  │ Inventory │ │  AI Engine│ │  API Gateway     │ │
│  │ Query API │ │(MiniMax)  │ │ (天气/食谱/成分) │ │
│  └──────────┘ └──────────┘ └──────────────────┘ │
├─────────────────────────────────────────────────┤
│         Data Layer（数据层 - 富属性模型）          │
│  Items + Attributes + Tags + Relationships      │
└─────────────────────────────────────────────────┘
```

---

## 二、功能需求

### 2.1 用户与家庭管理

- 手机号 + 验证码注册登录
- 邮箱 + 密码登录（可选）
- 微信/支付宝第三方登录（可选）
- 家庭群组创建与邀请码加入
- 角色区分：管理员（管理成员/删除物品）/ 普通成员（查看/添加）
- 物品归属追踪（显示添加人）

### 2.2 四种数据入库方式

#### 2.2.1 扫码识别（条形码）

- 调用摄像头扫描商品条形码（EAN-13 / UPC-A）
- 识别数据：品牌名称、产品名称、参考价格、建议保质期
- 数据源：阿里云商品条形码识别 API
- 适用场景：包装完整、有条形码的商品

#### 2.2.2 物体识别（拍照 AI）

- 拍照上传商品照片
- AI（MiniMax 多模态模型）识别物体类别、品牌、型号
- 自动填充物品名称、分类、品牌等信息
- 适用场景：无条形码的散装商品、水果蔬菜、自制食品

#### 2.2.3 购物网站订单截图识别

- 从淘宝/京东/拼多多等电商平台截图订单页面
- OCR + AI 自动提取：商品名称、数量、价格、品牌
- 批量导入到库存，用户逐个确认
- 适用场景：网购大量商品后批量入库

#### 2.2.4 语音录入

- 语音输入物品信息
- 示例："买了两箱牛奶放冰箱" → 自动解析：牛奶 × 2 箱，位置：冰箱
- 支持批量录入："牛奶放冰箱，酱油放厨房，纸巾放储藏室"
- 技术方案：阿里云语音识别 API + AI 自然语言解析

#### 2.2.5 兜底方案

- 以上方式均失败时，提示用户手动填写表单

### 2.3 物品管理

**必填项：** 物品名称、数量、分类、存放位置
**选填项：** 品牌、价格、生产日期、过期日期、低库存阈值、图片、状态、备注
**列表功能：** 按过期时间排序、分类/位置/添加人筛选、名称搜索
**详情页：** 显示所有信息 + 添加人 + 过期进度条 + 库存进度条 + 编辑/删除

### 2.4 库存状态进度条

- 可视化显示当前数量 / 满容量
- 颜色编码：🟢 >50% / 🟡 25%~50% / 🔴 <25%
- 物品列表卡片也显示此进度条

### 2.5 过期管理

- 过期进度条（绿色安全 → 黄色即将过期 → 红色已过期）
- 可设置提前 N 天提醒，默认 7 天
- 已过期物品自动标记，支持一键清除（清除前记录浪费金额）

### 2.6 库存预警

- 每个物品可设置低库存阈值
- 数量 ≤ 阈值时触发预警通知
- 预警物品可一键加入采购清单

### 2.7 使用状态追踪

- 定时推送询问物品使用状态（默认每周一次）
- 用户选择：满 / 半 / 少 / 空（或滑动条百分比）
- 根据历史记录计算消耗速率，预测补货时间
- 消耗曲线图展示

### 2.8 采购清单

- 低库存物品一键加入
- 手动添加/编辑/删除
- 家庭成员共享，支持多人协作
- 标记已购买后自动更新库存

### 2.9 统计报表

- 月度消耗统计（按分类 + 金额）
- 过期浪费统计（数量 + 金额）
- 家庭成员贡献（录入数量 + 消费金额）

### 2.10 离线模式

- 本地缓存物品数据
- 无网络时可查看 + 添加新物品
- 联网后自动同步，冲突处理（后修改优先）

### 2.11 数据备份

- 导出 JSON / Excel 格式
- 支持导入恢复（合并/覆盖可选）

---

## 三、插件系统

### 3.1 插件概念

插件是基于库存数据的场景化推荐模块。每个插件遵循相同结构：

| 组成部分 | 说明 |
|----------|------|
| 查什么 | 库存查询规则（queryFilter） |
| 问什么 | AI prompt 模板 |
| 用什么 | 外部 API（天气/菜谱/成分） |
| 怎么展示 | UI 组件 |

### 3.2 插件清单

**第一批（核心场景）：**

| 模块 | ID | 数据依赖 | AI 能力 | 外部 API |
|------|----|----------|---------|----------|
| 智能食谱 | recipe | 食材库存 | 菜谱推荐 + 步骤 + 营养 | 天气 + 菜谱库 |
| 每日穿搭 | outfit | 衣物库存 + 天气 | 场合搭配 + 颜色协调 | 天气 API |
| 护肤搭配 | skincare | 护肤品 | 成分分析 + 使用顺序 | 成分数据库 |

**第二批（扩展场景）：**

| 模块 | ID | 数据依赖 | AI 能力 |
|------|----|----------|---------|
| 化妆搭配 | makeup | 化妆品 | 妆容推荐 + 场合适配 |
| 用药安全 | medicine | 药品 | 相互作用检查 + 用药规划 |
| 旅行清单 | travel | 全品类 | 打包清单生成 + 天气适配 |

**第三批（高级功能）：**

| 模块 | ID | 数据依赖 | AI 能力 |
|------|----|----------|---------|
| 家庭清洁 | cleaning | 清洁用品 | 清洁排程 |
| 礼物推荐 | gift | 全品类 | 个性化推荐 + 预算匹配 |
| 健康饮食 | health | 食材 + 药品 | 营养分析 |

### 3.3 插件注册机制

每个插件通过 Manifest 声明：

```json
{
  "id": "recipe",
  "name": "智能食谱",
  "description": "根据冰箱里的食材，AI 推荐今日菜谱",
  "icon": "restaurant",
  "version": "1.0.0",
  "queryFilter": {
    "category": ["Food", "Dairy", "Meat", "Vegetable", "Seafood"],
    "exclude_expired": true
  },
  "aiConfig": {
    "systemPrompt": "你是一个经验丰富的家庭厨师...",
    "model": "claude-sonnet",
    "maxTokens": 2000
  },
  "externalAPIs": [
    {"provider": "weather", "endpoint": "/v7/weather/now"},
    {"provider": "recipe", "endpoint": "/recipes/complexSearch"}
  ],
  "renderComponent": "RecipeCard",
  "permissions": ["inventory.read", "ai.recommend"]
}
```

### 3.4 插件执行流程

```
用户点击 "食谱" 模块
    ↓
Extension Registry 查询插件配置
    ↓
Inventory Query API → 获取食材列表
    ↓
并行调用：
  ├── AI Engine → 生成推荐 prompt
  └── API Gateway → 拉取天气 + 菜谱库
    ↓
AI Engine 发送请求到 Claude API
    ↓
解析 AI 返回 → 结构化推荐结果
    ↓
渲染 RecipeCard 组件展示
```

### 3.5 AI 集成

**Model：** MiniMax（国内厂商，M2 或以上版本）
**存储：** API Key 存在后端（阿里云函数计算环境变量），前端不接触密钥
**缓存：** 推荐结果缓存 1 小时，相同数据组合不重复调用
**离线：** 离线时展示上次缓存的推荐结果

**Prompt 模板示例（食谱）：**
```
System: "你是一个经验丰富的家庭厨师，擅长根据现有食材推荐营养均衡的家常菜。"

User: "当前时间：晚上 6 点
天气：下雨，气温 15°C
家中人数：3 人
偏好：今晚想吃清淡的

冰箱里的食材：
- 鸡胸肉 x2（冷冻，3 天后过期）
- 西兰花 x1
- 豆腐 x1
- 鸡蛋 x6
- 大米 足量

请推荐 3 道今晚的菜，包含做法步骤。"
```

---

## 四、数据存储与同步

### 4.1 存储架构

数据采用 **云端 + 本地并存** 模式：

```
┌──────────────────┐          ┌──────────────────┐
│   云端（主存储）    │  ◄────► │  本地（缓存+离线）  │
│  阿里云表格存储    │  同步    │  Hive 本地数据库   │
└────────┬─────────┘          └────────┬─────────┘
         │                             │
         └───────── 对比差异 ───────────┘
                   每次打开 App
```

### 4.2 同步机制

每次用户打开 App 时，自动执行：

1. 拉取云端最新数据
2. 与本地数据逐条比对版本号（updated_at 时间戳）
3. 生成差异报告：哪些物品有变动
4. 弹出变动摘要弹框，告知用户物品变化

### 4.3 变动弹框示例

```
┌─────────────────────────────┐
│  📦 家庭物品变动通知          │
│                             │
│  自您上次打开，有以下变动：    │
│                             │
│  ✅ 高露洁牙膏    +3（妈妈添加）│
│  🥛 蒙牛纯牛奶    -1（爸爸使用）│
│  💊 布洛芬胶囊    -1（已过期清除）│
│  🆕 海天酱油     ×1（新增）    │
│                             │
│  [查看详情]        [知道了]    │
└─────────────────────────────┘
```

**变动类型：**
- `+N`：数量增加（他人添加）
- `-N`：数量减少（他人使用/消耗）
- `×1`：新增物品
- `已过期`：过期自动清除
- `已删除`：他人删除

### 4.4 冲突处理

| 场景 | 策略 |
|------|------|
| 同一物品，本地和云端都修改 | 以 updated_at 更晚的为准 |
| 离线添加新物品 | 联网后自动上传云端 |
| 离线编辑已有物品 | 联网后比对时间戳，保留更新的版本 |
| 同一物品两人都修改 | 保留云端版本，提示用户冲突 |

### 4.5 本地存储内容

| 数据 | 存储方式 |
|------|----------|
| 物品数据 | Hive 数据库（持久化） |
| 用户登录态 | SharedPreferences |
| 缓存的 AI 推荐 | Hive |
| 待同步操作 | Hive 同步队列表 |

---

## 五、数据模型

### 5.1 User 表

| 字段 | 类型 | 说明 |
|------|------|------|
| user_id | String | 用户唯一 ID |
| phone | String | 手机号 |
| email | String | 邮箱 |
| name | String | 昵称 |
| avatar | String | 头像 URL |
| family_id | String | 所属家庭 ID |
| role | String | 角色：admin / member |
| created_at | DateTime | 注册时间 |

### 5.2 Family 表

| 字段 | 类型 | 说明 |
|------|------|------|
| family_id | String | 家庭唯一 ID |
| name | String | 家庭名称 |
| invite_code | String | 邀请码 |
| created_at | DateTime | 创建时间 |
| created_by | String | 创建者 user_id |

### 5.3 Item 表

| 字段 | 类型 | 说明 |
|------|------|------|
| item_id | String | 物品唯一 ID |
| family_id | String | 所属家庭 ID |
| name | String | 物品名称 |
| brand | String | 品牌 |
| category | String | 分类 |
| quantity | Int | 当前数量 |
| max_quantity | Int | 满容量 |
| unit | String | 单位（瓶/包/个）|
| location | String | 存放位置 |
| produce_date | DateTime | 生产日期 |
| expire_date | DateTime | 过期日期 |
| low_stock_threshold | Int | 低库存阈值 |
| status | String | unopened / opened / expired |
| added_by | String | 添加人 user_id |
| **owner_id** | **String** | **归属人 user_id（`family` 表示全家，`user_xxx` 表示个人）** |
| image_url | String | 图片 URL |
| notes | String | 备注 |
| created_at | DateTime | 创建时间 |
| updated_at | DateTime | 最后更新时间 |

**归属规则：**
- 衣服、鞋、配饰、化妆品等 → 默认归属于各个家庭成员（owner_id = user_xxx）
- 食品、药品、日用品等 → 默认归属于家庭（owner_id = family）
- 录入时提供归属选项，用户可自定义
- 物品列表和详情页显示归属信息

### 5.4 ItemAttributes 表（新增 - 灵活属性）

| 字段 | 类型 | 说明 |
|------|------|------|
| attribute_id | String | 唯一 ID |
| item_id | String | 关联物品 |
| key | String | 属性名（color, material, ingredients...）|
| value | String | 属性值 |

**示例：**

| item_id | key | value |
|----------|------|-------|
| 衬衫-001 | color | 藏蓝 |
| 衬衫-001 | material | 纯棉 |
| 酱油-002 | flavor | 生抽 |
| 精华液-003 | ingredients | 烟酰胺, 玻尿酸 |
| 精华液-003 | effect | 美白, 保湿 |

### 5.5 Tags 表（新增 - 标签系统）

**Tags**
| 字段 | 类型 | 说明 |
|------|------|------|
| tag_id | String | 唯一 ID |
| name | String | 标签名 |
| color | String | 标签颜色 |
| family_id | String | 所属家庭 |

**ItemTags**（多对多）
| 字段 | 类型 | 说明 |
|------|------|------|
| item_id | String | 物品 ID |
| tag_id | String | 标签 ID |

### 5.6 UsageHistory 表

| 字段 | 类型 | 说明 |
|------|------|------|
| history_id | String | 记录唯一 ID |
| item_id | String | 关联物品 ID |
| quantity_percent | Int | 剩余量百分比 |
| recorded_by | String | 记录人 user_id |
| recorded_at | DateTime | 记录时间 |

### 5.7 ShoppingList 表

| 字段 | 类型 | 说明 |
|------|------|------|
| list_id | String | 清单项唯一 ID |
| family_id | String | 所属家庭 ID |
| item_name | String | 物品名称 |
| quantity | Int | 需要采购数量 |
| added_by | String | 添加人 user_id |
| purchased | Boolean | 是否已购买 |
| purchased_by | String | 购买人 user_id |
| created_at | DateTime | 创建时间 |

### 5.8 RecommendationHistory 表（新增 - AI 推荐历史）

| 字段 | 类型 | 说明 |
|------|------|------|
| recommendation_id | String | 唯一 ID |
| family_id | String | 所属家庭 |
| extension_id | String | 插件 ID |
| prompt | String | 发送给 AI 的 prompt |
| result | String | AI 返回内容 |
| context | String | 上下文（天气/时间等）|
| created_at | DateTime | 生成时间 |
| rating | Int | 用户评分（1-5，可选）|

---

## 六、技术栈

### 6.1 前端

| 组件 | 技术 |
|------|------|
| 框架 | Flutter (Dart) |
| 状态管理 | Riverpod |
| 路由 | go_router |
| HTTP | Dio |
| 扫码 | mobile_scanner |
| 本地存储 | Hive / SharedPreferences |
| 图表 | fl_chart |
| 图片 | cached_network_image |

### 6.2 后端

| 组件 | 技术 |
|------|------|
| 运行时 | 阿里云函数计算 |
| API 网关 | 阿里云 API Gateway |
| 数据库 | 阿里云表格存储 |
| 文件存储 | 阿里云 OSS |
| 认证 | JWT Token + Redis（验证码） |
| AI | MiniMax（M2+ 模型） |

### 6.3 外部 API

| API | 用途 |
|------|------|
| 和风天气 | 天气数据 |
| 菜谱大全 | 菜谱数据 |
| 美丽修行 | 护肤品成分 |
| 阿里云语音识别 | 语音录入 |
| 阿里云文字识别 | OCR 小票识别 |
| 阿里云商品库 | 条形码识别 |

### 6.4 项目结构

```
family_inventory_app/
├── app/                          # Flutter App
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/                 # 核心配置
│   │   │   ├── theme/            # 主题
│   │   │   ├── constants/        # 常量
│   │   │   └── utils/            # 工具类
│   │   ├── data/                 # 数据层
│   │   │   ├── models/           # 数据模型
│   │   │   ├── repositories/     # 仓库
│   │   │   └── providers/        # Riverpod providers
│   │   ├── features/             # 功能模块
│   │   │   ├── auth/             # 登录
│   │   │   ├── home/             # 首页
│   │   │   ├── inventory/        # 库存列表
│   │   │   ├── item_detail/      # 物品详情
│   │   │   ├── add_item/         # 添加/编辑
│   │   │   ├── shopping/         # 采购清单
│   │   │   ├── explore/          # 发现页（插件入口）
│   │   │   ├── profile/          # 个人/家庭
│   │   │   └── statistics/       # 统计报表
│   │   ├── extensions/           # 插件系统
│   │   │   ├── core/             # 注册中心 + 服务
│   │   │   ├── recipe/           # 食谱插件
│   │   │   ├── outfit/           # 穿搭插件
│   │   │   └── skincare/         # 护肤插件
│   │   ├── services/             # 服务层
│   │   │   ├── ai_service.dart
│   │   │   └── api_service.dart
│   │   └── widgets/              # 通用组件
│   │       ├── bottom_nav.dart
│   │       ├── item_card.dart
│   │       └── progress_bar.dart
│   └── pubspec.yaml
│
├── backend/                      # 阿里云函数计算
│   ├── functions/
│   │   ├── auth/                 # 认证
│   │   ├── inventory/            # 库存 CRUD
│   │   ├── family/               # 家庭群组
│   │   ├── ai/                   # AI 推荐
│   │   ├── extensions/           # 插件后端
│   │   └── shopping/             # 采购清单
│   └── shared/                   # 共享代码
│       ├── db.py
│       ├── auth.py
│       ├── clients.py            # MiniMax 客户端
│       └── cors.py
│
├── docs/                         # 文档
│   ├── specs/                    # 设计文档
│   ├── design/                   # 设计资源
│   └── plans/                    # 实现计划
└── README.md
```

---

## 七、前端界面

### 7.1 设计风格

**主题：** Heirloom Archive — 复古温馨风格
**色彩系统：**

| 角色 | 色值 | 名称 |
|------|------|------|
| 主色 | #442A22 | 深巧克力 |
| 背景 | #FCF9F0 | 奶油白 |
| 辅色 | #546435 | 橄榄绿 |
| 点缀 | #591D08 | 陶红 |
| 警告 | #F9A825 | 琥珀 |
| 错误 | #BF360C | 陶红（暗）|

**字体：** Newsreader（标题） + Plus Jakarta Sans（正文）

### 7.2 底部导航

```
Home | Inventory | Explore | Shopping | Profile
       库存列表     发现页     采购清单    个人中心
```

### 7.3 页面清单

| 页面 | 入口 | 功能 |
|------|------|------|
| 首页 | 底部导航 | Dashboard，统计概览 + 预警 + 最近添加 |
| 库存列表 | 底部导航 | 物品列表 + 分类筛选 + FAB 扫码 |
| 物品详情 | 点击物品 | 详情 + 进度条 + 编辑/删除 |
| 添加/编辑 | 扫码/+号/Edit | 表单填写 + 扫码 + 语音 |
| 扫码确认 | 扫码后 | 条形码识别结果确认 |
| 语音录入 | Voice | 实时语音分析 + 确认 |
| 发现页 | 底部导航 | 插件卡片入口 |
| 插件详情 | 点击插件 | AI 推荐结果展示 |
| 采购清单 | 底部导航 | 待购 + 已购归档 |
| 月度统计 | Profile | 图表 + 消耗分析 |
| 个人中心 | 底部导航 | 家庭管理 + 工具 + 统计 |
| 导航抽屉 | 菜单按钮 | 侧边栏入口 |

---

## 八、后端架构

### 8.1 函数计算模块

```
functions/
├── auth/
│   ├── login/index.py
│   ├── register/index.py
│   └── send-code/index.py
├── inventory/
│   ├── create-item/index.py
│   ├── query-items/index.py
│   ├── update-item/index.py
│   └── delete-item/index.py
├── family/
│   ├── create-family/index.py
│   ├── join-family/index.py
│   └── query-members/index.py
├── ai/
│   └── recommend/index.py
├── extensions/
│   ├── registry/index.py
│   ├── recipe/index.py
│   └── weather/index.py
└── shopping/
    ├── add-item/index.py
    ├── query-list/index.py
    └── mark-purchased/index.py
```

### 8.2 核心 API

**库存查询（供插件调用）：**
```
GET /api/inventory/query
参数: family_id, filters(category/tags/attributes), sort, limit
返回: items 列表（含属性和标签）
```

**AI 推荐：**
```
POST /api/ai/recommend
参数: extension_id, family_id, context(时间/天气/偏好)
返回: 结构化推荐结果（JSON）
```

### 8.3 数据库表

在阿里云表格存储中：

| 表名 | 用途 |
|------|------|
| User | 用户信息 |
| Family | 家庭信息 |
| Item | 物品基础信息 |
| ItemAttributes | 物品灵活属性 |
| Tags | 标签定义 |
| ItemTags | 物品-标签关联 |
| UsageHistory | 使用记录 |
| ShoppingList | 采购清单 |
| ExtensionRegistry | 插件注册信息 |
| RecommendationHistory | AI 推荐历史 |
| PromptTemplates | Prompt 模板（可热更新）|

---

## 九、开发阶段规划

### 阶段一：基础骨架（预计 1 周）

| 任务 | 说明 |
|------|------|
| 1.1 | Flutter 项目初始化 + 依赖配置 |
| 1.2 | 主题系统（Heirloom Archive 风格） |
| 1.3 | 底部导航组件 |
| 1.4 | 页面路由框架 |
| 1.5 | 数据模型定义 |

### 阶段二：核心库存功能（预计 2-3 周）

| 任务 | 说明 |
|------|------|
| 2.1 | 用户注册/登录 |
| 2.2 | 家庭群组 |
| 2.3 | 物品 CRUD |
| 2.4 | 扫码识别 |
| 2.5 | 过期进度条 + 库存进度条 |
| 2.6 | 低库存提醒 |
| 2.7 | 采购清单 |

### 阶段三：AI 架构（预计 1-2 周）

| 任务 | 说明 |
|------|------|
| 3.1 | 阿里云函数计算初始化 |
| 3.2 | Claude API 集成 |
| 3.3 | 插件注册中心 |
| 3.4 | Inventory Query API |
| 3.5 | 天气 API 代理 |

### 阶段四：插件开发（预计 2-3 周）

| 任务 | 说明 |
|------|------|
| 4.1 | Explore 发现页 |
| 4.2 | 智能食谱插件 |
| 4.3 | 每日穿搭插件 |
| 4.4 | 护肤搭配插件 |

### 阶段五：增强功能（预计 2-3 周）

| 任务 | 说明 |
|------|------|
| 5.1 | 使用状态追踪 + 消耗预测 |
| 5.2 | 语音录入 + OCR |
| 5.3 | 统计报表 |
| 5.4 | 离线模式 + 数据备份 |

---

## 十、非功能性需求

### 10.1 性能
- App 启动 < 3 秒
- 扫码响应 < 2 秒
- AI 推荐 < 5 秒
- 列表加载 < 1 秒

### 10.2 兼容性

#### 10.2.1 平台支持

| 平台 | 最低版本 | 说明 |
|------|----------|------|
| Android | 8.0+（API 26+）| 覆盖 95%+ 活跃设备 |
| iOS | 13.0+ | 覆盖 99%+ iOS 设备 |
| iPadOS | 13.0+ | 自适应布局支持 |

#### 10.2.2 测试设备矩阵

| 设备 | 用途 | 测试重点 |
|------|------|----------|
| 小米手机（如小米13） | Android 标准兼容 | MIUI/HyperOS 适配、权限弹窗、状态栏 |
| 华为手机（如 Mate 60）| 鸿蒙系统兼容 | HarmonyOS 适配、无 GMS 替代方案 |
| iPhone（如 iPhone 13）| iOS 标准兼容 | 原生渲染、手势导航、通知 |
| iPad（任意型号） | 大屏适配 | 横竖屏切换、多列布局、分屏模式 |

#### 10.2.3 兼容性策略

| 问题 | 影响 | 解决方案 |
|------|------|----------|
| 状态栏/导航栏高度 | 各厂商不同 | Flutter SafeArea 自动适配 |
| 权限弹窗样式 | 各厂商不同 | permission_handler 插件统一处理 |
| 华为无 GMS | 推送受影响 | 阿里云推送替代 Firebase |
| 底部手势导航 | 各厂商实现不同 | Flutter 框架自动处理 |
| 字体渲染差异 | 系统字体不同 | App 内嵌字体（Newsreader + Jakarta Sans） |
| 屏幕尺寸差异 | 手机/平板不同 | 响应式布局 + 逻辑像素 |
| 深色模式 | 各厂商实现不同 | Flutter 主题系统统一控制 |

#### 10.2.4 发布前测试流程

1. **开发阶段** — Chrome 模拟器 + Flutter DevTools 预览
2. **功能测试** — 4 台真机逐个测试核心功能
3. **云测试** — 阿里云移动测试平台批量跑主流机型
4. **回归测试** — 每次发版前在 4 台设备重新验证

### 10.3 安全性
- API 请求 HTTPS
- JWT Token 有效期 24 小时
- API Key 存后端，前端不接触
- 敏感操作需重新验证

### 10.4 插件系统
- 插件安装/卸载无需重启
- 插件之间数据隔离
- 插件崩溃不影响主 App
- Prompt 模板支持热更新

---

## 十一、AI 费用参考

| 模型 | 价格 | 适合场景 |
|------|------|----------|
| MiniMax M2 | ~¥1/千次 | 通用推荐（国内速度快） |
| MiniMax M1 | ~¥0.5/千次 | 简单推荐（更经济） |

一家几口人日常用，一个月约几十元。MiniMax 国内访问稳定，无需翻墙。

---

## 十二、开发约定

### 12.1 Git 提交规范

```
feat: 新功能
fix: 修复 bug
docs: 文档更新
style: 代码格式
refactor: 重构
test: 测试
chore: 构建/工具
```

### 12.2 代码审查清单

- [ ] 代码符合 Flutter 风格指南
- [ ] 所有 API 调用有错误处理
- [ ] 敏感信息不硬编码
- [ ] 组件有 loading/error 状态
- [ ] 关键业务逻辑有注释

---

> 本文档为项目完整架构文档，合并自功能需求、插件架构设计、实现计划三份文档。
> 后续迭代根据用户反馈调整。
