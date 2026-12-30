---
title: GitHub Actions
aliases: [Actions, workflow, 工作流程]
tags: [devops/github, wiki]
description: GitHub 上的自動化機器人：發生某件事（例如 push）就自動執行一連串工作。
---

**一句話**：GitHub Actions 是 [[GitHub]] 上的**自動化機器人**：一 push，它就自動執行寫好的工作。

![[插圖 CICD 流程.png]]

## 生活比喻 🤖
餐廳的自動化廚房：客人一點餐（push），廚房就自動備料（build）、出餐（deploy）。

## 重點
- 機器人要做的事寫在 **workflow（工作流程）** 檔：`.github/workflows/deploy.yml`
- 一個 workflow 裡可以有好幾個工作（job），例如 build 和 deploy
- 這就是 [[CI-CD|CI/CD]] 的實作工具

## 在我的部落格
每次 push，機器人會：
1. **build**：用 [[Quartz]] 把文章轉成網頁
2. **deploy**：發佈到 [[GitHub Pages]]

看執行紀錄：https://github.com/littlenuggets4427/ckc102-depops/actions
🟢 成功・🔴 失敗・🟡 執行中

> [!example] 真實經驗
> 第一次部署時 build 成功、deploy 失敗，原因是 GitHub Pages 還沒開啟。到 Settings → Pages 把 Source 改成 GitHub Actions，再按 Re-run 就成功了。

## 用 Actions 做 Docker 映像檔
workflow 裡加一個 `docker build` 步驟，Actions 就會照 Dockerfile 做出映像檔；再 `docker login` ＋ `docker push` 推到映像倉庫存起來（機器跑完就關，不推會消失）。

```yaml
permissions:  # 權限清單：這個 workflow 可以做哪些事
  packages: write  # 可以把映像檔推到 GHCR
jobs:  # 工作清單，可以有好幾個
  build:  # 第一個工作的名字（自己取）
    runs-on: ubuntu-latest  # 借一台 GitHub 的雲端 Linux 電腦（裡面有 Docker）
    steps:  # 由上往下依序做的步驟，一個 - 就是一步
      - uses: actions/checkout@v7  # 把 repo 的檔案下載到這台雲端電腦
      - run: echo "${{ secrets.GITHUB_TOKEN }}" | docker login ghcr.io -u ${{ github.actor }} --password-stdin  # 登入 GHCR：密碼用 GitHub 自動產生的 token
      - run: docker build -t ghcr.io/帳號/專案:latest .  # 照 Dockerfile 做映像檔並取名
      - run: docker push ghcr.io/帳號/專案:latest  # 推到 GHCR
```

Actions 不會自己去找 Dockerfile，要 workflow 裡有寫 `docker build` 才會用到它。詳見 [[Docker]]。

## 相關概念
[[CI-CD|CI/CD]]・[[GitHub Pages]]・[[Quartz]]・[[DevOps]]・[[Docker]]

## 相關文章
- [[AI Agent 協作、Trivy、CloudFormation：12-28 上課筆記]]
- [[從 Git 到自動部署：12-16 上課筆記]]
- [[容器化入門：12-17 上課筆記]]
