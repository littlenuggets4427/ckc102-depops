---
date: 2026-12-16
tags:
  - 學習筆記
  - devops/git
  - devops/ci-cd
---

# 12/16 上課筆記：Git、GitHub、Actions 自動部署

> [!summary] 一句話整理
> 改檔案 → `git add`（放進暫存區）→ `git commit`（封箱記錄）→ `git push`（送上 GitHub）→ GitHub Actions 自動跑 build、test、deploy → 部落格更新。

---

## 1. `.gitignore`：不想被追蹤的東西

- `raw/` 和 `wiki/` 不希望被追蹤，所以加進 `.gitignore`。
- wiki 是 Obsidian 讀完文章後，由 AI 整理出很多小重點的地方。
- 擔心不安全的資料被傳上去，就把它寫進 `.gitignore`，git 會當作沒看到。

## 2. 本地：建立倉庫、暫存、封箱

- `git init`：在資料夾裡建立本地倉庫（`.git`），之後才能用 git 操作。
- `git status`：看現在有哪些檔案、哪些改過還沒存。
- `git add`：把要存的檔案放進**暫存區**（存檔清單）。
- `git commit -m "說明"`：把暫存區裡的檔案**封裝**成一筆紀錄，並寫上這次的註解。

![[{E7DB7678-5980-487C-8CAA-D0E41BBB88F2}.png]]

為什麼要有暫存區：寫程式時，希望新加的東西不會破壞原本的檔案，所以先 add 到暫存區，確定了再 commit 封起來。commit 之後又有新的暫存區，可以繼續寫 → add → commit，紀錄就會越來越多，連成**鏈狀結構**（一顆顆節點）。

- 不小心寫錯想退回 → `git revert`（新增一筆紀錄，把指定那筆的修改反過來）

> [!note] 補充
> add 之後如果又修改了同一個檔案，要**再 add 一次**。暫存區存的是 add 那一刻的版本，直接 commit 會漏掉後來改的部分。

## 3. 遠端：備份到 GitHub

- 資料只存在自己的電腦裡，電腦壞掉就無法復原，所以要推到**遠端倉庫**保存。
- 遠端就是 GitHub。要先知道對方的位置，所以要**添加遠端位置**（`git remote add origin 網址`）。
- 地端差不多完成、但出門沒帶裝置也想工作 → 在遠端建 repo，把東西 `git push` 上去。

> [!note] 補充
> `origin` 是 GitHub 那個 repo 的小名；`origin/main` 是「電腦記得的 GitHub 上的 main」，要 fetch 或 pull 才會更新。

## 4. 同步：`git fetch` 和 `git pull`

如果在 GitHub 上（遠端）修改了，本地的資料還沒跟著改：

1. `git fetch`：先到 GitHub 看看有什麼新東西並下載回來，**但先不套用到你的檔案**。
2. `git status`：看雲端是不是多了什麼。
3. 有的話就 `git pull`，把雲端的資料拉下來存回自己電腦。

節點比喻：同仁推到雲端後，雲端有 5 個節點，你的電腦只有 4 個。所以要先上雲端比對兩邊的節點有沒有差異，你的電腦少了節點，就 pull 下來補齊。

| 指令          | 做什麼                      |
| ----------- | ------------------------ |
| `git fetch` | 只把節點抓回來，先不動你的檔案，可以先看改了什麼 |
| `git pull`  | 抓回來並直接合併，檔案會更新           |

> [!tip] 習慣
> 開始改東西之前先 `git pull`，不然 push 時會因為兩邊不一致被拒絕。

## 5. 自動部署：GitHub Actions + GitHub Pages

- 自動化更新有很多種，這裡選 **GitHub Actions**：希望東西丟上去就會自動部署，所以準備一個 yaml 檔放進 GitHub。
- GitHub Actions 會讀 `.github/workflows/` 裡的 `.yml` 檔，照裡面寫的事情去做。

![[{47C70B57-CA10-4DAD-BF86-13E9F235778C}.png]]

- 最後部署到 **GitHub Pages**：GitHub 提供的免費網站空間，可以把 repo 裡的網頁直接放上網，變成大家都能打開的網址。
- 文章格式錯誤（例如 frontmatter 的引號沒關好）就沒辦法轉成網頁，build 不會過，可以到 **Actions** 頁面看是哪裡出錯。

![[{B9CD0537-463E-4822-B35D-10D613D2182A}.png]]
![[{E1FF337D-A58A-4F29-97E5-112DE83EE9F1}.png]]
![[{D959BA53-3B74-49E3-9093-DEF90A5DA01A}.png]]

## 6. yml 裡的三站：build、test、deploy

| 站      | 做什麼                             |
| ------ | ------------------------------- |
| build  | 把文章做成網站                         |
| test   | 檢查文章有沒有問題（例如每篇都要有 title 和 date） |
| deploy | 把做好的網站發佈到 GitHub Pages          |

- 先 test 還是先 build 看自己要哪個先，用 `needs:` 決定順序。
- 程式碼和語法正確就會順利部署；有錯就會在那一站亮紅叉，**後面的 deploy 不會執行**，網站維持原本的樣子。

