---
title: Dockerfile 與 compose 進階：12/18 上課筆記
date: 2026-12-18
tags:
  - devops/docker
  - 學習筆記
description: 12/18 上課筆記：為什麼要把手動操作寫成檔案、自己從 FROM 寫出網站映像檔（兩段式建置、健康檢查網址）、多個容器怎麼用服務名字找到對方，最後用 compose 讓網站和檢查服務一起開、網站一停就看得出來。
---

> [!summary] 一句話整理
> 用 **Dockerfile** 自己做出網站映像檔，用 **compose** 把網站和「檢查服務」寫進同一份檔案一起開；容器之間要用**服務名字**找對方，不能用 localhost。

## 0. 今天的主題：監控與告警

老師開場說：手動操作對自己來說很舒服、很簡單，但**後續維護很痛苦**——別人不知道你做了什麼、怎麼做的。所以今天要做兩件事：

1. 把「怎麼做映像檔」、「怎麼開容器」都**寫成檔案**（[[Docker|Dockerfile]]、[[Docker Compose|compose 檔]]），誰拿到都能照著重做。
2. 網站上線後要有人**盯著**：多開一個檢查服務，網站掛了要馬上知道。

今天的三節剛好串成一個故事：

```
5-1 打包網站（自己寫 Dockerfile）→ 5-2 搞懂多個容器在哪、怎麼找到對方 → 5-3 網站＋檢查服務一起開，驗證會報警
```

## 1. 自己做一個網站映像檔（5-1）

以前用的 `nginx` 映像檔是別人做好的；「我的部落格」這種映像檔沒人會幫我做，要自己寫 Dockerfile。同事要做映像檔，就是拿 Dockerfile 跑一次 `docker build`，變成 docker image。

### 1-1 先準備網站設定：加一個健康檢查網址

nginx 設定 `web/default.conf` 多了兩件事：

```nginx
# 檔案：web/default.conf
server {
    listen 80;                                   # 在容器的 80 等人連進來
    root /usr/share/nginx/html;                  # 網頁檔案放在這裡
    location / {
        try_files $uri $uri.html $uri/ =404;     # 網址沒寫 .html 也找得到
    }
    location = /healthz {
        return 200 "ok\n";                       # 打 /healthz 直接回 ok
    }
}
```

- `try_files`：Quartz 產生的網址不帶 `.html`，nginx 要自己補上，點文章才不會 404。
- `/healthz`：像店門口掛「營業中」的牌子，程式打一下就知道網站活不活著。後面的檢查服務就靠它。

### 1-2 第一版：只有一個 FROM

```dockerfile
# 檔案：web/Dockerfile（v1）
# 從現成的精簡版 nginx 開始
FROM nginx:alpine
# 用我的設定蓋掉預設設定
COPY web/default.conf /etc/nginx/conf.d/default.conf
# 把文章原檔放進網頁資料夾
COPY content/cloud-ai-big-picture.md /usr/share/nginx/html/
# 做映像檔時就檢查設定，寫錯直接失敗
RUN nginx -t
# 註明網站在 80 服務
EXPOSE 80
```

```bash
# 在 Codespace 終端機
docker build -t cxcxc-web:v1 -f web/Dockerfile .    # -t 取名；-f 指定 Dockerfile；. 材料是專案最外層
docker run -d --name cxcxc-web -p 8080:80 cxcxc-web:v1
curl localhost:8080/healthz                          # 回 ok
```

結果：網站能開、`/healthz` 回 ok，但文章顯示的是**原始 Markdown**（滿滿的 `##`、`-`）。因為 nginx 只會原封不動送出檔案，不會把 md 轉成網頁。

### 1-3 第二版：兩段式建置

要把 md 轉成 html，得先用 [[Quartz]]（要 Node）build——這跟部落格上 GitHub Pages 的做法一樣，md 給 build，轉成 html 放進一個資料夾。但 Node 整套塞進最後的映像檔太肥，所以分兩段：

```dockerfile
# 檔案：web/Dockerfile（v2）
# 第一段：廚房，只負責把文章煮成網頁
FROM node:22-slim AS build
WORKDIR /usr/src/app
# .npmrc 一定要一起複製，不然 npm ci 會說 lock 檔對不上
COPY package.json package-lock.json .npmrc ./
RUN npm ci
COPY . .
RUN npx quartz build

# 第二段：餐桌，只端成品
FROM nginx:alpine
COPY web/default.conf /etc/nginx/conf.d/default.conf
# 只從 build 那段拿建好的網頁，Node 不帶走
COPY --from=build /usr/src/app/public /usr/share/nginx/html
RUN nginx -t
EXPOSE 80
```

- **一個 `FROM` 就是一段**；`AS build` 幫第一段取名，第二段才能 `COPY --from=build`。
- 結果：首頁是部落格、文章是排版好的網頁，映像檔裡沒有 Node。

### 1-4 COPY 和 ADD 差在哪

|             | COPY              | ADD       |
| ----------- | ----------------- | --------- |
| 複製本機檔案      | ✅                 | ✅         |
| 自動解壓 `.tar` | ❌                 | ✅         |
| 從網址下載       | ❌                 | ✅         |
| 建議          | **平常用這個**，做的事一看就懂 | 真的需要解壓時才用 |

ADD 會偷偷多做事（解壓、下載），別人讀 Dockerfile 容易誤會，所以一般都用 COPY。

### 1-5 讀懂別人的 Dockerfile

