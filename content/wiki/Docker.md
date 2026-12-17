---
title: Docker
aliases: [docker, 容器, container, image, 映像檔, Dockerfile, 容器化]
tags: [devops/docker, wiki]
description: 把應用程式和執行環境一起打包成映像檔，開成容器就能在任何有 Docker 的機器上用一樣的方式執行。
---

**一句話**：Docker 把程式和它需要的環境**一起打包**，到哪台電腦都能用一樣的方式執行。

![[插圖 Docker 映像檔與容器.png]]

## 生活比喻 📦
貨櫃：不管裡面裝什麼，貨櫃尺寸都一樣，船、火車、卡車都能直接載。程式裝進「容器」後，任何有 Docker 的電腦都能跑。

## 為什麼需要
- 我裝了 Node.js、同事沒有；A 案用 Node，B、C 案用不同版本的 Java——在同一台電腦切換環境很麻煩又會衝突。
- 每個案子開一個**獨立的容器**，互不干擾，用完就關。
- 容器像小型虛擬機，但**更輕**：跟主機共用系統核心，幾秒就開好。

## 重點名詞
| 名詞 | 意思 |
|---|---|
| **image（映像檔）** | 模板、食譜，裡面裝好環境和程式 |
| **container（容器）** | 用 image 開起來、正在跑的那一台 |
| **Dockerfile** | 做 image 的說明書（`FROM`、`COPY`、`RUN`、`CMD`） |
| **映像倉庫（registry）** | 放 image 的地方，例如 Docker Hub、GitHub 的 GHCR |

## 生命週期與常用指令
```bash
# 在 Codespace 或 Linux 終端機
docker pull nginx                          # 下載映像檔
docker images                              # 看有哪些映像檔
docker run -d --name web -p 8080:80 nginx  # 背景開容器，主機 8080 接容器 80
docker ps        /  docker ps -a           # 正在跑的 / 連停掉的也看
docker stop web  /  docker start web       # 停下來 / 用原設定開回來
docker logs web                            # 看紀錄
docker exec -it web sh                     # 連進容器裡
docker rm -f web                           # 刪掉容器
docker build -t 名字:標籤 .                 # 照 Dockerfile 做映像檔
```
- `run` 每次開**新的**容器；`start` 才是把舊的開回來。
- `-p 主機:容器` 開門讓外人連進來；`-v 主機資料夾:容器位置` 把資料放在容器外面，換容器也不會不見。

## 讓網站上線的兩種做法
| 做法 | 怎麼做 |
|---|---|
| 掛載資料夾 | nginx 映像檔＋`-v` 接本地的網頁資料夾，改檔網頁就跟著變 |
| 打包成新映像檔 | Dockerfile 把網頁和 nginx 包在一起，別人打開就有網頁＋伺服器 |

## 映像檔瘦身
- `.dockerignore`：不把 node_modules、.git 這些送給 Docker
- **建置快取**：少變動的步驟放前面，改文章重建只要幾十秒
- **兩段式建置**：第一段用 Node 建網站，第二段只把成品放進 nginx（study-blog：1.53GB → 105MB）

## 多個容器：docker compose
網站＋資料庫這種好幾個容器的專案，用一份 `docker-compose.yml`（多組件編排檔）定義好，`docker compose up -d` 一次全開、`docker compose down` 一次全關。密碼放 `.env`，不要寫死在檔案裡。

## 小公司常見做法：Actions 做映像檔，主機只負責跑
1. push 到 GitHub → [[GitHub Actions]] 用 `docker build` 做出映像檔
2. `docker push` 推到映像倉庫（Docker Hub 或 GHCR）
3. 主機 `docker pull` 拉下來 → `docker run -p 主機port:容器port` 開成容器
4. 外部的人連主機的 port 就看得到網站

主機不用裝 Node、套件，換主機或退回舊版都只是換一個映像檔。

## 在 DevOps 裡
是 [[CI-CD|CI/CD]] 的常見搭檔：每次 push，[[GitHub Actions]] 自動 build 出新的 image。練習環境常用 [[GitHub Codespaces]]。

## 相關概念
[[DevOps]]・[[CI-CD|CI/CD]]・[[GitHub Actions]]・[[GitHub Codespaces]]

## 相關文章
- [[容器化入門：12-17 上課筆記]]
- [[Docker 入門：第一個容器]]
- 完整流程整理：[[20 白板總整理 Git 到 Docker]]
