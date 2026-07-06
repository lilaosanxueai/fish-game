#!/usr/bin/env bash
# 把当前项目的 Tavily .mcp.json 复制到另一个项目根目录（ZCode 无全局 MCP，用这个做"伪全局"）。
#
# 用法：
#   bash setup-tavily-mcp.sh /d/projects/another-project
#   bash setup-tavily-mcp.sh "C:\\Users\\weimin8\\SomeProject"     # Windows 路径要加引号
#
# 行为：
#   - 目标已存在 .mcp.json 且不含 tavily → 备份后合并 tavily 段，不丢其它 server。
#   - 目标已存在 .mcp.json 且已含 tavily → 跳过，提示已是最新。
#   - 目标无 .mcp.json → 直接复制。
# 依赖：node（用 node 合并 JSON，避免手撸 jq 兼容性问题）。

set -euo pipefail

SRC_MCP="$(dirname "$0")/.mcp.json"
TARGET="${1:-}"

red()    { printf '\033[31m%s\033[0m\n' "$*"; }
green()  { printf '\033[32m%s\033[0m\n' "$*"; }
yellow() { printf '\033[33m%s\033[0m\n' "$*"; }

if [[ -z "$TARGET" ]]; then
  red "用法: bash setup-tavily-mcp.sh <目标项目根目录>"
  echo "示例: bash setup-tavily-mcp.sh /d/projects/foo"
  exit 1
fi

# 规范化 Windows 反斜杠路径（Git Bash 里 \"C:\\\\...\" 会带反斜杠）
TARGET="${TARGET//\\\\//}"

if [[ ! -d "$TARGET" ]]; then
  red "目标目录不存在: $TARGET"
  exit 1
fi

if [[ ! -f "$SRC_MCP" ]]; then
  red "找不到源 .mcp.json: $SRC_MCP"
  exit 1
fi

DST_MCP="$TARGET/.mcp.json"

if [[ -f "$DST_MCP" ]]; then
  # 目标已有 .mcp.json —— 用 node 合并，不覆盖其它 server
  node -e '
    const fs = require("fs");
    const src = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
    const dstPath = process.argv[2];
    const dst = JSON.parse(fs.readFileSync(dstPath, "utf8"));
    dst.mcpServers = dst.mcpServers || {};
    if (dst.mcpServers.tavily) {
      console.log("__SKIP__");
      process.exit(0);
    }
    fs.copyFileSync(dstPath, dstPath + ".bak");
    Object.assign(dst.mcpServers, src.mcpServers);
    fs.writeFileSync(dstPath, JSON.stringify(dst, null, 2) + "\n", "utf8");
    console.log("__MERGED__");
  ' "$SRC_MCP" "$DST_MCP" | while read -r line; do
      case "$line" in
        __SKIP__)    yellow "目标已含 tavily，跳过: $DST_MCP" ;;
        __MERGED__)  green "已合并 tavily（原文件备份为 .mcp.json.bak）: $DST_MCP" ;;
      esac
    done
else
  cp "$SRC_MCP" "$DST_MCP"
  green "已复制 .mcp.json 到: $DST_MCP"
fi

echo ""
echo "下一步：在 ZCode 里打开/重开该项目的会话，tavily 即被加载（日志 mcpServerNames 会含 tavily）。"
