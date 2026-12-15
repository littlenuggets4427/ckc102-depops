---
tags: [新手教室]
---
# 07 GitHub Actions 是什麼

## 一句話
**GitHub Actions 是 GitHub 上的自動化機器人**：發生某件事（例如你 push），它就自動執行一連串工作。

## 生活比喻
🤖 像餐廳的自動化廚房：客人一點餐（push），廚房就自動備料（build）、出餐（deploy），不用你動手。

## 在我的部落格裡
每次 push，機器人會：
1. **build（建置）**：用 [[09 Quartz 是什麼|Quartz]] 把 Markdown 文章轉成網頁（約 20 秒）
2. **deploy（部署）**：把網頁發佈到 [[08 GitHub Pages 是什麼|GitHub Pages]]（約 10 秒）

機器人要做什麼，寫在 `.github/workflows/deploy.yml` 這個檔案裡（叫做 **workflow，工作流程**）。

## 這就是 CI/CD
- **CI**（持續整合）：每次改東西都自動建置、檢查
- **CD**（持續部署）：自動發佈出去

DevOps 課程的核心概念，你的部落格就是一個小型 CI/CD。

## 怎麼看機器人有沒有成功？
到 https://github.com/littlenuggets4427/ckc102-depops/actions
- 🟢 綠色勾勾＝成功
- 🔴 紅色叉叉＝失敗
- 🟡 黃色圓點＝執行中

![[27-部署成功.jpg]]

> [!question]- 小測驗：build 和 deploy 差在哪？
> **build** 是把文章轉成網頁；**deploy** 是把網頁發佈到網路上。

> [!question]- 小測驗：機器人的工作內容寫在哪個檔案？
> `.github/workflows/deploy.yml`

上一篇 ← [[06 commit 和 push（節點）]]｜下一篇 → [[08 GitHub Pages 是什麼]]
