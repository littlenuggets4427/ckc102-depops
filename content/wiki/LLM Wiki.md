---
title: LLM Wiki
aliases: [LLM, AI 整理筆記]
tags: [工具/部落格, wiki]
description: Karpathy 提出的知識庫做法：人寫內容，AI 負責整理、連結、維護。
---

**一句話**：讓 **AI 幫你整理、連結、維護筆記**的方法。你負責寫，AI 負責整理。

- **LLM**（大型語言模型）：像 Claude 這類 AI
- **Wiki**：像維基百科，很多頁面互相連結

## 生活比喻 📚
你是作者，AI 是圖書館員：你丟筆記進來，它幫你分類、貼標籤、做索引、把相關的放在一起。

## 分工
| 位置 | 誰負責 |
|---|---|
| `raw/` 草稿 | 我隨手寫 |
| `content/posts/` 文章 | 我寫，或 AI 從草稿整理 |
| `content/wiki/` 概念頁 | AI 維護 |
| `CLAUDE.md` | 給 AI 的規則 |

## 三個動作
- **ingest（整理）**：讀新資料，更新相關頁面和連結
- **query（提問）**：根據 wiki 內容回答
- **lint（健康檢查）**：找斷鏈、孤兒頁、重複內容

由 Andrej Karpathy 在 2026 年 4 月提出。

## 相關概念
[[Obsidian]]・[[Markdown]]

## 相關文章
- [[用 Obsidian + Quartz 架設學習部落格]]
