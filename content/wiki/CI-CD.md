---
title: CI/CD
aliases: [CI/CD, CI, CD, 持續整合, 持續部署]
tags: [devops/概念, wiki]
description: 持續整合與持續部署：程式一推上去就自動檢查、建置、部署。
---

**一句話**：程式（或文章）一推上去，就**自動檢查、自動建置、自動上線**。

![[插圖 CICD 流程.png]]

- **CI**（Continuous Integration，持續整合）：每次改動都自動建置、檢查
- **CD**（Continuous Delivery / Deployment，持續交付／部署）：自動把結果發佈出去

## 生活比喻 🏭
工廠的自動化生產線：原料（程式碼）一放上輸送帶，就自動加工（build）、檢查、包裝、出貨（deploy），不用人一步一步搬。

## 兩個關鍵步驟
| 步驟 | 做什麼 | 我的部落格 |
|---|---|---|
| **build（建置）** | 把原始檔變成能用的成品 | [[Quartz]] 把 Markdown 轉成網頁，約 20 秒 |
| **deploy（部署）** | 把成品發佈出去 | 發佈到 [[GitHub Pages]]，約 10 秒 |

## 在我的部落格
由 [[GitHub Actions]] 執行，設定寫在 `.github/workflows/deploy.yml`。每次 [[Commit 與 Push|push]] 都會自動跑一次。

## 相關概念
[[DevOps]]・[[GitHub Actions]]・[[Docker]]

## 相關文章
- [[用 Obsidian + Quartz 架設學習部落格]]
- [[Docker 入門：第一個容器]]
- [[從 Git 到自動部署：12-16 上課筆記]]
- [[容器化入門：12-17 上課筆記]]
