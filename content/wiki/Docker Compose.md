---
title: Docker Compose
aliases: [compose, docker compose, docker-compose, 編排檔, 多組件編排檔, compose.yaml]
tags: [devops/docker, wiki]
description: 用一份 YAML 檔寫好多個容器怎麼開，一行全開、一行全收；同一份檔案的服務會在同一個網路裡，用服務名字找到彼此。
---

**一句話**：把好幾個容器「要怎麼開」寫進一份檔案，`up` 一行全開、`down` 一行全收。

## 生活比喻 🏢
一棟大樓的**入住清單**：哪幾間辦公室（服務）、各自用什麼裝潢（映像檔）、大門怎麼接（ports）。照清單一次全部進駐，退租時也一次清空。同一份清單的辦公室在**同一層樓**，喊門牌名字就找得到人。

## 為什麼需要
- 容器一多，每個都打一長串 `docker run -d --name ... -p ... -v ...`，很容易漏開一個、參數打錯。
- 手動操作別人看不出你做了什麼；寫成檔案，誰拿到都能照著重做（也能放進 Git 記錄）。
- 多個容器要互相溝通時，compose 會**自動建一個網路**，把它們接在一起。

## 重點
| 寫法 | 意思 | 等於 docker run 的 |
|---|---|---|
| `name: cxcxc` | 這組服務的名字，網路叫 `cxcxc_default` | — |
| `services:` | 底下列出每個服務（容器） | — |
| `container_name:` | 容器名字 | `--name` |
| `image:` | 用現成映像檔 | 最後的映像檔名 |
| `build:`（`context`、`dockerfile`） | 用 Dockerfile 自己做映像檔 | 先 `docker build` |
| `ports: - "8080:80"` | 主機 8080 → 容器 80 | `-p` |
| `volumes:` | 掛載資料夾 | `-v` |
| `environment:` | 設定值（密碼放 `.env`） | `-e` |
| `command:` | 開起來後要跑的指令 | 映像檔名後面接的指令 |
| `depends_on:` | 指定開啟順序（例如資料庫先開） | — |

## 常用指令
```bash
# 在 Codespace 或 Linux 終端機（-f 指定檔案；預設讀 compose.yaml 或 docker-compose.yml）
docker compose -f compose.cxcxc.yaml up -d                # 全部開起來（改了檔案再打一次，只重開有改的）
docker compose -f compose.cxcxc.yaml ps                   # 看這組服務的狀態
docker compose -f compose.cxcxc.yaml logs cxcxc-checker   # 看某個服務的紀錄
docker compose -f compose.cxcxc.yaml stop cxcxc-web       # 停下某個服務（容器不刪）
docker compose -f compose.cxcxc.yaml start cxcxc-web      # 開回來
docker compose -f compose.cxcxc.yaml down                 # 容器＋網路全部收掉
```

## 服務之間怎麼找到對方
- 同一份 compose 檔的服務接在同一個網路，**寫服務名字**就找得到：`http://cxcxc-web/healthz`。
- 連的是**容器自己的埠**（80，可省略），不是主機的 8080。
- ❌ 不要寫 `localhost`：在容器裡 localhost 是它自己。
- ❌ 不要寫容器 IP：重開可能會變。

## 實作：網站＋檢查服務
12/18 用一份 `compose.cxcxc.yaml` 放網站（cxcxc-web）和檢查服務（cxcxc-checker，每 10 秒 curl 一次 `/healthz`）。網址寫 localhost 時紀錄全是 000（假警報），改成服務名字變 200；把網站停掉，十幾秒內就變 000。詳見 [[Dockerfile 與 compose 進階：12-18 上課筆記]]。

## 相關概念
[[Docker]]・[[GitHub Codespaces]]・[[DevOps]]

## 相關文章
- [[容器操作與自己做映像檔：12-20 上課筆記]]
- [[Dockerfile 與 compose 進階：12-18 上課筆記]]
- [[容器化入門：12-17 上課筆記]]
