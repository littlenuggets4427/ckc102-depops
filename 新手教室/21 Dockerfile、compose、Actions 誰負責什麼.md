---
tags: [新手教室, devops/docker, devops/ci-cd]
---
ㄋ# 21 Dockerfile、docker compose、Actions：誰負責什麼


## 🧭 一句話記住
> **Dockerfile** 決定映像檔裡**裝什麼**；**docker-compose.yml** 決定容器**怎麼開**；**掛載資料夾**讓資料**不會跟著容器消失**；**deploy.yml** 告訴 Actions **要做哪些事**。

## 🤔 我原本的理解 vs 正確的理解
| 我原本以為                                         | 其實是                                                                                                            |
| --------------------------------------------- | -------------------------------------------------------------------------------------------------------------- |
| 用映像檔開出來的是新容器，刪掉再開資料會不見，所以要掛載資料夾               | ✅ **對**。資料放在電腦的資料夾，用 `-v` 接進容器，換新容器也還在                                                                         |
| 每次開新容器都要打一長串設定很麻煩，所以寫 **Dockerfile**，開映像檔時會跑它 | ❌ 這是 **docker compose** 的工作。Dockerfile 是在 `docker build` **做映像檔**時用的，`-p`、`-v` 它管不到                            |
| Dockerfile 是 Actions 運作時自動跑的                  | ⚠️ 不完全對。**誰執行 `docker build`，誰就跑 Dockerfile**。Actions 只會照 deploy.yml 做事，deploy.yml 裡有寫 `docker build` 那一步才會用到它 |

---

## 1️⃣ 容器、資料、掛載
- `docker run` 用映像檔開出一個**新的容器**。
- 容器只是 `stop` 的話資料還在，`docker start` 開回**同一個舊容器**就好。
- 容器被 `docker rm` **刪掉**、又開了新的容器，裡面改過的資料才會不見。
- 解法：在電腦建一個資料夾，用 `-v 主機資料夾:容器位置` **掛載**進去，資料存在電腦上，不會跟著容器消失。

```bash
# 在 Codespace 終端機
docker run -d --name web -p 8080:80 -v "$PWD/site":/usr/share/nginx/html nginx  # 背景跑、取名 web、主機 8080 → 容器 80、把 site 資料夾掛到 nginx 放網頁的地方
```

## 2️⃣ Dockerfile vs docker compose
| | Dockerfile | docker compose（`docker-compose.yml`） |
|---|---|---|
| 白板上的名字 | 編排檔（映像描述檔） | 多組件編排檔 |
| 什麼時候用 | **做映像檔**：`docker build` | **開容器**：`docker compose up -d` |
| 解決什麼問題 | 環境怎麼裝、程式放什麼進去 | 每次開容器都要打一長串 `-p`、`-v`、`--name` |
| 裡面寫什麼 | `FROM`、`COPY`、`RUN`、`CMD` | port、掛載資料夾、容器名字，可以一次寫好幾個容器 |
| 比喻 | 📝 **食譜**：教你怎麼做出便當 | 📋 **上菜單**：便當放哪一桌、配什麼餐具 |

> [!note] 唯一的例外：CMD
> `CMD` 寫在 Dockerfile 裡，但它是在**每次開容器時**執行（例如啟動網站）。其他的 `FROM`、`COPY`、`RUN` 都只在做映像檔時跑。

### docker-compose.yml 範例
```yaml
services:  # 底下列出每個容器（服務）
  web:  # 服務名字（自己取）
    image: nginx  # 用哪個映像檔
    container_name: web  # 容器名字（= --name）
    ports:  # Port 映射（= -p）
      - "8080:80"  # 主機 8080 → 容器 80
    volumes:  # 資料映射（= -v）
      - ./site:/usr/share/nginx/html  # 這個資料夾裡的 site 掛到容器放網頁的地方
```

```bash
# 在 docker-compose.yml 所在的資料夾打
docker compose up -d     # 一行就等於 docker run -d --name web -p 8080:80 -v ... nginx
docker compose ps        # 看狀態
docker compose down      # 全部關掉並刪除容器（掛載的資料夾還在電腦上）
```

