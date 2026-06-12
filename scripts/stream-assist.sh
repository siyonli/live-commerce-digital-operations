#!/bin/bash
# 脚本 2: 直播间实时辅助工具
# 用法: ./scripts/stream-assist.sh [before|after|check|status]
# 功能: 直播前检查、违禁词扫描、库存查询、状态监控

set -euo pipefail

ACTION="${1:-status}"
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
RULES_FILE="$BASE_DIR/knowledge/rules/platform-rules.md"
PRODUCT_DIR="$BASE_DIR/knowledge/product"
LOG_FILE="$BASE_DIR/logs/stream-assist.log"

mkdir -p "$BASE_DIR/logs"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# ─── 直播前检查 ───
check_pre_live() {
    log "🔍 直播前检查..."
    
    echo ""
    echo "=== 直播前 Checklist ==="
    echo ""
    
    # 1. 知识库完整性检查
    echo "📦 知识库检查:"
    for dir in product operations rules after-sales; do
        count=$(find "$BASE_DIR/knowledge/$dir" -name "*.md" 2>/dev/null | wc -l)
        if [ "$count" -gt 0 ]; then
            echo "   ✅ $dir: $count 个文件"
        else
            echo "   ⚠️  $dir: 无文件（需要补充）"
        fi
    done
    
    # 2. 违禁词库加载检查
    echo ""
    echo "🛡️  违禁词库:"
    if [ -f "$RULES_FILE" ]; then
        banned_count=$(grep -cE "(最好|最佳|最高|最强|第一|独一无二|国家级|最便宜)" "$RULES_FILE" 2>/dev/null || echo "0")
        echo "   ✅ 违禁词库已加载，含 $banned_count 条规则"
    else
        echo "   ❌ 违禁词库不存在！"
    fi
    
    # 3. 产品数据检查
    echo ""
    echo "📋 产品数据:"
    product_count=$(find "$PRODUCT_DIR" -name "*.md" 2>/dev/null | wc -l)
    if [ "$product_count" -gt 0 ]; then
        echo "   ✅ 已加载 $product_count 个产品信息"
        echo "   产品列表:"
        for f in "$PRODUCT_DIR"/*.md; do
            name=$(grep "产品名称" "$f" 2>/dev/null | head -1 | sed 's/.*| *//' | sed 's/ *$//')
            echo "      - $name"
        done
    else
        echo "   ⚠️  无产品信息（请先导入）"
    fi
    
    log "✅ 直播前检查完成"
}

# ─── 实时违禁词扫描 ───
check_script() {
    local SCRIPT_FILE="${2:-}"
    if [ -z "$SCRIPT_FILE" ] || [ ! -f "$SCRIPT_FILE" ]; then
        echo "用法: $0 check <话术文件路径>"
        exit 1
    fi
    
    echo "🔍 合规检查: $SCRIPT_FILE"
    echo ""
    
    BANNED_WORDS=("最好" "最佳" "最高" "最强" "第一" "独一无二" "国家级" "最便宜" "绝对" "完全" "永久" "100%" "治疗" "美白" "减肥" "抗菌" "纯天然")
    VIOLATIONS=0
    
    for word in "${BANNED_WORDS[@]}"; do
        matches=$(grep -n "$word" "$SCRIPT_FILE" 2>/dev/null || true)
        if [ -n "$matches" ]; then
            VIOLATIONS=$((VIOLATIONS + 1))
            echo "⚠️  发现违禁词: '$word'"
            echo "$matches" | sed 's/^/   → /'
        fi
    done
    
    echo ""
    if [ "$VIOLATIONS" -eq 0 ]; then
        echo "✅ 未检测到明显违禁词"
    else
        echo "🔴 发现 $VIOLATIONS 处违规，建议修改后再使用"
    fi
    
    log "违规检查完成: $VIOLATIONS 处违规"
}

# ─── 库存查询（模拟） ───
query_stock() {
    local PRODUCT_ID="${2:-}"
    if [ -z "$PRODUCT_ID" ]; then
        echo "用法: $0 stock <产品ID>"
        exit 1
    fi
    
    echo "📦 库存查询: $PRODUCT_ID"
    
    # 查找对应的产品文件
    product_file=$(find "$PRODUCT_DIR" -name "*.md" | xargs grep -l "$PRODUCT_ID" 2>/dev/null | head -1)
    
    if [ -n "$product_file" ]; then
        stock=$(grep "库存" "$product_file" | head -1 | sed 's/.*[^0-9]*//' | sed 's/[^0-9]//g')
        if [ -n "$stock" ]; then
            echo "   产品库存: $stock 件"
        else
            echo "   ⚠️  未找到库存信息"
        fi
    else
        echo "   ⚠️  未找到产品 '$PRODUCT_ID' 的信息"
    fi
    
    log "库存查询: $PRODUCT_ID"
}

# ─── 状态监控 ───
show_status() {
    echo "=== 直播辅助系统状态 ==="
    echo ""
    echo "📁 知识库:"
    total_kb=$(find "$BASE_DIR/knowledge" -name "*.md" 2>/dev/null | wc -l)
    echo "   文件数: $total_kb"
    echo ""
    echo "📊 提示词:"
    prompt_count=$(find "$BASE_DIR/prompts" -name "*.md" 2>/dev/null | wc -l)
    echo "   模板数: $prompt_count"
    echo ""
    if [ -f "$LOG_FILE" ]; then
        echo "📝 最近操作:"
        tail -5 "$LOG_FILE" | sed 's/^/   /'
    else
        echo "📝 无操作日志"
    fi
}

# ─── 主入口 ───
case "$ACTION" in
    before|pre-check)
        check_pre_live
        ;;
    check)
        check_script "$@"
        ;;
    stock)
        query_stock "$@"
        ;;
    status)
        show_status
        ;;
    *)
        echo "用法: $0 [before|check <文件>|stock <产品ID>|status]"
        echo ""
        echo "  before      直播前检查"
        echo "  check <文件> 检查话术文件合规性"
        echo "  stock <ID>   查询产品库存"
        echo "  status       显示系统状态"
        ;;
esac
