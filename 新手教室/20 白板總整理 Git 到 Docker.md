---
tags: [新手教室, devops/git, devops/ci-cd, devops/docker]
---
# 20 白板總整理：從 Git 到 Docker

> 老師下課前畫的完整流程圖，我重畫成比較好讀的版本。
> **六個階段，照數字和箭頭一路走**：Git 管版本 → GitHub 自動化 → Docker 打包和運行。

![[插圖 完整流程 Git 到 Docker.png]]

## 🧭 一句話記住
> **寫程式 → commit 存版本 → push 到 GitHub → Actions 測試、做映像檔、推上倉庫 → 主機 pull 下來 run 成容器 → 外人從 port 連進來**

## 🗺️ 六個階段總覽
| 階段  | 名稱           | 在幹嘛                        | 代表指令                                     | 在哪裡做                |
| --- | ------------ | -------------------------- | ---------------------------------------- | ------------------- |
| 1   | 專案初始化        | 讓專案可追蹤、可自動化、可打包、不外流        | `git init`、寫 `.gitignore`                | 自己電腦／Codespace      |
| 2   | 樹狀 commit＋協作 | 存版本、開分支、合併                 | `git commit`、`git switch -c`、`git merge` | 自己電腦／Codespace      |
| 3   | 遠端儲存庫 → 自動化  | 推上 GitHub，機器人自動測試、建置、儲存、部署 | `git push`、`deploy.yml`                  | GitHub              |
| 4   | 編排檔 → 映像檔    | 用 Dockerfile 把程式和環境做成映像檔   | `docker build`                           | Actions 或 Codespace |
| 5   | 容器映像倉庫       | 存放映像檔，給主機拿                 | `docker push`、`docker pull`              | Docker Hub／GHCR     |
| 6   | 容器運行・檢測・管理   | 開成容器、接 port、查問題、開關刪        | `docker run`、`logs`、`exec`、`stop`        | 主機                  |

> [!tip] 三種顏色三件事
> 🟣🔵 **Git**（階段 1～2）：管版本　🔷 **GitHub**（階段 3）：自動化　🟢 **Docker**（階段 4～6）：打包和運行

---

## 階段 1：專案初始化（準備）

**在幹嘛**：一個專案一開始就要具備四種能力，老師白板左下角的四個框框：

| 能力        | 怎麼做到                         | 白話                               |
| --------- | ---------------------------- | -------------------------------- |
| 📷 可追蹤    | `git init` 產生 `.git`         | 每次修改都有紀錄，改壞了退得回去                 |
| 🤖 可自動化   | 放上 GitHub                    | 機器人才能幫你自動測試、部署                   |
| 📦 可打包成容器 | 寫 `Dockerfile`               | 任何電腦都能開出一樣的環境                    |
| 🔒 避免敏感資料 | `.gitignore`、`.dockerignore` | 密碼、`.env`、`node_modules` 不上傳、不打包 |

```bash
# 在專案資料夾的終端機（PowerShell 或 Codespace）
git init                         # 開始追蹤，產生 .git
git remote add origin https://github.com/帳號/專案.git   # 接上 GitHub
```

`.gitignore`（不上傳 GitHub）和 `.dockerignore`（不送進映像檔）寫法一樣，一行一個：
```
# 裝好的套件（很大，要用時再裝）
node_modules
# 建好的網站（會自己重建）
public
# 放密碼的設定檔，絕對不能外流
.env
```

> [!warning] .gitignore 只擋「還沒被追蹤」的檔案
> 已經 commit 上去的密碼，加進 .gitignore 也不會消失，要換掉密碼。見 [[從 Git 到自動部署：12-16 上課筆記]]。

---

## 階段 2：樹狀 commit 管理＋協作（版本）

**在幹嘛**：每次 commit 是一個節點，連成一棵樹。主線 `main` 放穩定版本，要改東西就開**分支**在旁邊改，改好用 **PR** 請組員看過，再 **merge** 回主線。大家各改各的分支，所以好協作。

```bash
# 在專案資料夾的終端機
git switch -c add-feature        # 開分支並切過去
git add .                        # 放進暫存區
git commit -m "新增功能"          # 存成一個節點
git push -u origin add-feature   # 把分支推上 GitHub → 到網頁發 PR
# PR 在 GitHub 合併之後：
git switch main  # 切回 main 分支
git pull                         # 拿回合併後的 main
git branch -d add-feature        # 刪掉用完的分支
```

細節：[[Git 常用指令]]、[[Branch 分支]]、[[小組協作與 PR]]

---

## 階段 3：遠端儲存庫 → 自動化（CI/CD）

**在幹嘛**：`git push` 到 GitHub（遠端儲存庫）後，[[GitHub Actions]] 照 `.github/workflows/*.yml` 自動一關一關跑。前一關沒過，後面就不會上線。

