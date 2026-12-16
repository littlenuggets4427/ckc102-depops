---
title: Docker 入門：第一個容器
date: 2026-12-14
tags:
  - devops/docker
  - 學習筆記
description: 第一次用 Docker 跑起 nginx 容器的筆記（範例文章，可刪除）。
---

> [!note] 這是範例文章
> 示範標籤和 `[[連結]]` 怎麼用。之後換成你自己的上課筆記就好。

## 什麼是容器

[[Docker]] 把程式和它需要的環境一起打包，到哪台機器都能用一樣的方式執行。

## 跑起第一個容器

```bash
# 在 Linux VM 執行
docker run -d -p 8080:80 --name web nginx
docker ps
```

打開 `http://VM的IP:8080` 就會看到 nginx 歡迎頁。

## 下一步

把映像檔的建置放進 [[CI-CD|CI/CD]] 流程，由 [[GitHub Actions]] 在每次 push 時自動 build。
