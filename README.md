# 🚀 直播电商数字化运营工具箱

> 一套完整的直播电商运营方案，包含知识库、AI 客服、话术库、运营 SOP 等全套工具。
> 目标：用 AI 和数字化工具，把直播电商效率提升 3-5 倍。

---

## 📁 项目结构

```
直播电商数字化运营/
├── README.md                    # 项目总览（本文档）
├── knowledge/                   # 知识库（核心大脑）
│   ├── product/                 # 产品知识库
│   ├── operations/              # 运营 SOP 库
│   ├── rules/                   # 平台规则库
│   └── after-sales/             # 售后政策库
├── prompts/                     # AI 提示词模板
│   ├── script-writer.md         # 话术生成器
│   ├── customer-service.md      # 客服对话模板
│   ├── review-analyzer.md       # 复盘分析器
│   └── product-generator.md     # 产品详情页生成
├── scripts/                     # 自动化脚本
│   ├── stream-summary.sh        # 直播复盘脚本
│   ├── product-import.sh        # 产品导入脚本
│   └── rule-check.sh            # 规则检查脚本
├── templates/                   # 模板文件
│   ├── script-template.md       # 话术模板
│   └── review-template.md       # 复盘模板
└── docs/                        # 文档
    └── deployment.md            # 部署指南
```

---

## 🎯 核心模块

### 1. 知识库（Knowledge Base）
- **产品知识**：卖点、规格、对比、FAQ
- **运营 SOP**：开播流程、场控配合、应急处理
- **平台规则**：违禁词、流量机制、处罚条例
- **售后政策**：退款流程、运费规则

### 2. AI 直播助手
- 实时弹幕回复生成
- 违禁词实时检测
- 库存自动查询
- 话术建议

### 3. AI 客服系统
- 基于知识库的智能问答
- 工单自动分类
- 情绪识别与升级

### 4. 话术生成器
- 爆款话术分析
- 一键生成脚本
- A/B 话术测试

### 5. 自动复盘
- 直播数据自动分析
- 高光片段提取
- 改进建议生成

---

## 🚀 快速开始

```bash
# 1. 配置产品数据
cp knowledge/product/sample-product.json knowledge/product/your-product.json
# 编辑 your-product.json，填入产品信息

# 2. 使用话术生成器
# 在 OpenClaw 中调用：
# 输入产品参数，调用 prompts/script-writer.md

# 3. 部署客服系统
# 参考 docs/deployment.md 部署指南
```

---

## 📊 预期效果

| 指标 | 优化前 | 优化后 |
|------|--------|--------|
| 脚本撰写时间 | 30-60 分钟/场 | 5-10 分钟/场 |
| 客服响应时间 | 30-60 秒 | 3 秒以内 |
| 新人主播培训期 | 2-4 周 | 3-5 天 |
| 客诉处理时效 | 2-4 小时 | 30 分钟以内 |
| 违规风险 | 人工检查，易遗漏 | 实时拦截，0 遗漏 |

---

## 🔄 更新日志

- 2026-06-12：项目创建，包含完整模板和工具
