# Windows Git Proxy Switcher

English | [简体中文](README.md)

Toggle the current Windows user's global Git proxy settings in one step. It checks `http.proxy`, sets both HTTP and HTTPS proxy values when off, and removes both global values when on. It does not launch a proxy service or change the Windows system proxy.

## Requirements and use

- Windows with Git available on PATH.
- A proxy already running at an address you control if you wish to enable it.
- Review current settings before toggling; prior values are **not backed up**.

Open `toggle_git_proxy.bat` or `toggle_git_proxy_zh.bat` and adjust `PROXY_URL` to match your local proxy. Both committed scripts contain Chinese messages; if CMD has encoding errors, save with the appropriate Windows ANSI code page or use the English example below. Double-click the script or run it in CMD. It ends with a pause for the result.

```cmd
git config --global --get http.proxy
git config --global --get https.proxy
```

These commands show the two global values independently. An unset value does not rule out repository-level or environment proxy settings.

## Optional English batch example

```cmd
@echo off
setlocal enabledelayedexpansion
title Git Proxy Toggle

set PROXY_URL=http://127.0.0.1:7890

set CURRENT_PROXY=
for /f "delims=" %%i in ('git config --global http.proxy 2^>nul') do set CURRENT_PROXY=%%i

echo =========================================================
if defined CURRENT_PROXY (
    echo [Status] Git Proxy is ON (!CURRENT_PROXY!)
    echo Disabling Git proxy...
    git config --global --unset http.proxy
    git config --global --unset https.proxy
    echo [OK] Git proxy HAS BEEN DISABLED.
) else (
    echo [Status] Git Proxy is OFF
    echo Enabling Git proxy (!PROXY_URL!)...
    git config --global http.proxy !PROXY_URL!
    git config --global https.proxy !PROXY_URL!
    echo [OK] Git proxy HAS BEEN ENABLED (!PROXY_URL!).
)
echo =========================================================

echo.
echo Current Git global http.proxy setting:
git config --global --get http.proxy 2>nul
if errorlevel 1 (
    echo  - Direct Connection (No Proxy)
)

echo.
pause
```

## Optional PowerShell alias

Add a function to your PowerShell profile (`$PROFILE`) if you want the `gproxy` command. The original profile example is shown below:

```powershell
function Toggle-GitProxy {
    $proxy = "http://127.0.0.1:7890"
    $current = git config --global --get http.proxy
    if ($current) {
        git config --global --unset http.proxy
        git config --global --unset https.proxy
        Write-Host "Git 代理已关闭" -ForegroundColor Yellow
    } else {
        git config --global http.proxy $proxy
        git config --global https.proxy $proxy
        Write-Host "Git 代理已开启: $proxy" -ForegroundColor Green
    }
}
Set-Alias gproxy Toggle-GitProxy
```

Run `gproxy` in a new shell after saving the profile.

## Common local address examples

Clash/Clash Verge often uses `http://127.0.0.1:7890`; v2rayN may use `http://127.0.0.1:10809`. Sing-Box and Shadowsocks ports depend on configuration; the particular protocol and Git build must support the selected URL. These are examples, not universal defaults.

## License

[GNU GPL v3.0](LICENSE).
