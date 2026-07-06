# 项目指令

## 联网访问：本项目默认用 Tavily

本项目已配置 `.mcp.json` 注册了 Tavily MCP server。联网任务**默认且优先**使用 Tavily 工具：

- 搜索网页 / 查资讯 → `tavily-search`
- 读取 / 抓取网页正文 → `tavily-extract`
- 整站爬取 → `tavily-crawl`

仅当 Tavily 工具在本会话不可用（如刚改完 `.mcp.json` 还没重开会话、或调用报错）时，才回退到内置 `WebSearch` / `web_reader`，并说明原因。

### 生效条件
- 改完 `.mcp.json` 后，需在 ZCode 里**新建会话或重开当前会话**才会加载 tavily server。本会话若仍只有内置工具，说明还没重开。
- 重开后，会话日志里 `mcpServerCount` 应为 1、`mcpServerNames` 应含 `tavily`。

### 给其它项目装上同一份配置
```bash
bash setup-tavily-mcp.sh /path/to/other/project
```
会把本项目的 `.mcp.json` 复制到目标项目根目录。