### 三個小細節
1. **要在 yml 所在的資料夾打指令**：`docker compose` 會在目前資料夾找 `docker-compose.yml`，記得先 `cd` 過去。
2. **不一定每次都開新的**：容器還在、設定沒改，`up -d` 會沿用原本那個；改了 yml 的設定，才會刪掉舊的、照新設定重開。
3. **`down` 之後資料還在**：容器被刪了，但掛載的資料夾在電腦上，下次 `up -d` 資料都還在。

## 3️⃣ Dockerfile 和 Actions 的關係
**Dockerfile 是被 `docker build` 用的，誰執行 `docker build`，誰就會跑 Dockerfile 裡的指令。**

| 誰執行 `docker build` | 什麼時候 | 我做過的例子 |
|---|---|---|
| **我自己**，在 Codespace 或電腦上 | 手動打指令的時候 | 3-1、3-2 講義：`docker build -t study-blog:v1 .` |
| **GitHub Actions** | push 之後，workflow 跑到那一步 | 12/17 lab：deploy.yml 裡的 `docker build -f Dockerfile.site ...` |

- Actions **不會自己去找** Dockerfile，只照 `deploy.yml` 的步驟做。
- deploy.yml **有寫** `docker build` → 才會去讀 Dockerfile，照 `FROM`、`COPY`、`RUN` 做出映像檔。
- deploy.yml **沒寫** → repo 裡有 Dockerfile，Actions 也不會碰它。

> [!example] 我踩過的坑
> 12/17 lab 第一次 push 後 Packages 是空的：Dockerfile.site 推上去了，但 deploy.yml 的 steps 還沒換成 `docker build`，Actions 根本沒用到它。

## 4️⃣ 在 deploy.yml 裡做映像檔，要打什麼？
最關鍵的就是一個 `run: docker build` 步驟。前面一定要先 `checkout`，把 repo 的檔案拿下來，Docker 才讀得到 Dockerfile。

### 最精簡版：只做出映像檔
```yaml
jobs:  # 工作清單，可以有好幾個
  build:  # 第一個工作的名字（自己取）
    runs-on: ubuntu-latest  # 借一台 GitHub 的雲端 Linux 電腦（裡面有 Docker）
    steps:  # 由上往下依序做的步驟，一個 - 就是一步
      - uses: actions/checkout@v7                  # ① 先把 repo 的檔案拿下來
      - name: 用 Docker 建置映像檔  # 步驟名字，只是給人看的
        run: docker build -t study-blog:latest .   # ② 照 Dockerfile 做出映像檔
```

`docker build` 這一行跟在 Codespace 手動打的**一模一樣**：

| 部分 | 意思 |
|---|---|
| `docker build` | 照 Dockerfile 做映像檔 |
| `-t study-blog:latest` | 取名字和版本（tag） |
| `.` | 用目前資料夾當材料，**不能漏打** |
| `-f Dockerfile.site` | （選用）不用預設的 `Dockerfile`、改用別份時才加 |

> [!warning] 只做到這步，映像檔會消失
> Actions 跑完，那台雲端機器就關掉了，映像檔也跟著不見。所以實際上一定會接著**推到映像倉庫**存起來。

### 實用版：做出來再推到 GHCR（12/17 lab 用的）
```yaml
permissions:  # 權限清單：這個 workflow 可以做哪些事
  contents: read  # 可以讀 repo 的檔案（checkout 要用）
  packages: write                # 允許推映像檔

jobs:  # 工作清單，可以有好幾個
  build:  # 第一個工作的名字（自己取）
    runs-on: ubuntu-latest  # 借一台 GitHub 的雲端 Linux 電腦（裡面有 Docker）
    steps:  # 由上往下依序做的步驟，一個 - 就是一步
      - uses: actions/checkout@v7  # 把 repo 的檔案下載到這台雲端電腦

      - name: 登入 GHCR  # 步驟名字，只是給人看的
        run: echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u ${{ github.actor }} --password-stdin  # 登入 GHCR：密碼用 GitHub 自動產生的 token，不會印在紀錄上

      - name: 用 Docker 建置映像檔  # 步驟名字，只是給人看的
        run: docker build -f Dockerfile.site -t ghcr.io/littlenuggets4427/study-blog:latest .  # 照 Dockerfile.site 做映像檔，名字開頭寫倉庫位址

      - name: 推送映像檔到 GHCR  # 步驟名字，只是給人看的
        run: docker push ghcr.io/littlenuggets4427/study-blog:latest  # 推到 GHCR
```