Quartz 專案自己附的 `Dockerfile` 也是兩段式，但：第一段多裝了 git（裝外掛要用）、最後用 `CMD` 啟動預覽、**沒寫 `EXPOSE`**——能跑，但別人得自己猜連接埠。接手專案時，第一件事常常就是讀懂它的 Dockerfile。

## 2. 多個容器：誰在哪、怎麼找到對方（5-2）

上線時通常不只一個容器，例如網站（組件 a）＋檢查服務（組件 b）。要滿足需求，得先做到：

1. **能互相訪問到對方**
2. **用名字（網域）溝通，不用 IP**：容器底層有私有 IP，但每次重開可能會變，寫死 IP 很快就壞。
3. 外人訪問得到 a，a 也要能跟 b 溝通
4. 有時容器之間要**有順序地開**（例如資料庫先開，網站再開）

把 Codespace 想成一棟大樓：

| 東西 | 比喻 |
|---|---|
| 主機（Codespace） | 整棟大樓 |
| `8080` | 大樓的大門 |
| 容器 | 大樓裡的辦公室 |
| 網路（`cxcxc_default`） | 同一層樓 |
| 服務名字（`cxcxc-web`） | 辦公室門牌 |

- **主機和門**：瀏覽器從主機的 8080 進來，再轉到網站容器的 80。
- **網路**：同一份 compose 檔開起來的服務，Docker 會接上同一個網路。這組叫 `cxcxc`，網路就叫 `cxcxc_default`。
- **localhost 的陷阱**：在容器裡打 localhost，指的是**那個容器自己**，不是網站、也不是主機。8080 是主機的門，容器之間不走。
- **用名字找**：同一個網路上直接寫 `http://cxcxc-web/healthz`，Docker 會把名字對到網站容器，連的是容器自己的 80。

## 3. 用 compose 讓網站和檢查服務一起開（5-3）

### 3-1 一份檔案放兩個服務

寫文章用的 `compose.yaml` 要留著，所以另外寫 `compose.cxcxc.yaml`：

```yaml
# 檔案：compose.cxcxc.yaml
name: cxcxc                          # 這組叫 cxcxc，網路自動叫 cxcxc_default
services:
  cxcxc-web:                         # 服務一：網站
    container_name: cxcxc-web
    build:
      context: .                     # 材料是專案最外層
      dockerfile: web/Dockerfile     # 用 5-1 寫的 Dockerfile 自己做
    ports:
      - "8080:80"                    # 主機 8080 → 容器 80
  cxcxc-checker:                     # 服務二：檢查服務
    container_name: cxcxc-checker
    image: curlimages/curl           # 現成的 curl 工具
    command: sh -c 'while true; do curl -s -o /dev/null -w "%{http_code}\n" http://cxcxc-web/healthz; sleep 10; done'
```

檢查服務每 10 秒打一次 `/healthz`，印出狀態碼：**200＝正常、000＝連不上**。

### 3-2 開起來、看紀錄

```bash
# 在 Codespace 終端機（每個指令都要加 -f 指定檔案）
docker compose -f compose.cxcxc.yaml up -d                 # 一行開兩個服務（第一次會先建置網站）
docker compose -f compose.cxcxc.yaml ps                    # 確認兩個都在跑
docker compose -f compose.cxcxc.yaml logs cxcxc-checker    # 看檢查服務的紀錄
```

### 3-3 老師故意設計的「先錯再對」

| 檢查網址 | 紀錄 | 為什麼 |
|---|---|---|
| `http://localhost:8080/healthz` | 全是 000 | 檢查服務敲到的是自己——網站好好的卻一直報錯，這種**假警報**最誤事 |
| `http://cxcxc-web/healthz` | 200 | 同一個網路，用服務名字找到網站 |

改完檔案要再 `up -d` 一次，compose 只會重開有改到的 `cxcxc-checker`，網站照樣在跑。

### 3-4 網站停掉，檢查服務馬上知道

```bash
# 在 Codespace 終端機（每個 logs 前等十幾秒）
docker compose -f compose.cxcxc.yaml stop cxcxc-web       # 只停網站
docker compose -f compose.cxcxc.yaml logs cxcxc-checker   # 200 變 000
docker compose -f compose.cxcxc.yaml start cxcxc-web      # 開回來
docker compose -f compose.cxcxc.yaml logs cxcxc-checker   # 又回到 200
docker compose -f compose.cxcxc.yaml down                 # 收工：兩個容器＋網路一起刪
```

網站一停，十幾秒內就看得出來，不用等同事或客人發現。這就是最簡單的**監控**；之後再把「000」接到通知（Email、Slack），就是**告警**。

## 4. 映像檔做好之後放哪

如果不想馬上上線、而是先存起來：把映像檔 `docker push` 到**映像倉庫**（Docker Hub 或 GitHub 的 GHCR）。要上線的主機再 `docker pull` 下來 `docker run`，就變成網頁應用程式。這跟 12/17 lab 的流程一樣：[[GitHub Actions]] 做映像檔 → 推上倉庫 → 主機拉下來跑。

## 今天踩到的坑

- 照講義的兩段式 Dockerfile，`npm ci` 失敗：少複製 `.npmrc`（跟 12/17 同一個問題）。
- 容器裡 `wget localhost` 失敗：localhost 先被當成 IPv6 的 `::1`，而 nginx 只寫 `listen 80;`（只聽 IPv4）；改打 `127.0.0.1` 就好。用服務名字連就不會遇到。
- 忘了加 `-f compose.cxcxc.yaml`，compose 會用到寫作版的 `compose.yaml`。

## 延伸
- 下一篇：[[容器操作與自己做映像檔：12-20 上課筆記]]
- 概念頁：[[Docker]]・[[Docker Compose]]
