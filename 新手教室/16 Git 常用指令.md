---
tags: [新手教室]
---
# 16 Git 常用指令：status、add、commit、push、diff、log

> 📖 下面的內容來自概念頁 [[Git 常用指令]]（網站上也看得到）。改內容時改概念頁就好，這裡會自動同步。

![[Git 常用指令]]

## 🛠️ 跟著做一次：改一篇文章並推上去
在 PowerShell，先 `cd` 到 vault 資料夾：

```powershell
cd "C:\Users\TMP-214\Documents\CLAUDE\CKC102 Depops"  # 切到筆記資料夾（路徑有空格要加引號）
```

| 步驟  | 指令                     | 你會看到                           |
| --- | ---------------------- | ------------------------------ |
| 1   | `git pull`             | `Already up to date.`（或抓下新的節點） |
| 2   | 用 Obsidian 改一篇文章、存檔    | —                              |
| 3   | `git status`           | 那篇文章是紅色 `modified`             |
| 4   | `git diff`             | 綠色 `+`、紅色 `-` 標出改了哪幾行          |
| 5   | `git add -A`           | 沒有訊息就是成功                       |
| 6   | `git status`           | 那篇文章變成綠色                       |
| 7   | `git commit -m "修正錯字"` | `[main a1b2c3d] 修正錯字`          |
| 8   | `git push`             | `main -> main`                 |
| 9   | `git log --oneline -3` | 最上面是剛才那個節點，旁邊有 `origin/main`   |

## 🔍 看懂 git status 的三個問題
1. **我在哪條分支？** → 第一行 `On branch ...`
2. **要 push 還是 pull？** → 第二行 `ahead`（要 push）／`behind`（要 pull）／`up to date`（同步）
3. **檔案在哪一格？** → 綠色已 add；紅色還沒 add；Untracked 是新檔案

## ⚠️ 常見狀況
- **add 完又改了檔案** → status 裡同一個檔案一綠一紅，再 `git add` 一次
- **`git add -A` 之前** → 先看 status，確認沒有不想公開的檔案（repo 是 Public）
- **`git log` 畫面停住** → 按 `q` 離開
- **push 被拒絕 `fetch first`** → `git pull --no-rebase --no-edit` 再 push
- **pull 跳出看不懂的編輯畫面（vim）** → 按 `Esc`，打 `:wq`，Enter

## ✏️ 小測驗

> [!question]- 哪三個指令只是「看」，打了不會改到任何東西？
> `git status`、`git diff`、`git log`。

> [!question]- git status 顯示紅色的 `modified: content/index.md`，代表什麼？
> index.md 改過了，但還沒 add。要存的話先 `git add`。

> [!question]- add 之後又改了同一個檔案，直接 commit 會怎樣？
> 只會存到 add 那一刻的版本，後來改的部分被漏掉。要再 add 一次。

> [!question]- commit 之後老師就看得到了嗎？
> **看不到**。commit 只存在自己電腦，要 `git push` 才會到 GitHub。

> [!question]- 想知道某個檔案以前有沒有存成 commit，要打什麼？
> `git log --oneline -- 檔名`，會列出動過這個檔案的所有節點。

> [!question]- git diff 沒有任何輸出，代表什麼？
> 已追蹤的檔案都沒有尚未 add 的修改。（新檔案不會出現在 diff 裡，要看 status。）

---
上一篇 ← [[15 Branch 是什麼（分支）]]｜下一篇 → [[17 小組協作與 PR]]｜回 [[00 新手教室目錄|目錄]]
