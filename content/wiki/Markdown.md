---
title: Markdown
aliases: [md, frontmatter, 屬性]
tags: [工具/obsidian, wiki]
description: 用簡單符號排版的寫法，檔名結尾是 .md。
---

**一句話**：Markdown 是**用簡單符號來排版**的寫法，檔名結尾是 `.md`。

## 生活比喻 💬
像傳訊息時打 `*重點*` 表示強調。幾個符號就能做出標題、清單、粗體。

## 常用符號
| 你打的 | 變成 |
|---|---|
| `# 大標題` / `## 小標題` | 標題 |
| `- 項目` | 清單 |
| `1. 項目` | 編號清單 |
| `**粗體**` | **粗體** |
| `[[Docker]]` | 連到另一篇筆記 |
| `![[圖片.jpg]]` | 顯示圖片／嵌入筆記 |
| ` ```bash ` … ` ``` ` | 程式碼區塊（放指令） |

## frontmatter（屬性）
文章最上面用 `---` 包住的區域，寫標題、日期、標籤：
```yaml
---
title: Docker 入門
date: 2026-12-15
tags:
  - devops/docker
---
```

## 為什麼用 Markdown
純文字、任何程式都讀得懂，[[Quartz]] 才能把它轉成 HTML 網頁；[[Git]] 也能清楚看出每一行改了什麼。

## 相關概念
[[Obsidian]]・[[Quartz]]
