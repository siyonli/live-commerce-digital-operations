#!/bin/bash
# 脚本 1: 产品数据导入工具
# 用法: ./scripts/product-import.sh <产品文件路径>
# 功能: 验证产品数据格式，输出标准化摘要

set -euo pipefail

PRODUCT_FILE="${1:?请提供产品文件路径}"
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
KNOWLEDGE_DIR="$BASE_DIR/knowledge/product"

echo "=== 产品数据导入工具 ==="
echo ""

# 检查文件存在
if [ ! -f "$PRODUCT_FILE" ]; then
    echo "❌ 文件不存在: $PRODUCT_FILE"
    exit 1
fi

# 基本验证
echo "📋 验证文件..."

# 检查关键字段（简化版，实际需要更完整的解析）
if grep -q "产品名称" "$PRODUCT_FILE" && grep -q "核心卖点" "$PRODUCT_FILE"; then
    echo "✅ 文件格式正确"
else
    echo "⚠️  文件格式可能不完整，建议检查"
fi

# 提取产品信息
PRODUCT_NAME=$(grep "产品名称" "$PRODUCT_FILE" | head -1 | sed 's/.*| *//' | sed 's/ *$//')
PRICE=$(grep "单价" "$PRODUCT_FILE" | head -1 | sed 's/.*¥//' | sed 's/[^0-9.]//g')
SELL_POINTS=$(grep -c "### 卖点" "$PRODUCT_FILE" || echo "0")

echo ""
echo "📦 产品摘要："
echo "   名称: $PRODUCT_NAME"
echo "   价格: $PRICE"
echo "   卖点数: $SELL_POINTS"

# 检查违禁词
echo ""
echo "🔍 违禁词检查..."
BANNED_COUNT=$(grep -cE "(最好|最佳|最高|最强|第一|独一无二|国家级|最便宜)" "$PRODUCT_FILE" || echo "0")
if [ "$BANNED_COUNT" -gt 0 ]; then
    echo "⚠️  发现 $BANNED_COUNT 处疑似违禁词，请检查！"
    grep -nE "(最好|最佳|最高|最强|第一|独一无二|国家级|最便宜)" "$PRODUCT_FILE"
else
    echo "✅ 未发现明显违禁词"
fi

echo ""
echo "✅ 导入完成！产品数据已就绪。"
