# 部署指南 - 直播电商数字化运营系统

---

## 系统架构

```
┌──────────────────────────────────────────┐
│           用户交互层                       │
│    Web 界面 / 客服系统 / 直播助手          │
├──────────────────────────────────────────┤
│           Agent 层                         │
│  话术生成器 │ 客服 Agent │ 复盘分析器 │ 合规检查器 │
├──────────────────────────────────────────┤
│           检索层 (RAG)                     │
│   知识库检索 + 实时 API 调用 + 混合检索     │
├──────────────────────────────────────────┤
│           数据存储层                       │
│   产品数据 │ 运营SOP │ 平台规则 │ 售后政策  │
└──────────────────────────────────────────┘
```

---

## 部署选项

### 选项 A：OpenClaw 本地版（推荐起步）

最简单的方式，直接复用 OpenClaw 的 agent + memory 系统。

**适用场景**：小型团队（1-5人），1-3个直播间

**要求**：
- 已安装 OpenClaw
- 本地可运行 LLM（qwen-local 或 API key）

**步骤**：
```bash
# 1. 创建项目（已完成）
# 2. 将知识库添加到 OpenClaw 可访问路径
# 3. 在 SOUL.md 中配置直播电商角色
# 4. 开始使用 prompts/ 中的提示词
```

**优点**：零成本，马上能用
**缺点**：功能有限，只适合个人/小团队

---

### 选项 B：Dify 平台（推荐中型）

Dify 是一个开源的 LLM 应用开发平台，自带 RAG 和 Agent 能力。

**适用场景**：中型团队（5-20人），3-10个直播间

**要求**：
- Docker 环境
- 可用的 Embedding 模型（如 BGE-M3）
- 向量数据库（Chroma / Milvus）

**步骤**：
```bash
# 1. 部署 Dify
docker run -d --name dify -p 3000:3000 langgenius/dify-web

# 2. 在 Dify 中创建知识索引
#    - 上传 knowledge/ 目录下的文档
#    - 设置分块策略（推荐 500 字符，重叠 50 字符）
#    - 选择 Embedding 模型

# 3. 创建 AI 应用
#    - 话术生成器（使用 script-writer.md）
#    - 客服助手（使用 customer-service.md）
#    - 合规检查器（使用 script-checker.md）

# 4. 配置 API 接口（连接 ERP/库存系统）
```

**优点**：开箱即用，可视化管理，支持 API
**缺点**：需要 Docker 环境

---

### 选项 C：自建系统（推荐大型）

全栈自建，完全自定义。

**技术栈推荐**：
```
LLM:          Qwen / Llama3 / API 多模型路由
Embedding:    BGE-M3 / text-embedding-v3
向量数据库:    Milvus / Qdrant / pgvector
全文检索:      Elasticsearch
文档解析:      Unstructured.io / LangChain 加载器
Agent 框架:    LangGraph / CrewAI
前端:          Vue3 / React + Streamlit
后端:          FastAPI / Node.js
数据库:        PostgreSQL + Redis
部署:          Docker + K8s / 阿里云 ACK
```

**核心模块**：
```
api-gateway/          # API 网关
├── /api/chat         # 聊天接口（客服）
├── /api/script       # 话术生成
├── /api/review       # 复盘分析
├── /api/check        # 合规检查
└── /api/stock        # 库存查询（对接 ERP）

knowledge-engine/     # 知识库引擎
├── ingest.py         # 文档入库
├── search.py         # 混合检索
├── rerank.py         # 重排序
└── update.py         # 增量更新

agent/                # Agent 系统
├── script_writer.py  # 话术生成 Agent
├── customer_service.py # 客服 Agent
├── reviewer.py       # 复盘 Agent
└── compliance.py     # 合规 Agent
```

---

## 知识库搭建步骤

### 1. 文档收集

从以下来源收集数据：
- 产品手册 / 参数表 / 样品说明
- 公司 SOP / 培训文档
- 平台规则页面（截图/导出）
- 历史客服聊天记录
- 历史直播录屏转写文本

### 2. 文档预处理

```bash
# 推荐工具
- PDF/Word 转 Markdown: pandoc, mammoth
- 视频转文字: whisper
- 图片 OCR: PaddleOCR
- 表格提取: tabula-py, Camelot
```

### 3. 分块策略

| 文档类型 | 分块大小 | 重叠 | 策略 |
|----------|----------|------|------|
| 产品文档 | 300-500 字符 | 50 字符 | 按段落分 |
| 运营 SOP | 500-800 字符 | 100 字符 | 按章节分 |
| 平台规则 | 200-300 字符 | 50 字符 | 按条款分 |
| 售后政策 | 300-500 字符 | 50 字符 | 按场景分 |

### 4. 入库流程

```
文档 → 清洗（去 HTML 标签/特殊符号） → 分块 → Embedding → 存入向量库
         ↓
    结构化数据 → 存入关系数据库
         ↓
    建立索引 → 支持混合检索
```

---

## 实时系统对接

### ERP/库存对接
```python
# 示例：库存查询接口
@app.get("/api/stock/{product_id}")
async def get_stock(product_id: str):
    stock = erp_client.query_stock(product_id)
    return {"product_id": product_id, "stock": stock}
```

### 物流查询
```python
# 示例：物流追踪
@app.get("/api/tracking/{order_id}")
async def get_tracking(order_id: str):
    tracking = logistics_client.query(order_id)
    return {"status": tracking.status, "location": tracking.location}
```

### 平台数据
```python
# 示例：直播数据
@app.get("/api/stream/{date}")
async def get_stream_data(date: str):
    uv, gmv, conversion = platform_api.get_metrics(date)
    return {"uv": uv, "gmv": gmv, "conversion": conversion}
```

---

## 安全注意事项

1. **数据加密**：用户数据、订单数据加密存储
2. **访问控制**：不同角色（主播/运营/客服）访问不同数据
3. **API 密钥**：LLM API key 等敏感信息用环境变量管理
4. **合规审计**：所有 AI 生成的话术需人工审核后才使用
5. **数据备份**：知识库和模型参数定期备份
