---
title: Git 常用指令
aliases: [git status, git add, git commit, git push, git diff, git log, 暫存區, staging]
tags: [devops/git, wiki]
description: status、add、commit、push、diff、log 六個最常用的 Git 指令，以及檔案會待的四個位置。
---

**一句話**：Git 的檔案會待在**四個位置**，`add`、`commit`、`push` 是把檔案往下一個位置搬；`status`、`diff`、`log` 是用來**看**現在的狀況。

![[插圖 Git 四個位置.png]]

## 生活比喻 📦 寄包裹
| 位置 | 比喻 |
|---|---|
| 工作資料夾 | 桌上正在整理的東西 |
| 暫存區（staging） | 放進箱子、準備要寄的東西 |
| 你電腦上的存檔樹（`.git`） | 封好箱、貼上標籤的包裹，還在家裡 |
| GitHub 上的存檔樹（origin） | 已經寄到倉庫的包裹 |

```
工作資料夾 ──add──▶ 暫存區 ──commit──▶ 電腦的存檔樹 ──push──▶ GitHub
                                         ◀──pull／fetch──
```

## 六個指令

### `git status`：現在是什麼狀況？
最常用的指令，**不確定的時候就先打它**。會告訴你：
- 第一行：在哪條分支（`On branch main`）
- 第二行：跟 GitHub 比，要 push 還是 pull（`up to date`／`ahead`／`behind`）
- 下面的清單：

| 顏色與標題 | 意思 | 下一步 |
|---|---|---|
| 🟢 `Changes to be committed` | 已經 add，等著 commit | `git commit` |
| 🔴 `Changes not staged for commit` | 改了還沒 add（`modified`、`deleted`） | `git add` |
| 🔴 `Untracked files` | 新檔案，Git 還沒追蹤過 | 要存就 `git add`，不要就寫進 `.gitignore` |
| `nothing to commit, working tree clean` | 什麼都沒改，很乾淨 | 不用做事 |

### `git add`：放進箱子
```powershell
git add content/posts/新文章.md   # 只加一個檔案
git add -A                         # 全部的變動都加（新增、修改、刪除）
```
- add 存的是「當下的樣子」，**add 之後又改了，要再 add 一次**
- 加錯了想拿出來：`git restore --staged 檔案`

### `git commit`：封箱、貼標籤
```powershell
git commit -m "新增文章：Docker 入門"  # -m 後面是這次存檔的說明
git commit -am "修正錯字"          # 已追蹤的檔案：add＋commit 一步完成（新檔案不行）
```
- 產生一個**節點**，詳見 [[Commit 與 Push]]
- 只存在自己電腦，GitHub 還沒有

### `git push`：寄出去
```powershell
git push  # 把電腦上的節點推上 GitHub
```
- 把電腦上多出來的節點傳到 [[GitHub]]，main 收到後 [[GitHub Actions]] 會自動部署
- 出現 `rejected … fetch first`：GitHub 有你沒有的節點，先 `git pull --no-rebase --no-edit` 再 push

### `git diff`：改了哪幾行？
```powershell
git diff              # 改了還沒 add 的部分
git diff --staged     # 已經 add、還沒 commit 的部分
git diff main origin/main   # 電腦和 GitHub 差在哪（先 git fetch）
```
- 綠色 `+` 開頭是新增的行，紅色 `-` 開頭是刪掉的行
- 沒有輸出 ＝ 沒有差異
- 新檔案（Untracked）不會出現在 diff 裡

### `git log`：看歷史紀錄
```powershell
git log --oneline            # 一行一個節點，最新的在最上面
git log --oneline -5         # 只看最近 5 個
git log --oneline -- 檔名     # 只看動過這個檔案的節點
git log --oneline --graph    # 畫出分支的樹狀圖
```
- `(HEAD -> main, origin/main)` 在同一個節點上 ＝ 電腦和 GitHub 同步
- 畫面停住、最下面出現 `:` 或 `(END)` 時，按 `q` 離開

## 重點
- **口訣**：改檔案 → `status` 看一下 → `add` → `commit` → `push`
- `status` 和 `diff` 怎麼打都不會改到任何東西，隨時可以打
- 開始改東西之前先 `git pull`，從 GitHub 抓回最新版

## 在我的部落格
- `存節點並上傳.cmd` 就是幫你打 `git add`、`git commit`、`git push`
- `看節點.cmd` 就是幫你打 `git log --graph`

## 相關概念
[[Git]]・[[Commit 與 Push]]・[[GitHub]]・[[Branch 分支]]

## 相關文章
- [[從 Git 到自動部署：12-16 上課筆記]]
