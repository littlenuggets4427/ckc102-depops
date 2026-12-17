@echo off
chcp 65001 >nul
title 看我的節點
cd /d "%~dp0"
git config core.quotepath false
echo.
echo ===== 我的節點樹（最上面是最新的）=====
echo.
git log --graph --date=format:"%%m/%%d %%H:%%M" --format="%%C(yellow)%%h%%C(reset)  %%ad  %%C(green)%%s%%C(reset)"
echo.
for /f %%i in ('git rev-list --count HEAD') do echo 總共 %%i 個節點
echo.
echo ===== 最新一個節點改了哪些檔案 =====
git show --stat --format="" HEAD
echo.
echo 線上查看：https://github.com/littlenuggets4427/ckc102-depops/commits/main
echo.
pause
