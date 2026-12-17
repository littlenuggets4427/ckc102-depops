---
tags: [新手教室, devops/docker, devops/ci-cd]
---
# 19 Docker lab：從 GitHub Actions 到主機上線

> 老師的 lab：**把 GitHub Actions 的 build 換成 Docker → 做出映像檔 → 主機用 container 開起來、接上 port → 讓外部的人連進來。**
> 老師說很多小公司都這樣做。我用自己的 **study-blog** repo 實作，主機用 **Codespace**。

![[Docker lab 流程圖.png]]

## 🧭 一句話記住
> **push → Actions 用 `docker build` 做出映像檔 → `docker push` 到映像倉庫 → 主機 `docker pull` → `docker run -p` → 連接埠設 Public → 外部連進來**

## 🗺️ 白板對照：誰在做什麼
| 老師白板 | 在 lab 裡是 | 做什麼 |
|---|---|---|
| 小人＋電腦＋dockerfile | 我的電腦（Codespace） | 寫文章、`Dockerfile.site`、`deploy.yml` |
| GitHub | study-blog repo | 收到 push，觸發 Actions |
| Action → test、build | [[GitHub Actions]] | build 跑 `docker build`、test 檢查 title/date、deploy 更新 Pages |
| Image | 映像檔 `study-blog:latest` | 只有 nginx＋建好的網頁，約 100MB |
| Docker hub | 映像倉庫 | 老師畫 Docker Hub，我用 **GHCR**（GitHub 自己的倉庫） |
| 右下的主機 | 主機（伺服器） | `docker pull` 拉下來、`docker run` 開成 container |
| 下面的小人 | 外部使用者 | 用瀏覽器連主機的 port |

> [!tip] 為什麼小公司愛這樣做
> - 寫完 push，test → build → 推上倉庫**全部自動**，不用人手動打包。
> - 主機**不用裝 Node、套件**，只要有 Docker，`pull` ＋ `run` 就上線。
> - 映像檔在哪台機器都跑得一樣；要換主機、加主機、退回舊版，都只是換一個映像檔。

---

## 🛠️ 實作步驟

> 所有操作都在 Codespace 網頁（`expert-barnacle-...github.dev`）裡做。
> **新增檔案**：左邊檔案總管點專案名稱 → 📄+ → 打檔名 → 中間編輯區貼內容 → Ctrl+S。
> **打指令**：右上角第三個小方塊圖示（切換面板）→ 下方「終端機」分頁 → 點一下黑色區域再打。

### 第 0 步：打開終端機
看到 `@littlenuggets4427 ➜ /workspaces/study-blog (main) $` 就可以打字了。

### 第 1 步：新增 `.dockerignore`（根目錄）
不要送給 Docker 的東西，寫法跟 `.gitignore` 一樣。
```
node_modules
public
.git
.quartz
.quartz-cache
```

### 第 2 步：新增 `Dockerfile.site`（根目錄）
兩段式建置：第一段用 Node 建網站，第二段只把網頁放進小小的 nginx。
```dockerfile
FROM node:22-slim AS build
RUN apt-get update && apt-get install -y git && rm -rf /var/lib/apt/lists/*
WORKDIR /usr/src/app
COPY package.json package-lock.json .npmrc ./
RUN npm ci
COPY . .
RUN npx quartz plugin install && npx quartz build

FROM nginx:alpine
COPY --from=build /usr/src/app/public /usr/share/nginx/html
LABEL org.opencontainers.image.source=https://github.com/littlenuggets4427/study-blog
```
| 這一行 | 為什麼 |
|---|---|
| `.npmrc` | 裡面有 `legacy-peer-deps=true`，少了它 `npm ci` 會說 lock 檔對不上（3-2 踩過） |
| `git`＋`npx quartz plugin install` | study-blog 有用外掛（quartz.lock.json），原本的 workflow 也有這步 |
| `LABEL org.opencontainers.image.source=…` | 告訴 GHCR「這個映像檔屬於 study-blog」，Actions 才有權限推送（見下方踩坑 2） |

