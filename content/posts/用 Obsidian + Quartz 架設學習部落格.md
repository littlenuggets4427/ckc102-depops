---
title: 用 Obsidian + Quartz 架設學習部落格
date: 2026-12-14
tags:
  - devops/ci-cd
  - 工具/部落格
  - 學習筆記
description: 本地用 Obsidian 寫筆記，推到 GitHub 後自動變成網站的完整流程。
---

## 為什麼這樣做

我想專心寫文章，不想每次都手動排版。所以用這個流程：

1. 在 [[Obsidian]] 寫 [[Markdown]] 文章，可以隨時回頭修改。
2. 用 [[Git]] 存節點，再 [[Commit 與 Push|push]] 到 [[GitHub]]。
3. [[GitHub Actions]] 自動用 [[Quartz]] 把文章轉成網站，發佈到 [[GitHub Pages]]。

這其實就是一條小型的 [[CI-CD|CI/CD]] 流水線，也是 [[DevOps]] 的縮小版：push 程式碼 → 自動建置 → 自動部署。

## 資料夾怎麼分

參考 [[LLM Wiki]] 的做法：

- `raw/`：上課原始筆記，不上網站。
- `content/posts/`：我寫的文章。
- `content/wiki/`：AI 幫我整理的概念頁，每頁都會互相連結。

## 每次寫完文章

點兩下部落格資料夾裡的 `存節點並上傳.cmd`，打一句說明，它會自動執行：

```powershell
git add -A
git commit -m "新增文章"
git push
```

等一兩分鐘，網站就更新了。
