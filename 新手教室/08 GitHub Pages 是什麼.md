---
tags: [新手教室]
---
# 08 GitHub Pages 是什麼

## 一句話
**GitHub Pages 是 GitHub 提供的免費網站空間**，把 repo 裡的網頁公開成一個網站。

## 生活比喻
🏪 像百貨公司**免費提供的展示櫃**：你把排好的作品放進去，路過的人都看得到。

## 在我的部落格裡
- 我的網站：https://littlenuggets4427.github.io/ckc102-depops/
- 網址規則：`帳號.github.io/repo名稱`
- 設定位置：repo 的 **Settings → Pages → Source: GitHub Actions**（已經設好了）

![[28-網站上線.jpg]]

## 網站多久更新一次？
每次 push 後約 **1 分鐘**，GitHub Actions 做完 build 和 deploy，網站就會更新。

## 哪些東西會出現在網站上？
只有 `content/` 資料夾裡的東西：
- ✅ `content/posts/` 的文章
- ✅ `content/wiki/` 的概念頁
- ❌ `raw/`、`新手教室/`、`匯出/` 不會上網站

> [!question]- 小測驗：我的網站網址是什麼？
> `littlenuggets4427.github.io/ckc102-depops`

> [!question]- 小測驗：`raw/` 的草稿會出現在網站上嗎？
> **不會**。只有 `content/` 會變成網站。（但會跟著 push 到 GitHub repo）

上一篇 ← [[07 GitHub Actions 是什麼]]｜下一篇 → [[09 Quartz 是什麼]]
