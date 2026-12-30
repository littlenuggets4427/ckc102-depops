---
title: PostgreSQL 入門：12/28 上課筆記
date: 2026-12-28
tags:
  - cloud/aws
  - devops/docker
  - 學習筆記
description: 12/28 上課筆記：PostgreSQL、pgAdmin、SQL 各是什麼，新增查詢更新刪除怎麼寫，刪錯資料怎麼反悔，查詢變慢、權限和備份怎麼處理，以及換到 AWS RDS 差在哪。
draft: false
---

> [!summary] 一句話整理
> 資料庫是專門存資料的軟體；改資料前先 `BEGIN`，備份要真的還原過才算數，本地學會了換到 RDS 也一樣用。

## 1. 資料庫：PostgreSQL 是什麼

![[插圖 12-28 PostgreSQL 資料庫.png]]

**PostgreSQL**（唸 post-gres-Q-L，常簡稱 PG）是一套**專門存資料的軟體**。網站的會員、訂單、留言，都放在這種地方。

> [!example] 想成一間圖書館
> - **PostgreSQL**＝圖書館，負責保管，也負責幫你找
> - **pgAdmin**＝櫃台，你在畫面上點，它幫你去裡面拿。櫃台本身不放書
> - **SQL**＝借書單的寫法，大家都照同一種格式寫
> - **DBA**＝館長，管誰能進來、定期備份、處理變慢的問題

**東西是一層包一層的**

`PostgreSQL 伺服器` → `Database（資料庫）` → `Schema（分類）` → `Table（表格）` → `一筆一筆的資料`

- 一個 PostgreSQL 裡可以有**很多個 Database**，例如商店一個、部落格一個。
- Table 就像 Excel 的工作表：直的是欄位（姓名、城市），橫的是一筆資料。

**怎麼連進去**

| 名詞 | 是什麼 | 要注意 |
|---|---|---|
| port **5432** | PostgreSQL 預設的門 | 不要對全世界開放，只讓自己的程式連 |
| **.env** | 放帳號密碼的檔案 | 一定要寫進 `.gitignore`，**不能上傳 GitHub**；也寫進 `.dockerignore`，才不會被包進映像檔 |
| **depends_on** | [[Docker Compose|compose]] 的設定，讓資料庫先開，pgAdmin 後開 | 只保證先「啟動」，不保證已經「準備好」，要搭配健康檢查 |
| **volume** | 把資料存在容器外面 | 沒有設的話，**容器刪掉，資料就跟著不見** |

> [!warning] `docker compose down` 和 `down -v` 差很多
> `down` 只刪容器，資料還在。多了 `-v` 會連 volume 一起刪，**資料救不回來**。

---

## 2. SQL：對資料做的四件事（CRUD）

**CRUD** 是四個動作的縮寫，幾乎所有網站都在做這四件事。

| 縮寫 | 意思 | SQL | 生活例子 |
|---|---|---|---|
| **C**reate | 新增 | `INSERT` | 註冊會員 |
| **R**ead | 查詢 | `SELECT` | 看我的訂單 |
| **U**pdate | 更新 | `UPDATE` | 改地址 |
| **D**elete | 刪除 | `DELETE` | 刪留言 |

要先有表格，才能放資料，所以第一步是建表 `CREATE TABLE`。

```sql
-- 在 pgAdmin 的 Query Tool 執行（-- 後面是說明，不會執行）

-- 1. 建表：欄位名稱＋種類
CREATE TABLE users (
  id    SERIAL PRIMARY KEY,   -- 編號，自動加 1，不會重複
  name  TEXT NOT NULL,        -- 名字，不能空白
  city  TEXT                  -- 城市，可以空白
);

-- 2. 新增
INSERT INTO users (name, city) VALUES ('小明', '台北'), ('小美', '高雄');

-- 3. 查詢：只看台北的人
SELECT * FROM users WHERE city = '台北';

-- 4. 更新：只改小明
UPDATE users SET city = '台中' WHERE name = '小明';

-- 5. 刪除：只刪小美
DELETE FROM users WHERE name = '小美';
```

> [!danger] `UPDATE` 和 `DELETE` 忘記寫 `WHERE`
> `DELETE FROM users;` 會把**整張表的資料全部刪掉**。沒有垃圾桶，也不會問你確不確定。

**保險的做法：交易（Transaction）**

先寫 `BEGIN`，之後的動作都還不算數。看過結果再決定要不要。