| 步驟 | 在做什麼 |
|---|---|
| `checkout` | 把 repo 的檔案拿到雲端機器上 |
| `docker login` | 登入映像倉庫，密碼用內建的 `secrets.GITHUB_TOKEN`，不寫死 |
| `docker build` | 照 Dockerfile 做出映像檔 |
| `docker push` | 推上倉庫存起來，主機之後才能 `docker pull` |

### 🔍 逐行解說：每一行在幹嘛
```yaml
permissions:                     # 這個 workflow 可以做哪些事（權限清單）
  contents: read                 # 可以「讀」repo 的檔案（checkout 要用）
  packages: write                # 可以「寫」Packages＝把映像檔推到 GHCR

jobs:                            # 底下是要做的工作，可以有好幾個（build、test、deploy）
  build:                         # 這個工作的名字，自己取，Actions 頁面會顯示它
    runs-on: ubuntu-latest       # 借一台 GitHub 的雲端 Linux 電腦來跑（已經裝好 Docker）
    steps:                       # 這台電腦要「依序」做的步驟，一個 - 就是一步
      - uses: actions/checkout@v7          # 用別人寫好的工具：把我的 repo 檔案下載到這台電腦
                                           # 沒這步，電腦是空的，找不到 Dockerfile

      - name: 登入 GHCR                     # 這一步的名字，Actions 頁面會顯示（中文也可以）
        run: echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u ${{ github.actor }} --password-stdin  # 登入 GHCR：密碼用 GitHub 自動產生的 token，不會印在紀錄上
                                           # run：在終端機打這行指令（跟自己在 Codespace 打的一樣）

      - name: 用 Docker 建置映像檔  # 步驟名字，只是給人看的
        run: docker build -f Dockerfile.site -t ghcr.io/littlenuggets4427/study-blog:latest .  # 照 Dockerfile.site 做映像檔，名字開頭寫倉庫位址

      - name: 推送映像檔到 GHCR  # 步驟名字，只是給人看的
        run: docker push ghcr.io/littlenuggets4427/study-blog:latest  # 推到 GHCR
```

#### YAML 的結構
| 寫法 | 意思 |
|---|---|
| `permissions:` | 權限清單。預設權限很少，要推映像檔就得自己加 `packages: write` |
| `jobs:` | 工作清單。一個 workflow 可以有好幾個 job，例如 build、test、deploy |
| `build:` | job 的名字，自己取 |
| `runs-on: ubuntu-latest` | 用哪種電腦跑。`ubuntu-latest` 是最新版的 Ubuntu Linux，裡面已經有 Docker |
| `steps:` | 這個 job 的步驟，**由上往下一步一步做**，前一步失敗後面就不做 |
| `-`（減號） | 一個步驟的開頭。每個 `-` 就是一步 |
| `uses:` | 用別人寫好的工具（action），`@v7` 是版本 |
| `name:` | 步驟的名字，只是給人看的，Actions 頁面會顯示 |
| `run:` | 直接在那台電腦的終端機**打這行指令** |
| `${{ ... }}` | 讓 GitHub 幫你**填入一個值**，執行時才換成真的內容 |

#### 登入那一行拆開看
`echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u ${{ github.actor }} --password-stdin`

| 部分 | 意思 |
|---|---|
| `secrets.GITHUB_TOKEN` | GitHub **每次自動產生**的臨時密碼，跑完就失效，不用自己建 |
| `echo "…"` | 把這個密碼印出來 |
| `\|`（直線） | 管線：把左邊印出來的東西，**直接交給右邊**的指令 |
| `docker login ghcr.io` | 登入 GHCR 這個映像倉庫 |
| `-u ${{ github.actor }}` | 帳號（user）＝觸發這次 workflow 的人，也就是我 littlenuggets4427 |
| `--password-stdin` | 密碼從管線讀進來，**不會出現在畫面和紀錄上**，比較安全 |

#### 建置那一行拆開看
`docker build -f Dockerfile.site -t ghcr.io/littlenuggets4427/study-blog:latest .`

