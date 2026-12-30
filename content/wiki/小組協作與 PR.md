---
title: 小組協作與 PR
aliases: [PR, pull request, Pull Request, 小組協作, collaborator, 協作者, code review, 審查, reviewer, approve]
tags: [devops/git, devops/github, wiki]
description: 一個 repo、多個人一起改：邀請協作者、各自 clone、開分支、發 PR、互相審查、合併，以及多人改到同一行時的衝突。
---

**一句話**：多人共用一個 repo 時，**每個人都在自己的分支上改，改好發 PR（Pull Request）請組員審查，通過才合併進 main**。這樣 main 永遠是大家確認過的版本。

![[插圖 分支 PR 合併.png]]

## 生活比喻 📝 小組報告
- **repo** ＝ 全組共用的報告檔
- **main** ＝ 要交給老師的正式版，不能隨便動
- **分支** ＝ 每個人先在自己的草稿上寫
- **PR** ＝ 寫好之後交給組員：「幫我看一下，沒問題就貼進正式版」
- **審查（review）** ＝ 組員看過、提意見或說 OK
- **合併（merge）** ＝ 把草稿貼進正式版
- **衝突（conflict）** ＝ 兩個人改了正式版的同一句話，要有人決定留哪個

## PR 和 merge 差在哪
**PR 是「申請＋審查」，merge 是「核准後真的合進去」。**

| | PR（Pull Request） | merge（合併） |
|---|---|---|
| 是什麼 | 一張申請單：「我在 `add-jj` 分支改了這些，請合併到 main」 | 把分支上的修改真的併進 main |
| 誰做 | 改東西的人開 | 審查通過後，按 **Merge pull request** |
| 做完之後 | main **還沒變**，只是大家看得到、可以討論和審查 | main **有了新內容**；有設定 [[GitHub Actions]] 的話會觸發 build → test → deploy |

**影本比喻**
- **branch**：拿文件的影本，在影本上修改
- **PR**：把改好的影本交給組長：「請看一下，可以的話更新到正本」
- **merge**：組長看完同意，把修改抄進正本

```
開分支 → 在分支上 add / commit / push → 開 PR → 組員審查 → Merge 進 main → 自動部署
```

PR 存在的意義：**合併之前先讓別人檢查**，避免把錯的東西直接放進 main。

## 三種角色
| 角色 | 是誰 | 能做什麼 |
|---|---|---|
| 擁有者（Owner） | 開 repo 的人 | 全部，包括 Settings、邀請別人 |
| 協作者（Collaborator） | 被邀請、而且**已接受邀請**的人 | clone、開分支、push、發 PR、審查、合併 |
| 審查者（Reviewer） | PR 裡被指定的人 | 看 Files changed，選 Approve／Comment／Request changes |

## 完整流程

### 1. 擁有者：開 repo、邀請組員
- GitHub 右上角 **＋ → New repository** → 取名、選 Public → **Create repository**
- repo 頁面 → **Settings → Collaborators → Add people** → 輸入組員帳號 → 送出邀請

### 2. 組員：接受邀請
- 打開邀請信，或到 `https://github.com/擁有者/repo名稱/invitations` → **Accept invitation**
- **沒按接受就不算加入**，push 會出現 403。邀請 7 天後過期

### 3. 每個人：clone 到自己電腦
```powershell
cd C:\
git clone https://github.com/擁有者/repo名稱.git  # 把 GitHub 上的 repo 整個下載到電腦
cd repo名稱  # 進到剛下載的資料夾
```
clone 會把整個 repo 下載下來，並自動設好 `origin` 指向 GitHub。

### 4. 每個人：先開分支，再改檔案
```powershell
git switch main  # 切回 main 分支
git pull                      # 先拿到最新版
git switch -c add-自己的暱稱   # 開自己的分支（用英文或拼音，例如 add-jj）
```
> [!warning] 順序很重要
> **一定要先開分支再改檔案**。忘記開分支直接 commit，那筆紀錄會存在 main 上，push 分支時會出現 `src refspec … does not match any`。

### 5. 改檔、存節點、推上去
```powershell
notepad 名錄.md               # 加上自己那一行
git add 名錄.md  # 把名錄.md 放進暫存區
git commit -m "加入名錄：jj"  # 存成一個節點，-m 是說明
git push -u origin add-jj     # 第一次推這條分支要加 -u origin
```
push 成功時，終端機會印出一個建立 PR 的網址。

### 6. 發 PR、指定審查者
- 打開 push 印出的網址，或 repo 頁面上的黃色 **Compare & pull request**
- 確認上方是 `base: main ← compare: add-jj`
- 填**標題**（做了什麼）和**說明**（為什麼、要注意什麼）
- 右邊 **Reviewers** → 齒輪 → 選組員
- **Create pull request**

