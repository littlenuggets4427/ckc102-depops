---
title: Docker
aliases: [docker, 容器, container, image, 映像檔]
tags: [devops/docker, wiki]
description: 把應用程式和執行環境一起打包成容器的工具。
---

**一句話**：Docker 把程式和它需要的環境**一起打包**，到哪台電腦都能用一樣的方式執行。

## 生活比喻 📦
貨櫃：不管裡面裝什麼，貨櫃尺寸都一樣，船、火車、卡車都能直接載。程式裝進「容器」後，任何有 Docker 的電腦都能跑。

## 重點
| 名詞 | 意思 |
|---|---|
| **image（映像檔）** | 模板、食譜 |
| **container（容器）** | 用 image 跑起來的實體 |
| **Dockerfile** | 寫怎麼做出 image 的設定檔 |

常用指令：`docker run`、`docker ps`、`docker build`

## 在 DevOps 裡
常和 [[CI-CD|CI/CD]] 搭配：每次 push，[[GitHub Actions]] 自動 build 出新的 image。

## 相關概念
[[DevOps]]・[[CI-CD|CI/CD]]

## 相關文章
- [[Docker 入門：第一個容器]]
