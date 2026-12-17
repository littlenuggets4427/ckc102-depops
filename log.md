# 整理紀錄

- 2026-12-17：重做新手教室 20〈白板總整理 Git 到 Docker〉：重畫流程圖 content/attachments/插圖 完整流程 Git 到 Docker.png（藍色系，六階段：專案初始化、樹狀 commit＋協作、遠端儲存庫自動化、編排檔→映像檔、容器映像倉庫、容器運行檢測管理），每階段寫「在幹嘛」＋指令＋表格，加六階段總覽、指令速查、我做過的對照、6 題小測驗，原始白板照片改成可摺疊；11 名詞小字典補基底映像、RUN/CMD、編排檔、資料／Port 映射、docker compose、Secrets；[[Docker]] 補 docker compose 一節；raw/12-17 補第 12 節白板總整理；00 目錄更新 20 的說明。
- 2026-12-17：新增新手教室 20〈白板總整理 Git 到 Docker〉（老師白板照片 content/attachments/白板 Git 到 Docker 總整理.jpg、Mermaid 流程圖、10 個步驟說明、小測驗），00 目錄加入第七課；外觀拿掉橘色：beautify.css 強調色改藍 #4f8fe0、粗體與行內程式碼改回一般文字色、h3 改紫色，appearance.json 強調色同步改藍；folder-labels.css 補新課註解。
- 2026-12-17：美化 vault。新增 CSS 片段 `beautify.css`（標題、表格、callout、程式碼、圖片、嵌入、標籤、檔案總管圖示）並在外觀設定啟用、強調色改 #e0703c；新增 6 張插圖到 content/attachments（首頁橫幅、從寫筆記到網站上線、Git 四個位置、分支 PR 合併、CICD 流程、Docker 映像檔與容器），放進 00 從這裡開始、首頁、新手教室目錄、01，以及 Git 常用指令、Branch 分支、小組協作與 PR、CI-CD、GitHub Actions、Docker 概念頁（新手教室嵌入概念頁的課也會一起顯示）。
- 2026-12-17：整理 raw/12-17（原稿備份為 [[12-17 原稿]]）並寫成文章 [[容器化入門：12-17 上課筆記]]；新增概念頁 [[GitHub Codespaces]]；[[Docker]] 擴充（為什麼需要、生命週期指令、兩種上線做法、瘦身）；重建遺失的新手教室 18；新增新手教室 20〈Docker 是什麼（容器）〉並串好 17→18→20→19 的上下篇；11 名詞小字典新增「Docker 與容器」區；13 出問題怎麼辦補 Docker／Codespaces 常見狀況；01 加進階 Docker 連結；首頁、匯出彙整筆記、GitHub Actions／CI-CD 的相關文章同步更新；folder-labels.css 清掉不存在的 _setup、raw/截圖，補網路概論與新課註解。健康檢查：無斷連結（CLAUDE.md、Quartz、Cisco 的 `[[ ]]` 是範例文字）；`Docker 入門：第一個容器` 仍是範例文章，未動。
- 2026-12-17：新增新手教室 19〈Docker lab 從 Actions 到主機上線〉（老師白板流程圖 content/attachments/Docker lab 流程圖.png、9 個步驟、完整 deploy.yml 與 Dockerfile.site、踩坑表、GHCR vs Docker Hub、小測驗）；00 目錄加第七課與關係圖、11 名詞小字典補 registry/GHCR/push・pull/LABEL/連接埠可見度、[[Docker]] 概念頁補小公司做法。註：新手教室 18 檔案目前不在資料夾裡，未重建。
- 2026-12-17：[[小組協作與 PR]] 新增「PR 和 merge 差在哪」一節（對照表、影本比喻、流程）；新手教室 17 加兩題小測驗。
- 2026-12-17：新增新手教室 18〈小組協作實戰 動作78-104〉：講義 6-1、6-2 的全貌流程圖、存檔樹圖、五個階段表格、容易搞混的地方、我的實作對照與小測驗；更新 00 目錄與 17 的下一篇連結。
- 2026-12-17：新增概念頁 [[小組協作與 PR]]（角色、9 步流程、PR 頁面、審查三選項、網頁解衝突、常見錯誤、team-blog-directory 實作）與新手教室 17；更新 00 目錄、11 名詞小字典（補 Collaborator、invitation、Reviewer、review、Approve、Request changes、Files changed、Compare、Resolve conflicts）、16 的下一篇、Branch 分支與 GitHub 的相關概念、首頁主題地圖、匯出彙整筆記。
- 2026-12-17：新增概念頁 [[Git 常用指令]]（status、add、commit、push、diff、log 與四個位置）與新手教室 16；更新 00 新手教室目錄、11 名詞小字典（補 status、暫存區、工作資料夾、modified、untracked、diff、log）、15 的下一篇連結、首頁主題地圖、匯出彙整筆記；Commit 與 Push 補上相關概念連結。
- 2026-12-17：把 raw/12-16.md 整理成文章 [[從 Git 到自動部署：12-16 上課筆記]]（content/posts/），連到 Git、Commit 與 Push、GitHub、GitHub Actions、CI/CD、GitHub Pages、Branch 分支；這 7 頁補上「相關文章」；更新首頁最新文章與匯出彙整筆記。
- 2026-12-16：新增概念頁 [[Branch 分支]]（含 study-blog 5-1 實作紀錄）與新手教室 15；更新首頁主題地圖、11 名詞小字典（補 fetch、HEAD、switch、merge、PR、conflict）、00 新手教室目錄、匯出彙整筆記。
- 2026-12-15：重整 vault。概念頁改為唯一內容來源（新增 DevOps、Commit 與 Push、GitHub、GitHub Actions、Obsidian、Markdown，共 12 頁）；新手教室改為嵌入概念頁＋小測驗，新增 14 DevOps；統一標籤；從 Git 節點找回 匯出/ 彙整筆記並加入所有概念頁；移除失效的截圖嵌入；更新首頁主題地圖與 00 從這裡開始。
- 2026-12-14：建立 vault 結構、Quartz 設定、GitHub Pages 部署流程；新增 2 篇範例文章與 6 個概念頁。
