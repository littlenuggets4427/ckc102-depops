---
title: DevOps
aliases: [Dev Ops, 開發維運]
tags: [devops/概念, wiki]
description: 讓軟體從寫好到上線又快又穩的做事方法：開發和維運一起合作，加上大量自動化。
---

**一句話**：DevOps ＝ **Dev**（開發）＋ **Ops**（維運），讓開發和維運一起合作，用自動化把軟體又快又穩地送上線。

## 生活比喻 🍜
餐廳的廚師（開發）和外場（維運）不再各做各的，而是一起合作，再加上自動化的點餐→做菜→出餐流程。新菜可以每天上，出問題馬上知道是哪一步。

## 五個核心
| 核心 | 意思 | 工具例子 |
|---|---|---|
| 版本控制 | 每次修改都留紀錄 | [[Git]]、[[GitHub]] |
| 自動化 | 重複的工作交給機器 | [[GitHub Actions]] |
| 持續整合／部署 | 改完自動檢查、自動上線 | [[CI-CD\|CI/CD]] |
| 一切寫成檔案 | 設定和流程都寫成檔案 | `deploy.yml`、`quartz.config.yaml` |
| 文件與紀錄 | 把知識寫下來傳承 | [[Markdown]]、[[Obsidian]] |

## 在我的部落格
這個部落格本身就是一條縮小版的 DevOps 流程：

寫 [[Markdown]] → [[Commit 與 Push|commit + push]] → [[GitHub Actions]] 用 [[Quartz]] 建置 → [[GitHub Pages]] 自動上線

以後在公司，只是把「文章」換成「程式碼」，把「GitHub Pages」換成「公司的伺服器」，中間的流程一模一樣。

## 相關概念
[[CI-CD|CI/CD]]・[[Git]]・[[GitHub Actions]]・[[Docker]]

## 相關文章
- [[用 Obsidian + Quartz 架設學習部落格]]
