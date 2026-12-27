# 🚀 Windows Git Proxy Switcher (Git 代理一键开关)

简体中文 | [English](README.en.md)

一个简单、高效的 Windows 批处理与 PowerShell 脚本，用于**一键开启/关闭 Git 全局代理**。自动识别当前代理状态并进行切换，无须手动频繁运行 `git config` 命令。

---


## 第一次安全切换（仅当前用户的 Git）

1. 执行任一批处理前，记录 `git config --global --get http.proxy` 和 `git config --global --get https.proxy` 的原值。没有返回内容通常表示该键未设置。
2. 把脚本中的 `PROXY_URL` 改成自己控制的本地代理地址，下面的工具端口示例不是统一默认值。
3. 执行脚本后重复两个只读查询：原 HTTP 键不存在时，两个全局值应设置为选定地址；原 HTTP 键存在时，两者应被移除。脚本只检测 HTTP 全局键，不检查所有 Git 配置和环境变量。
4. 如果原来有不同的自定义代理值，按事先记录准确恢复，而不是以为再切换一次就能恢复原配置。

**排查：** 如果 Git 仍然走意外线路，可运行 `git config --show-origin --get-all http.proxy` 及对应 HTTPS 查询定位其他配置来源，并核查本地代理服务是否实际运行。提交问题时不要泄露 URL 中的凭据。

## 使用前须知

需要 Windows 和命令行可访问的 Git。脚本会读取并修改当前用户的 `git config --global http.proxy` 与 `https.proxy`，并不会启动代理软件，也不会修改系统代理。它不会备份此前不同的代理值，切换前请先记录自己的设置；如需验证结果，可运行 `git config --global --get http.proxy` 与 `git config --global --get https.proxy`。

仓库提供的两个 `.bat` 脚本目前都含中文；英文脚本示例可见下方。端口仅为参考，以自己的代理工具配置为准。

## ✨ 特性 (Features)

- ⚡ **一键切换**：自动检测当前 Git 全局代理状态，已开启则关闭，已关闭则开启。
- 🖥️ **双重支持**：提供 Windows 批处理（`.bat` 双击运行）和 PowerShell 终端快捷函数（命令行支持）。
- 🔌 **兼容主流代理工具**：支持 Clash / Clash Verge、v2rayN、Sing-Box、Shadowsocks 等。
- 🛠️ **编码防护**：针对 Windows CMD 编码乱码问题进行了兼容优化。

---

## 🛠️ 快速使用 (Quick Start)

### 方法一：使用批处理脚本 (Bat 脚本)

1. 下载或新建一个名为 `toggle_git_proxy.bat` 的文件。
2. 双击运行 `toggle_git_proxy.bat` 即可一键切换代理状态。

> ⚠️ **注意（保存编码）**：在中文 Windows 系统的 CMD 中运行包含中文注释的批处理脚本时，请务必将文件保存为 **`ANSI` (GBK)** 编码，否则可能出现乱码或命令解析错误。

#### `toggle_git_proxy.bat` 源码

```cmd
@echo off
setlocal enabledelayedexpansion
title Git 代理一键开关

:: =========================================================
:: 代理端口设置：
:: Clash / Clash Verge 默认 HTTP 端口: 7890
:: v2rayN 默认 HTTP 端口: 10809
:: Sing-Box / Shadowsocks HTTP 端口: 7890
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
```

---

### 方法二：纯英文版脚本 (无视编码问题)

如果你希望跨语言系统使用，无须关心字符编码，可以使用此纯英文版本：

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

---

### 方法三：PowerShell 命令行别名 (gproxy)

如果你习惯使用 PowerShell 或 Windows Terminal，将以下函数添加到你的 PowerShell 配置文件 (`$PROFILE`) 中：

1. 打开 PowerShell 并运行 `notepad $PROFILE`
2. 粘贴以下代码并保存：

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

3. 在终端中直接输入 `gproxy` 即可一键切换！

---

## ⚙️ 常见代理工具默认端口参考

根据你使用的代理软件，修改脚本中的 `PROXY_URL`：

| 代理软件 | 协议类型 | 默认端口/地址 |
| :--- | :--- | :--- |
| **Clash / Clash Verge** | HTTP | `http://127.0.0.1:7890` |
| **v2rayN** | HTTP | `http://127.0.0.1:10809` |
| **Sing-Box** | HTTP | `http://127.0.0.1:7890` |
| **Shadowsocks** | SOCKS5 | `socks5://127.0.0.1:1080` |

---

## ❓ 常见问题 (FAQ)

### Q: 运行报错 `'rge' 不是内部或外部命令...` 怎么办？
这是由于脚本包含了中文注释，且文件被保存成了 **UTF-8** 编码，导致 Windows CMD 解析出错。
**解决方法**：用记事本打开脚本 -> 点击「文件」->「另存为」-> 保存类型选「所有文件」-> **编码选择 `ANSI`** 保存即可。

---

## 📄 许可证 (License)

[GNU General Public License v3.0](LICENSE)