| 部分 | 意思 |
|---|---|
| `docker build` | 照 Dockerfile 做映像檔 |
| `-f Dockerfile.site` | **f＝file**，指定用哪一份 Dockerfile；不寫就用預設的 `Dockerfile` |
| `-t` | **t＝tag**，幫映像檔取名字 |
| `ghcr.io` | 倉庫位址：要推到 GHCR（Docker Hub 的話不用寫這段） |
| `littlenuggets4427` | 我的帳號，映像檔放在我名下 |
| `study-blog` | 映像檔名稱 |
| `:latest` | 版本標籤，`latest`＝最新版；也可以寫 `:v1`、`:v2` |
| `.`（最後那個點） | 材料資料夾＝**目前這個資料夾**（repo 根目錄），Dockerfile 裡的 `COPY` 就是從這裡複製 |

#### 推送那一行
`docker push ghcr.io/littlenuggets4427/study-blog:latest`
- 把剛剛做好、叫這個名字的映像檔推上去。**名字要跟 build 時 `-t` 取的一模一樣**。
- Docker 看名字開頭的 `ghcr.io` 就知道要推到 GHCR。

- 要推上倉庫的話，映像檔名字的**開頭要寫倉庫位址**（例如 `ghcr.io/帳號/名稱`），`docker push` 才知道要推去哪。
- `packages: write` 和 Dockerfile 裡的 `LABEL org.opencontainers.image.source=…` 漏掉的話，推送會被拒絕（`denied`）。完整 deploy.yml 見 [[19 Docker lab 從 Actions 到主機上線]]。

> [!tip] 一句話
> deploy.yml 裡只要寫 `run: docker build -t 名字 .`，Actions 就會照 Dockerfile 做出映像檔；想留下來，再接 `docker login` ＋ `docker push`。

## 🗺️ 四個檔案怎麼串起來
```mermaid
flowchart TD
  Y[deploy.yml<br>Actions 的工作清單] -->|其中一步| B[docker build]
  B -->|照著做| F[Dockerfile<br>做映像檔的食譜：FROM COPY RUN CMD]
  F --> I[映像檔]
  I -->|docker push / pull| H[主機]
  C[docker-compose.yml<br>開容器的上菜單：port、掛載、名字] -->|docker compose up -d| K[容器]
  H --> K
  K <-->|-v 掛載| D[(電腦上的資料夾<br>資料不會不見)]
```

| 檔案 | 誰讀它 | 在哪個時間點 |
|---|---|---|
| `deploy.yml` | GitHub Actions | push 之後 |
| `Dockerfile` | `docker build` | 做映像檔時 |
| `docker-compose.yml` | `docker compose` | 開容器時 |
| 掛載的資料夾 | 容器 | 容器跑的時候一直讀寫 |

---

## ✏️ 小測驗

> [!question]- 想要每次開容器都不用重打 `-p 8080:80 -v ...`，要寫在哪個檔案？
> `docker-compose.yml`，之後 `docker compose up -d` 就好。Dockerfile 管不到 `-p`、`-v`。

> [!question]- Dockerfile 什麼時候會被執行？
> 有人執行 `docker build` 的時候，不管是自己手動打，還是 Actions 照 deploy.yml 跑到那一步。

> [!question]- repo 裡有 Dockerfile，push 之後 Actions 一定會做映像檔嗎？
> 不一定。要 deploy.yml 裡有寫 `docker build` 那一步才會。

> [!question]- `docker compose down` 之後，掛載資料夾裡的檔案還在嗎？
> 還在。被刪的是容器，資料夾在電腦上。

> [!question]- 容器 `stop` 了，資料會不見嗎？
> 不會。`docker start` 開回同一個容器就在；要 `rm` 刪掉又開新的才會不見（沒掛載的話）。

> [!question]- 在 deploy.yml 裡做映像檔，最少要哪兩個步驟？為什麼通常還要再加兩步？
> `actions/checkout`（拿檔案）＋ `run: docker build -t 名字 .`（做映像檔）。Actions 的機器跑完就關掉，映像檔會消失，所以還要 `docker login` ＋ `docker push` 存到倉庫。

---
上一篇 ← [[20 白板總整理 Git 到 Docker]]｜下一篇 → [[22 指令與參數總整理]]｜回 [[00 新手教室目錄|目錄]]
相關概念：[[Docker]]・[[GitHub Actions]]