| 白板上的字 | 在 workflow 裡   | 做什麼                         |
| ----- | -------------- | --------------------------- |
| 測試    | `test` job     | 檢查有沒有壞掉，例如每篇文章都有 title、date |
| 編譯    | `docker build` | 把程式建好，做成映像檔（就是階段 4）         |
| 儲存    | `docker push`  | 把映像檔推到容器映像倉庫（就是階段 5）        |
| 佈署    | `deploy` job   | 更新網站，或通知主機拉新版               |

```yaml
# .github/workflows/deploy.yml 的重點（完整版見 19）
permissions:  # 權限清單：這個 workflow 可以做哪些事
  packages: write                      # 允許推映像檔
jobs:  # 工作清單，可以有好幾個
  build:  # 第一個工作的名字（自己取）
    steps:  # 由上往下依序做的步驟，一個 - 就是一步
      - uses: actions/checkout@v7  # 把 repo 的檔案下載到這台雲端電腦
      - run: echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u ${{ github.actor }} --password-stdin  # 登入 GHCR：密碼用 GitHub 自動產生的 token
      - run: docker build -t ghcr.io/帳號/專案:latest .  # 照 Dockerfile 做映像檔並取名
      - run: docker push ghcr.io/帳號/專案:latest  # 推到 GHCR
```

### 🔑 身份認證：Secrets / Action variable
推映像檔到倉庫要**登入**，但帳號密碼**絕對不能寫在程式裡**（repo 公開，大家都看得到）。
- 放在 GitHub repo → **Settings → Secrets and variables → Actions**
- workflow 裡用 `${{ secrets.名稱 }}` 取用；一般設定值用 `${{ vars.名稱 }}`
- 推到 GHCR 可以直接用內建的 `secrets.GITHUB_TOKEN`，不用自己建
- 推到 Docker Hub 要自己建 `DOCKERHUB_USERNAME`、`DOCKERHUB_TOKEN` 兩個 Secrets

---

## 階段 4：編排檔 → 映像檔（打包）

**在幹嘛**：把**程式＋基底映像**照 **Dockerfile**（映像描述檔、編排檔）組裝成**映像檔**。白板右上角的四個步驟：

| 要做的事 | 指令 | 例子 | 什麼時候跑 |
|---|---|---|---|
| 選基底 | `FROM` | `FROM node:22-slim` | 一開始 |
| 植入程式 | `COPY` | `COPY . .` | 做映像檔時 |
| 額外指令 | `RUN` | `RUN npm ci` | **做映像檔時**跑一次 |
| 執行程式碼 | `CMD` | `CMD ["npx","quartz","build","--serve"]` | **每次開容器時**跑 |

```dockerfile
# 基底：Node 22 精簡版
FROM node:22-slim
# 之後的指令都在這個資料夾裡做（沒有就自動建）
WORKDIR /usr/src/app
# 先只複製套件清單和設定（沒改就能吃快取）
COPY package.json package-lock.json .npmrc ./
# 照 lock 檔嚴格安裝套件
RUN npm ci
# 把整個專案複製進去（.dockerignore 列的不會進來）
COPY . .
# 每次開容器時執行：建置網站並開預覽伺服器
CMD ["npx", "quartz", "build", "--serve"]
```

```bash
# 在 Codespace 終端機（或交給 Actions 做）
docker build -t study-blog:v1 .                     # 照 Dockerfile 做映像檔
docker build -f Dockerfile.site -t study-blog:v2 .  # 指定另一份 Dockerfile
docker images                                       # 看做出來的映像檔
```

> [!tip] 瘦身三招（3-2 學的）
> `.dockerignore` 不送多餘檔案；少變動的步驟放前面吃快取；兩段式建置只留成品。study-blog：1.53GB → 105MB。

---

## 階段 5：容器映像倉庫（存放）

**在幹嘛**：映像檔做好要放在大家拿得到的地方，主機要用時再拉下來。就像便利商店的冷凍櫃。

```bash
# 推上去（通常是 Actions 自動做）
docker login ghcr.io  # 登入 GHCR（會問帳號和 token）
docker push ghcr.io/littlenuggets4427/study-blog:latest  # 把映像檔推上 GHCR，名字要跟 build 時一樣

# 主機拉下來
docker pull ghcr.io/littlenuggets4427/study-blog:latest  # 從 GHCR 把映像檔拉下來
```

| 倉庫 | 映像檔名字長這樣 | 登入 |
|---|---|---|
| Docker Hub | `帳號/名稱:版本` | Docker Hub 帳號＋token |
| GHCR（GitHub） | `ghcr.io/帳號/名稱:版本` | Actions 內建 `GITHUB_TOKEN` |

> GHCR 預設 Private，要讓主機免登入拉，到 Packages → Package settings 改成 Public。

---

## 階段 6：容器運行・檢測・管理（上線）

**在幹嘛**：用映像檔開出容器，接上資料和 port，有問題就查，不用就關。

