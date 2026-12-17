---
tags: [新手教室]
---
# 15 Branch 是什麼（分支）

> 📖 下面的內容來自概念頁 [[Branch 分支]]（網站上也看得到）。改內容時改概念頁就好，這裡會自動同步。

![[Branch 分支]]

## 🛠️ 跟著做一次（講義 5-1 的順序）
| 步驟 | 指令或操作 | 做什麼 |
|---|---|---|
| 1 | `git switch -c update-about` | 開分支 |
| 2 | 寫文章 → `git add` → `git commit -m "..."` | 在分支上存節點 |
| 3 | `git push -u origin update-about` | 把分支推上 GitHub |
| 4 | GitHub 網頁：Compare & pull request | 發 PR |
| 5 | Files changed → Merge pull request → Delete branch | 檢查並合併 |
| 6 | `git switch main` → `git pull` | **先切回 main** 再拉最新版 |
| 7 | `git branch -d update-about` → `git fetch --prune` | 收掉用完的分支 |

## 🔍 怎麼看我現在在哪條分支
- PowerShell 打 `git branch`，前面有 `*` 的就是
- 或打 `git status`，第一行 `On branch ...` 會寫

## ✏️ 小測驗

> [!question]- 為什麼寫到一半的文章不要直接放 main？
> 因為 main 一 push，GitHub Actions 就會把網站更新，半成品會直接上線。

> [!question]- 在分支上 push，網站會更新嗎？
> **不會**。流程檔只看 main，要合併進 main 才會更新。

> [!question]- 在 GitHub 合併 PR 之後，電腦要做什麼？
> `git switch main` 再 `git pull`，把合併後的 main 拿回來。

> [!question]- `git branch -d update-about` 出現 used by worktree 是什麼意思？
> 你正站在 update-about 上，不能刪自己正在用的分支。先 `git switch main`。

---
上一篇 ← [[13 出問題怎麼辦]]｜下一篇 → [[16 Git 常用指令]]｜回 [[00 新手教室目錄|目錄]]