### 第 3 步：先在 Codespace 試建、試跑
在 **Codespace 終端機**：
```bash
docker build -f Dockerfile.site -t study-blog:test .
docker run -d --name test -p 8080:80 study-blog:test
```
連接埠分頁 → 8080 → 🌐 打開，看到部落格就代表 Dockerfile 沒問題。收掉：
```bash
docker rm -f test
```

### 第 4 步：改 `.github/workflows/deploy.yml`
**最不會出錯的改法：Ctrl+A 全選 → Delete → 在第 1 行開頭貼上完整內容 → Ctrl+S。**
```yaml
name: Deploy Quartz site to GitHub Pages

on:
  push:
    branches:
      - main

permissions:
  contents: read
  pages: write
  id-token: write
  packages: write

concurrency:
  group: "pages"
  cancel-in-progress: false

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - name: 登入 GHCR
        run: echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u ${{ github.actor }} --password-stdin
      - name: 用 Docker 建置映像檔
        run: docker build -f Dockerfile.site -t ghcr.io/littlenuggets4427/study-blog:latest .
      - name: 推送映像檔到 GHCR
        run: docker push ghcr.io/littlenuggets4427/study-blog:latest
      - name: 從映像檔取出網頁給 GitHub Pages
        run: |
          docker create --name tmp ghcr.io/littlenuggets4427/study-blog:latest
          docker cp tmp:/usr/share/nginx/html ./public
          docker rm tmp
      - name: Upload artifact
        uses: actions/upload-pages-artifact@v5
        with:
          path: public

  test:
    needs: build
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - name: 每篇都要有 title 和 date
        run: |
          find content -name '*.md' | while read -r f; do
            grep -q '^title:' "$f" || { echo "缺 title：$f"; exit 1; }
            grep -q '^date:' "$f" || { echo "缺 date：$f"; exit 1; }
          done

  deploy:
    needs: test # 原本是 build
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    runs-on: ubuntu-latest
    steps:
      - name: Deploy to GitHub Pages
        id: deployment
        uses: actions/deploy-pages@v5
```
| 改了什麼 | 意思 |
|---|---|
| `packages: write` | 允許推映像檔到 GHCR |
| 原本的 setup-node、cache、`npm ci`、`quartz build` | 全部搬進 Dockerfile.site，workflow 只剩一行 `docker build` |
| `docker login ghcr.io` | 用 GitHub 自動給的 `GITHUB_TOKEN` 登入，不用自己設密碼 |
| `docker push` | 映像檔放上 GHCR，主機才拉得到 |
| `docker create` → `docker cp` | 從映像檔把網頁拿出來，GitHub Pages 照常更新 |

### 第 5 步：commit、push
在 **Codespace 終端機**：
```bash
git add .dockerignore Dockerfile.site .github/workflows/deploy.yml
git commit -m "build 改用 Docker 建置映像檔"
git push
```

### 第 6 步：看 Actions
`github.com/littlenuggets4427/study-blog/actions` → 最新那一筆。build 裡要看到全部綠勾：
```
✅ 登入 GHCR
✅ 用 Docker 建置映像檔
✅ 推送映像檔到 GHCR
✅ 從映像檔取出網頁給 GitHub Pages
✅ Upload artifact
```
test、deploy 也要綠勾。

### 第 7 步：把映像檔設成 Public
GitHub 頭像 → Your profile → **Packages** → study-blog → **Package settings** → 最下面 **Change visibility** → **Public**。
（GHCR 預設 Private，不設的話主機要先登入才能拉。）

