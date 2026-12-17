---
tags: [新手教室, devops/docker]
---
# 18 Docker 是什麼（容器）

> 📖 下面的內容來自概念頁 [[Docker]]（網站上也看得到）。改內容時改概念頁就好，這裡會自動同步。
> 讀完這篇，再做 [[19 Docker lab 從 Actions 到主機上線]]。

![[Docker]]

## 🍱 用便當店來想
| Docker | 便當店 | 說明 |
|---|---|---|
| Dockerfile | 📝 食譜 | 寫清楚要什麼材料、怎麼做 |
| image 映像檔 | 🍱 冷凍便當 | 照食譜做好的成品，可以複製很多份 |
| container 容器 | 🔥 加熱好的便當 | 正在用的那一份，吃完（用完）就收掉 |
| 映像倉庫 | 🏪 便利商店冷凍櫃 | 做好的便當放這裡，誰要就拿 |
| `-p 8080:80` | 🚪 店門口的窗口 | 客人從窗口（port）拿到便當 |
| `-v` 掛載 | 🧺 自備餐具 | 東西放在自己身上，換一份便當也還在 |

## 🔁 生命週期一張圖
```mermaid
flowchart LR
  P[docker pull<br>下載映像檔] --> R[docker run<br>開成容器]
  R --> U[Up 正在跑]
  U -->|docker stop| S[Exited 停下來]
  S -->|docker start| U
  S -->|docker rm| X[刪掉]
  U -->|docker rm -f| X
```

## 🛠️ 我跟著講義做過的
| 講義 | 做了什麼 |
|---|---|
| 1-1 | pull、images、run、ps、ps -a、rm |
| 1-2 | `run -d --name web -p 8080:80 nginx`，用 Codespaces 連接埠打開網頁；stop / start |
| 2-1 | `docker logs`、`docker exec -it web sh` 進容器改首頁 |
| 2-2 | 刪掉重開首頁就不見 → 用 `-v` 掛載 site 資料夾 |
| 3-1 | 看 Dockerfile，`docker build -t study-blog:v1 .`，用自己的映像檔跑部落格 |
| 3-2 | 快取、`.dockerignore`、兩段式建置：1.53GB → 105MB |

## ✏️ 小測驗

> [!question]- image 和 container 差在哪？
> image 是模板（冷凍便當），container 是用它開起來、正在跑的那一台（加熱好的便當）。一個 image 可以開很多個 container。

> [!question]- `docker ps` 看不到剛剛跑完的容器，它被刪掉了嗎？
> 不一定，可能只是停了。打 `docker ps -a` 才看得到停掉的。

> [!question]- `docker run` 和 `docker start` 差在哪？
> `run` 每次都開一個**新的**容器；`start` 是把已經停掉的**舊容器**用原本的設定開回來。

> [!question]- 在容器裡改了首頁，刪掉重開後就不見了，為什麼？要怎麼辦？
> 新容器是從映像檔重新開始的。把網頁放在主機資料夾，用 `-v` 掛載進去；或用 Dockerfile 打包成新的映像檔。

> [!question]- 為什麼要幫映像檔瘦身？
> 越小下載越快、越省空間；要放進嵌入式裝置這種小機器時更是一定要做。

---
上一篇 ← [[18 小組協作實戰]]｜下一篇 → [[19 Docker lab 從 Actions 到主機上線]]｜回 [[00 新手教室目錄|目錄]]
