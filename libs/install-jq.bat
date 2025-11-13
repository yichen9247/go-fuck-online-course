jq --version >nul 2>&1
if %errorlevel% equ 0 (
    for /f "tokens=*" %%i in ('jq --version') do echo JQ工具已安装：%%i
) else (
    echo 检测到JQ未安装，开始安装...
    winget source add winget https://mirrors.ustc.edu.cn/winget-source --trust-level trusted
    winget install jqlang.jq -s winget --accept-package-agreements --accept-source-agreements
    for /f "tokens=*" %%i in ('jq --version 2^>nul') do echo JQ已安装：%%i
    timeout /t 2 /nobreak >nul
)
echo.