### 第 8 步：主機把映像檔開成 container
在 **Codespace 終端機**（這裡 Codespace 就是主機）：
```bash
docker pull ghcr.io/littlenuggets4427/study-blog:latest
docker run -d --name web -p 8080:80 ghcr.io/littlenuggets4427/study-blog:latest
docker ps
```
看到 web 是 **Up**、PORTS 是 **8080->80**。主機完全沒有 build，拉下來就跑。

### 第 9 步：讓外部的人連進來
連接埠分頁 → 8080 按右鍵 → **連接埠可見度 → Public** → 複製轉送位址 → **無痕視窗**（Ctrl+Shift+N）打開。
不用登入也看得到部落格 = 外部連得進來 ✅。展示完記得改回 **Private**。

---

## 🕳️ 我踩過的坑
| 狀況 | 原因 | 解法 |
|---|---|---|
| Actions 綠勾，但 Packages 是空的 | `deploy.yml` 只加了 `packages: write`，build 的 steps 沒換掉，跑的還是舊的 `npm ci` | 把 build 的 steps 換成 docker 那幾步 |
| 貼上 YAML 後一堆紅色波浪線 | 編輯器貼上時自動多加空格，縮排跑掉 | Ctrl+A 全選刪掉，在空白檔第 1 行開頭貼上完整內容 |
| `推送映像檔到 GHCR` 失敗：`error from registry: denied` | GHCR 不知道映像檔屬於哪個 repo，不讓 `GITHUB_TOKEN` 建新 package | Dockerfile.site 最後加 `LABEL org.opencontainers.image.source=https://github.com/littlenuggets4427/study-blog` |
| 找不到終端機 | 面板被收起來了 | 右上角第三個小方塊（切換面板），或 ≡ → 終端機 → 新增終端 |

> [!note] 看 Actions 錯誤的方法
> 點進失敗的那一筆 → 點紅叉的 job → 點紅叉的步驟展開 → **捲到最下面**看最後幾行，`error` 那行就是原因。前面一大堆 `Waiting`、`Pushed` 是正常的進度。

## 🔁 GHCR 和 Docker Hub
| | GHCR（我用的） | Docker Hub（老師白板） |
|---|---|---|
| 是誰的 | GitHub | Docker 公司 |
| 映像檔名字 | `ghcr.io/帳號/名稱` | `帳號/名稱` |
| Actions 登入 | 用內建的 `GITHUB_TOKEN`，不用另外設 | 要先註冊、建 token，存到 repo 的 Secrets |
| 角色 | 一樣：放映像檔讓主機拉下來 | 一樣 |


## ✏️ 小測驗

> [!question]- 這個 lab 裡，映像檔是在哪裡 build 的？
> 在 **GitHub Actions** 的雲端機器上（`docker build`）。主機只負責 `docker pull` 和 `docker run`，不用 build。

> [!question]- `-p 8080:80` 的 8080 和 80 各是誰的？
> 冒號左邊 **8080 是主機**，右邊 **80 是容器**（nginx 在容器裡用 80 送網頁）。

> [!question]- 為什麼 workflow 要加 `packages: write`？
> 讓 GitHub Actions 有權限把映像檔推到 GHCR。

> [!question]- 推送時出現 `denied`，最可能要補什麼？
> 在 Dockerfile 加 `LABEL org.opencontainers.image.source=https://github.com/帳號/repo`，把映像檔跟 repo 連起來。

> [!question]- 主機已經 `docker run` 了，可是同學連不進來，要檢查什麼？
> Codespace 的連接埠 8080 可見度要設成 **Public**；而且 Codespace 要開著。

> [!question]- 為什麼很多小公司這樣做？
> 從 push 到映像檔全自動；主機只要有 Docker，pull ＋ run 就上線，換主機、加主機、退回舊版都只是換映像檔。

---
相關概念：[[Docker]]・[[GitHub Codespaces]]・[[GitHub Actions]]・[[CI-CD|CI/CD]]・[[DevOps]]
上一篇 ← [[18 Docker 是什麼（容器）]]｜回 [[00 新手教室目錄|目錄]]
