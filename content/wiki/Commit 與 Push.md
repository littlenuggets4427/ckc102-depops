---
title: Commit 與 Push
aliases: [commit, push, 節點, 推上節點, git commit, git push]
tags: [devops/git, wiki]
description: commit 是拍一張快照（產生節點），push 是把快照上傳到 GitHub。
---

**一句話**：**commit** ＝ 拍一張快照（產生一個**節點**）；**push** ＝ 把快照上傳到 [[GitHub]]。「推上節點」就是 commit ＋ push。

## 生活比喻 📦 寄包裹
| 步驟 | 指令 | 比喻 |
|---|---|---|
| 1 | `git add .` | 把東西放進箱子 |
| 2 | `git commit -m "說明"` | 封箱、貼標籤（產生節點） |
| 3 | `git push` | 寄出去（上傳 GitHub） |

## 節點長什麼樣子
```
* 40bc6d9 加入 GitHub Pages 部署設定   ← 較新
* 75c990c 新增文章與概念頁
* 41a9a80 建立部落格架構              ← 第一個
```
- 前面的英數字（例如 `40bc6d9`）是節點的**身分證號碼**（hash）
- 後面是 commit 時寫的**說明**（commit message）

## 說明怎麼寫
用「動詞＋做了什麼」：新增 VLAN 文章、修正 Docker 文章錯字。說明只是標籤，**不影響檔案內容**，但推上去後很難改，打之前看一下。

## 常見誤會
- **只 commit 沒 push**：節點只在自己電腦上，GitHub 上看不到
- **文章推上去後還能改嗎？** 可以，改完再存一個新節點，舊節點會保留

## 在我的部落格
點兩下 `存節點並上傳.cmd` → 打一句說明 → Enter，自動完成 add、commit、push。push 之後 [[GitHub Actions]] 會自動更新網站。

## 相關概念
[[Git]]・[[Git 常用指令]]・[[GitHub]]・[[GitHub Actions]]

## 相關文章
- [[從 Git 到自動部署：12-16 上課筆記]]
