---
title: Branch 分支
aliases: [branch, 分支, git branch, git switch, merge, 合併, PR, pull request, HEAD]
tags: [devops/git, devops/github, wiki]
description: 從某個節點分出一條平行的線，在上面修改不會影響 main，改好再合併回去。
---

**一句話**：branch（分支）是從某個節點**分出一條平行的線**。在分支上怎麼改都不會影響 main，確定沒問題再**合併（merge）**回 main。

![[插圖 分支 PR 合併.png]]

## 生活比喻 🎮 遊戲存檔欄位
[[Git]] 像遊戲存檔。branch 就是**另開一個存檔欄位**：

- 主線存檔（main）好好放著，不去動它
- 想試新打法，就複製一份到新欄位（開分支）慢慢玩
- 玩得好，把進度帶回主線（合併）；玩壞了，刪掉那個欄位就好，主線完全沒事

## 為什麼要用分支
我的部落格接了 [[GitHub Actions]]：**main 一收到 push，網站就自動更新**。所以：

- 寫到一半的文章不能放在 main，不然半成品會直接上線
- 在分支上寫，push 上去也只是存到 GitHub 的分支，網站不會變
- 寫完再合併進 main，網站才更新

## 分支長什麼樣子
```mermaid
gitGraph
  commit id: "修好引號"
  commit id: "刪掉練習文章"
  branch update-about
  checkout update-about
  commit id: "新增：關於我"
  checkout main
  merge update-about id: "合併 PR"
```
- 每一個點是一個節點（[[Commit 與 Push|commit]]）
- **branch 其實只是一張「指著某個節點的標籤」**，在分支上 commit，標籤就往前移到新節點
- **HEAD** 是「我現在在哪條分支」的標記，`git log` 裡看到的 `HEAD -> update-about` 就是在說這個

## 常用指令（在 PowerShell 執行）
```powershell
git branch                       # 列出分支，前面有 * 的是現在所在的分支
git switch -c update-about       # 開一條新分支並切過去（-c = create）
git switch main                  # 切回 main
git push -u origin update-about  # 第一次把這條分支推上 GitHub
git branch -d update-about       # 刪掉用完的分支（不能刪自己正在用的那條）
git fetch --prune                # 清掉 GitHub 上已經刪除的分支紀錄
git log --oneline --graph --all  # 用樹狀圖看所有分支
```

## 合併的兩種方式
| 方式 | 在哪裡 | 什麼時候用 |
|---|---|---|
| `git merge 分支名稱` | 自己電腦 | 自己一個人、小改動 |
| **PR（Pull Request）** | [[GitHub]] 網頁 | 想先檢查差異、或請組員審查再合併 |

PR 的意思是「**請把我這條分支拉進 main**」。流程：push 分支 → GitHub 出現 **Compare & pull request** → 寫標題說明 → **Files changed** 逐行檢查 → **Merge pull request** → **Delete branch**。

## 合併衝突（conflict）
兩條分支**改到同一行**，Git 不知道要留哪一個，就會停下來，在檔案裡標出：

```
<<<<<<< HEAD
我這邊的內容
=======
對方的內容
>>>>>>> origin/main
```

| 標記 | 意思 |
|---|---|
| `<<<<<<< 名字` | 衝突開始，下面是**這個名字那一邊**的內容 |
| `=======` | 分隔線，下面是**另一邊**的內容 |
| `>>>>>>> 名字` | 衝突結束，後面是另一邊的名字 |

決定要留什麼、刪掉三行標記，再 `git add` ＋ `git commit`，Git 就知道衝突解決了。

## 常見誤會
- **切換分支，檔案不見了？** 沒有不見，那個檔案只存在另一條分支。切回去就回來了
- **還沒 commit 的新檔案，切分支時會跟著走**，因為它還不屬於任何分支
- **在 GitHub 上合併 PR 之後，電腦的 main 不會自己更新**：要 `git switch main` 再 `git pull`
- **`git branch -d` 失敗說 used by worktree**：你正站在這條分支上，先 `git switch main` 再刪

## 在我的部落格（study-blog 5-1 實作，2026-12-16）
1. `git switch -c update-about` 開分支，寫〈關於我〉，commit 成 `b978e1d`
2. `git switch main` 確認 main 裡沒有〈關於我〉，再切回 update-about，檔案又出現
3. `git push -u origin update-about` 推上 GitHub，發 PR 並在網頁上合併，GitHub 的 main 多了一個合併節點
4. 卡住的地方：還在 update-about 上就打 `git pull`，所以 main 沒更新，`git branch -d` 也失敗。解法是先 `git switch main`，再 `git pull`、`git branch -d update-about`

## 相關概念
[[小組協作與 PR]]・[[Git]]・[[Commit 與 Push]]・[[GitHub]]・[[GitHub Actions]]・[[CI-CD|CI/CD]]

## 相關文章
- [[從 Git 到自動部署：12-16 上課筆記]]