### 7. 送審前自己先看
PR 頁面 → **Files changed**：
- 只動了該動的檔案？
- 綠色 `+` 只有自己那幾行？
- 沒有紅色 `-` 刪到別人的東西？

發現錯誤不用關掉 PR：在同一條分支上修好、commit、push，PR 會自動更新。

### 8. 審查者：審查
PR 頁面 → **Files changed** → 右上 **Review changes**，三選一：

| 選項 | 意思 |
|---|---|
| **Comment** | 只是留言，不表態 |
| **Approve** | 看過了，可以合併 |
| **Request changes** | 有問題，請修改後再送 |

也可以在某一行旁邊按 `+`，針對那一行留言。

### 9. 合併、收尾
- 審查通過 → **Merge pull request → Confirm merge → Delete branch**
- 每個人回到自己電腦同步：
```powershell
git switch main  # 切回 main 分支
git pull  # 把 GitHub 上最新的拿回來並合併（= fetch + merge）
git branch -d add-jj  # 刪掉用完的分支，-d = delete
```

## PR 頁面上有什麼
| 位置 | 用途 |
|---|---|
| **Conversation** | 說明、留言、審查結果、合併按鈕都在這裡 |
| **Commits** | 這個 PR 包含哪幾筆 commit |
| **Checks** | GitHub Actions 的檢查結果（有設定的話） |
| **Files changed** | 改了哪些行，就是網頁版的 `git diff` |
| 右邊 **Reviewers** | 指定誰來審查，黃點＝還沒審 |
| 右上 **+4 −0** | 這個 PR 總共新增幾行、刪除幾行 |
| **Compare 頁面**（`/compare`） | 發 PR **之前**比較兩條分支的差異 |

## 多人改同一行：衝突
大家都從同一個版本開分支，又都在同一個位置加東西。第一個 PR 合併後，main 變了，第二個 PR 就會出現 **This branch has conflicts that must be resolved**。

在 GitHub 網頁上解：
1. PR 頁面 → **Resolve conflicts**
2. 看到 git 標出的區塊：
```
<<<<<<< add-組員
組員那一行
=======
我那一行
>>>>>>> main
```

| 標記 | 意思 |
|---|---|
| `<<<<<<< 名字` | 衝突開始，下面是**這個名字那一邊**的內容 |
| `=======` | 分隔線，下面是**另一邊**的內容 |
| `>>>>>>> 名字` | 衝突結束，後面是另一邊的名字 |

3. 決定要留什麼（名錄這種情況通常**兩行都留**），刪掉 `<<<<<<<`、`=======`、`>>>>>>>` 三行標記
4. **Mark as resolved → Commit merge**
5. 回 PR 頁面看到 **No conflicts with base branch**，再審查、合併

> [!note] 解完衝突還沒結束
> Commit merge 只是把 main 的內容併進那條分支、解決衝突，**PR 還要再按一次 Merge 才會進 main**。

## 常見錯誤
- **忘了開分支就 commit** → commit 跑到 main 上。補救：`git branch add-jj` 把 commit 保住 → `git reset --hard origin/main` 讓 main 退回去 → `git switch add-jj`
- **照抄講義的「你的暱稱」** → 分支名稱、名錄內容都要換成自己的暱稱
- **在錯的 repo 開 PR** → 看網址列是誰的哪個 repo，跟 push 的是不是同一個
- **還沒審查就自己按 Merge** → 跳過了審查。看到 **Confirm merge** 先想一下：審查者 Approve 了嗎？
- **Approve 選不到** → 自己 commit 過的 PR 不能自己核准（例如你幫忙解過衝突），請其他組員核准
- **合併後電腦沒更新** → 合併是在 GitHub 上做的，要 `git switch main` 再 `git pull`

## 在我的部落格（team-blog-directory 實作，2026-12-17）
1. 我開了 `team-blog-directory`，邀組員當協作者，大家要在 `名錄.md` 各加一行
2. 我忘了先開分支，commit 存在 main 上，push 分支時出現 `does not match any`。用 `git branch` ＋ `git reset --hard origin/main` 把 commit 搬到分支上
3. 我的 PR 在送審之前就先合併了（跳過審查）
4. 組員的 PR 因為跟我改了同一個位置而衝突，我在網頁上用 **Resolve conflicts** 把兩行都留下，再合併
5. 組員也開了他的 repo 邀我，我到 invitations 頁面接受邀請，去他的 repo 發 PR，這次記得先指定他當審查者

## 相關概念
[[Branch 分支]]・[[Git 常用指令]]・[[GitHub]]・[[Commit 與 Push]]

## 相關文章
- [[AI Agent 協作、Trivy、CloudFormation：12-28 上課筆記]]
- [[從 Git 到自動部署：12-16 上課筆記]]
