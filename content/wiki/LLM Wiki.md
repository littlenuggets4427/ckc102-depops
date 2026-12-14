---
title: LLM Wiki
tags:
  - 部落格
  - wiki
description: Karpathy 提出的知識庫做法：人提供資料和文章，LLM 負責整理、連結、維護。
---

**定義**：LLM Wiki 是 Andrej Karpathy 在 2026 年 4 月提出的個人知識庫模式。原始資料放一邊，LLM 把它們整理成互相連結的 wiki 頁面，並持續更新。

## 三個動作
- **ingest（整理）**：讀新資料，更新相關頁面和連結。
- **query（提問）**：根據 wiki 內容回答，好答案再存回 wiki。
- **lint（健康檢查）**：找斷鏈、孤兒頁、矛盾。

規則寫在 vault 根目錄的 `CLAUDE.md`。

## 相關文章
- [[用 Obsidian + Quartz 架設學習部落格]]