### ▶️ 運行：兩種映射
```bash
# 在主機（這門課是 Codespace）
# -d：背景跑　--name web：取名 web
# -p 8080:80：Port 映射，主機 8080 → 容器 80
# -v …：資料映射，把 site 資料夾掛到 nginx 放網頁的地方
# nginx：用哪個映像檔（\ 代表指令還沒完，接下一行）
docker run -d --name web \
  -p 8080:80 \
  -v "$PWD/site":/usr/share/nginx/html \
  nginx
```
| 參數 | 白板上的字 | 意思 |
|---|---|---|
| `-d` | | 在背景跑 |
| `--name web` | | 取名字，之後用名字操作 |
| `-p 8080:80` | **Port 映射** | 主機 8080 → 容器 80，外人連主機就進得來 |
| `-v 主機:容器` | **資料映射** | 資料放在主機，換容器也不會不見 |

### 🔍 檢測
```bash
docker ps                 # 有沒有在跑（-a 連停掉的也看）
docker logs web           # 看紀錄，-f 會一直追著看（Ctrl+C 離開）
docker exec -it web bash  # 進入容器；nginx 這類精簡映像檔沒有 bash，改用 sh
```

### ⏯️ 關／開／刪
```bash
docker stop web     # 關：停下來，設定都還在
docker start web    # 開：用原本的設定開回來
docker rm web       # 刪：要先 stop，或用 docker rm -f web 直接刪
```

### 🧩 多組件編排檔：docker compose
網站＋資料庫這種**好幾個容器**的專案，一個一個 `docker run` 太麻煩。寫一份 `docker-compose.yml` 把全部定義好：

```yaml
services:  # 底下列出每個容器（服務）
  web:  # 服務名字（自己取）
    build: .  # 不用現成映像檔，用這個資料夾的 Dockerfile 自己做
    ports:  # Port 映射（= -p）
      - "8080:80"  # 主機 8080 → 容器 80
  db:  # 第二個服務：資料庫
    image: mysql:8  # MySQL 8 的映像檔
    environment:  # 環境設定
      MYSQL_ROOT_PASSWORD: ${DB_PASSWORD}   # 密碼從 .env 讀，不寫死
```

```bash
docker compose up -d      # 全部開起來
docker compose ps         # 看狀態
docker compose logs       # 看全部的紀錄
docker compose down       # 全部關掉並刪除
```

---

## 📋 指令速查（照階段）
| 階段 | 指令 |
|---|---|
| 1 初始化 | `git init`、`git remote add origin 網址` |
| 2 版本 | `git add .`、`git commit -m`、`git switch -c`、`git merge`、`git pull` |
| 3 自動化 | `git push` → Actions 跑 `deploy.yml` |
| 4 打包 | `docker build -t 名字:版本 .`、`docker images` |
| 5 倉庫 | `docker login`、`docker push`、`docker pull` |
| 6 運行 | `docker run -d -p -v`、`docker ps`、`logs`、`exec -it`、`stop`、`start`、`rm`、`docker compose up -d` |

## 🧪 我做過的對照
| 階段 | 我在哪裡做過 |
|---|---|
| 1～3 | study-blog：.gitignore、分支 PR、Actions build→test→deploy（[[16 Git 常用指令]]、[[17 小組協作與 PR]]） |
| 4～6 | Docker 講義 1-1～3-2（[[18 Docker 是什麼（容器）]]） |
| 3＋4＋5＋6 串起來 | 老師的 lab（[[19 Docker lab 從 Actions 到主機上線]]） |

## 📷 老師的原始白板
> [!note]- 點開看原始照片
> ![[白板 Git 到 Docker 總整理.jpg]]

---

## ✏️ 小測驗

> [!question]- `.gitignore` 和 `.dockerignore` 差在哪？
> `.gitignore` 擋的是**上傳到 GitHub**；`.dockerignore` 擋的是**送進映像檔**。寫法一樣。

> [!question]- 登入映像倉庫的密碼要放哪裡？
> GitHub repo 的 **Secrets**，workflow 用 `${{ secrets.名稱 }}` 取用，絕對不寫在程式碼裡。

> [!question]- Dockerfile 的 `RUN` 和 `CMD` 差在哪？
> `RUN` 在**做映像檔時**跑一次（例如裝套件）；`CMD` 在**每次開容器時**跑（例如啟動網站）。

> [!question]- 資料映射和 Port 映射各是哪個參數？
> 資料映射 `-v 主機:容器`；Port 映射 `-p 主機:容器`。冒號左邊都是主機。

> [!question]- `docker run` 和 `docker start` 差在哪？
> `run` 每次開一個**新的**容器；`start` 把停掉的**舊**容器用原本的設定開回來。

> [!question]- 什麼時候要用 docker compose？
> 專案有好幾個容器（例如網站＋資料庫）要一起開、一起關的時候。

---
上一篇 ← [[19 Docker lab 從 Actions 到主機上線]]｜下一篇 → [[21 Dockerfile、compose、Actions 誰負責什麼]]｜回 [[00 新手教室目錄|目錄]]
