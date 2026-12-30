---
title: GitHub Codespaces
aliases: [Codespaces, Codespace, codespace]
tags: [devops/github, devops/docker, wiki]
description: GitHub 在雲端開給你的一台 Linux 開發電腦，用瀏覽器打開就是 VS Code，Docker、Git 都已經裝好。
---

**一句話**：Codespaces 是 GitHub 在雲端幫你開的一台**裝好工具的 Linux 電腦**，打開瀏覽器就能寫程式、跑 Docker。

## 生活比喻 🏫
學校的電腦教室：不用自己買電腦、裝軟體，走進去坐下就能用，而且每台設定都一樣。用完要「登出」，不然一直佔著位子（用掉免費時數）。

## 重點
| 項目    | 說明                                                 |
| ----- | -------------------------------------------------- |
| 怎麼開   | repo 頁面 → **Code → Codespaces → Create codespace** |
| 長什麼樣  | 瀏覽器裡的 VS Code，網址像 `名字-xxxx.github.dev`             |
| 裡面有什麼 | Linux、終端機、Git、Docker、Node                          |
| 連接埠   | 程式開了 port（例如 8080），「連接埠」分頁會自動轉送一個網址                |
| 可見度   | Private：只有自己登入後看得到；Public：拿到網址的任何人都看得到             |
| 自動停止  | 閒置一段時間會自動停止；檔案還在，容器要再 `docker start`               |
| 費用    | 個人帳號每月有免費時數，用完記得到 github.com/codespaces 停止         |

## 跟自己電腦的差別
- 指令打在 Codespace 的終端機（Linux），**不是**自己電腦的 PowerShell。
- 自己電腦什麼都不用裝；全班環境一樣，老師講義的指令照打就能跑。

## 常見狀況
- 畫面跳出「Your codespace will be stopped soon due to inactivity」：按 Keep Working，不然會被停掉。
- 下方找不到終端機：右上角第三個小方塊（切換面板），或 ≡ → 終端機 → 新增終端。

## 相關概念
[[Docker]]・[[GitHub]]・[[GitHub Actions]]

## 相關文章
- [[容器化入門：12-17 上課筆記]]