> [!note] 補充
> 有錯的時候 push 還是會成功，commit 已經在 GitHub 上了，只是**沒有部署**到網站。
> 不同模板的 build 寫法不一樣（有的一行 `quartz-community/action`，有的拆成很多步），但都是在做網站；加 test 時 build 不用動，只要在 build 和 deploy 中間插入 test，再把 deploy 改成 `needs: test`。

## 7. 分支：branch → PR → merge

1. 建立新的分支，在分支上做事（不影響 main，網站不會變）。
2. 大致做好後 push 上去，開 PR 檢查改了什麼，再跟 main 合併（merge）。
3. 合併完成後，刪掉 GitHub 上的舊分支。
4. 回到本地，切回 main、`git pull`，也要刪掉本地的舊分支。

branch 用完不收，之後會越開越多，分不清哪條還在用。

![[{CB212091-DDF8-4CE0-9DB4-461306D0B4BB}.png]]
![[Pasted image 20261217091717.png]]

## 8. 整體流程

1. `git add`：放進暫存區
2. `git commit`：封箱，寫上這次的註解
3. `git push`：上傳到 GitHub
4. GitHub Actions 自動跑：build → test → deploy
5. 全部通過，部落格就會新增成功；有一站失敗，網站維持原樣

從頭串起來：`git init` 建倉庫 → `.gitignore` 排除不想上傳的東西 → 寫程式 → add → commit（越來越多節點）→ 寫錯用 revert 退回 → 加上遠端位置、push 備份 → 別人或網頁改過就 fetch / pull 同步 → yaml 檔讓 Actions 自動部署 → 大修改用 branch → PR → merge。

## 9. 不小心把重要資訊 commit 上去了怎麼辦

> [!danger] 最重要的觀念
> 金鑰、密碼、token 一旦 **push 到公開的 repo**，就要當作**已經外洩**。網路上有程式專門在掃 GitHub 找金鑰，幾分鐘內就可能被抓走。
> 而且**刪掉檔案再 commit 一次不夠**：舊的 commit 還留在歷史紀錄裡，別人點開那一筆一樣看得到。

### 先看自己在哪個階段

| 狀況                     | 有沒有外洩      | 怎麼處理                                |
| ---------------------- | ---------- | ----------------------------------- |
| 只有 `git add`，還沒 commit | 沒有         | `git restore --staged 檔案`，把它從暫存區拿出來 |
| 已經 commit，還沒 push      | 沒有（只在自己電腦） | 撤銷那次 commit，見下方 A                   |
| 已經 push 到 GitHub       | **當作已外洩**  | 照下方 B 的順序處理                         |

### A. commit 了但還沒 push

```powershell
git reset --soft HEAD~1     # 撤銷最後一次 commit，檔案和修改都還在
git restore --staged 檔案   # 把機密檔案從暫存區拿出來
```

接著把機密檔案的檔名寫進 `.gitignore`（或移到 `private/`），再重新 add、commit、push。

### B. 已經 push 到 GitHub：照這個順序

**① 馬上讓金鑰失效（最優先）**
到發金鑰的地方把它**撤銷／刪除**，再重新產生一把新的：
- GitHub token：Settings → Developer settings → Personal access tokens → 刪除
- AWS 存取金鑰：IAM → 使用者 → 安全憑證 → 停用並刪除那把 Access key
- 其他服務：到該服務的設定頁撤銷

舊金鑰失效之後，就算被別人看到也沒用了。**這一步比清理 git 紀錄更重要**，先做這個。

**② 檢查有沒有被盜用**
看帳單、登入紀錄或操作紀錄有沒有異常，例如 AWS 突然多開了不認識的機器。

**③ 從目前的檔案移除，並防止再犯**
刪掉檔案裡的機密，或把檔案移出 repo、加進 `.gitignore`，然後 commit、push。這一步只是讓「最新版」看不到，歷史紀錄裡還在。

**④ 有必要的話，從歷史紀錄裡清掉**
用 `git filter-repo` 改寫整個歷史，把那個檔案從每一筆 commit 中拿掉，再強制推送：

```bash
git-filter-repo --sensitive-data-removal --invert-paths --path 機密檔案的路徑
git push --force
```

要注意：
- 改寫歷史會讓 commit 編號全部改變，**別人已經 clone 下去的那份清不掉**
- GitHub 上的快取畫面，要另外聯絡 GitHub Support 才能清除
- 所以 ④ 只是補救，**真正保護你的是 ①**

**⑤ 如果是個人資料（不是金鑰）**
個資沒辦法「撤銷」，只能盡快做 ③、④，必要時先把 repo 改成 Private。

### 預防：不要讓它發生

- 金鑰放在 `.env` 這類檔案，並把 `.env` 寫進 `.gitignore`
- 不想公開的筆記放 `private/`（已被 `.gitignore` 排除）
- `git add -A` 之前先 `git status`，看清楚綠色清單裡有沒有不該上傳的東西
- 我的 repo 是 **Public**，任何人都看得到每一筆歷史紀錄
