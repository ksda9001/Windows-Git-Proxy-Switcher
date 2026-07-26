@echo off
setlocal enabledelayedexpansion
title Git 代理一键开关

:: =========================================================
:: 代理端口设置：
:: Clash / Clash Verge 默认 HTTP 端口: 7890
:: v2rayN 默认 HTTP 端口: 10809
:: =========================================================
set PROXY_URL=http://127.0.0.1:7890

:: 检查当前 http.proxy 配置
set CURRENT_PROXY=
for /f "delims=" %%i in ('git config --global http.proxy 2^>nul') do set CURRENT_PROXY=%%i

echo =========================================================
if defined CURRENT_PROXY (
    echo [当前状态] Git 代理已开启 (!CURRENT_PROXY!)
    echo 正在关闭 Git 代理...
    git config --global --unset http.proxy
    git config --global --unset https.proxy
    echo [OK] Git 代理已成功关闭！
) else (
    echo [当前状态] Git 代理未开启
    echo 正在开启 Git 代理 (!PROXY_URL!)...
    git config --global http.proxy !PROXY_URL!
    git config --global https.proxy !PROXY_URL!
    echo [OK] Git 代理已成功开启 (!PROXY_URL!)！
)
echo =========================================================

echo.
echo 当前 Git 全局代理设置：
git config --global --get http.proxy 2>nul
if errorlevel 1 (
    echo  - 未开启代理 (直连模式)
)

echo.
pause
