@echo off
chcp 65001 >nul
title 存節點並推上 GitHub
cd /d "%~dp0"
echo.
echo ===== 存一個新節點（commit）並推上 GitHub =====
echo.
echo 這次改了哪些檔案：
git status --short
echo.

git status --porcelain | findstr /r "." >nul
if errorlevel 1 (
  echo 沒有任何變更，不需要存節點。先去 Obsidian 寫點東西再來吧！
  goto end
)

set "MSG="
set /p MSG=這次做了什麼？（例如：新增 VLAN 文章）： 
if "%MSG%"=="" set "MSG=更新文章"

git add -A
git commit -m "%MSG%"
if errorlevel 1 goto end

echo.
echo ===== 推上 GitHub =====
git push
if errorlevel 1 (
  echo [錯誤] 推送失敗，請把這個視窗截圖給 Claude。
  goto end
)

echo.
echo ===== 完成！你的節點樹：=====
git log --oneline --graph --decorate -10
echo.
echo 線上查看：https://github.com/littlenuggets4427/ckc102-depops/commits/main

:end
echo.
pause