```sql
BEGIN;                        -- 開始，之後的動作先不算數
DELETE FROM users;            -- 糟糕，忘了寫 WHERE
SELECT count(*) FROM users;   -- 一看變成 0 筆，發現不對
ROLLBACK;                     -- 反悔，全部復原
-- 如果結果是對的，就改寫 COMMIT; 確定送出
```

| 指令 | 白話 |
|---|---|
| `BEGIN` | 我要開始改了，先不要當真 |
| `COMMIT` | 確定，送出 |
| `ROLLBACK` | 取消，回到 `BEGIN` 之前 |

---

## 3. 資料庫上線以後：變慢、權限、備份

### 資料變多，查詢變慢 → 索引（Index）

沒有索引，資料庫要**從第一頁翻到最後一頁**；有索引，就像**翻書後面的目錄**，直接跳到那一頁。

```sql
-- 看資料庫怎麼找、花多久
EXPLAIN ANALYZE SELECT * FROM users WHERE city = 'city7';

-- 幫 city 欄位建索引
CREATE INDEX idx_users_city ON users (city);
```

拿 20 萬筆資料實際跑過（時間每台電腦不同，看差距就好）：

| | 怎麼找 | 時間 |
|---|---|---|
| 沒有索引 | `Seq Scan`：20 萬筆全部看過 | 約 12 毫秒 |
| 有索引 | `Index Scan`：直接跳到那 200 筆 | 約 0.4 毫秒 |

- 索引**不是越多越好**：每次新增、修改資料，索引也要跟著更新，寫入會變慢，也佔空間。
- 變慢時的順序：**先找出最耗資源的查詢 → 用 `EXPLAIN ANALYZE` 看原因 → 改寫法或加索引**，不要一開始就亂加。

> [!warning] `EXPLAIN ANALYZE` 會真的執行
> 放在 `SELECT` 前面沒關係，放在 `DELETE` 前面就**真的會刪**。只想看計畫，用 `EXPLAIN` 就好。

### 誰可以做什麼 → 權限（GRANT）

```sql
CREATE ROLE reader LOGIN PASSWORD '自己設一個';   -- 建一個帳號
GRANT SELECT ON users TO reader;                  -- 只給「看」的權限
```

`reader` 只能看，要刪資料會出現 `permission denied`。原則是**只給需要的權限**。
在 AWS RDS 上還可以用 **IAM 驗證**登入，用臨時的通行證，不用固定密碼。

### 壞了怎麼辦 → 備份和還原

| 方式 | 白話 | 適合 |
|---|---|---|
| **dump**（`pg_dump`） | 把資料匯出成一個檔案 | 搬家、只備份一個資料庫 |
| **snapshot**（快照） | 把整顆硬碟拍一張照 | 整台恢復 |
| **Point-in-Time**（指定時間） | 回到某個時間點，例如「刪錯資料的前一分鐘」 | 誤刪資料 |

- **沒有試過還原的備份，不算備份。** 要真的還原一次，才知道能不能用。
- 在 RDS 用快照或指定時間還原，會**另外開一台新的資料庫，位址不一樣**，所以程式要改成連新的位址。

### 本地怎麼做，雲端就怎麼做

| | 自己用 Docker 跑 | AWS RDS |
|---|---|---|
| SQL 語法 | 一樣 | 一樣 |
| 安裝、更新 | 自己來 | AWS 幫忙 |
| 備份 | 自己寫指令、排時間 | 設定好就自動備份 |
| 密碼放哪 | `.env` | 可以用 Secrets Manager 或 IAM |
| 費用 | 免費 | **開著就算錢**，練習完要刪 |

所以先在自己電腦練熟，換到 RDS 只是換連線位址。

## 4. 小測驗

> [!question]- 1. pgAdmin 關掉，資料會不見嗎？
> 不會。pgAdmin 只是操作畫面，資料在 PostgreSQL 裡。

> [!question]- 2. 資料庫的容器刪掉重開，資料還在嗎？
> 有設 volume 就在；沒設就不見了。

> [!question]- 3. 要刪一批資料，怎麼做比較安全？
> 先 `BEGIN`，刪完用 `SELECT` 檢查，對了才 `COMMIT`，不對就 `ROLLBACK`。

> [!question]- 4. 查詢很慢，第一步是加索引嗎？
> 不是。先找出是哪個查詢慢，用 `EXPLAIN ANALYZE` 看原因，再決定要不要加。
