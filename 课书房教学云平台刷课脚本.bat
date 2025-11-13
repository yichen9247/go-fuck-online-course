@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

set "saved_cookie="
set "saved_referer="

:start
cls
echo 警告：此脚本仅适用于课书房教学云平台，学习使用
echo.
call .\libs\install-jq.bat

if defined saved_cookie (
    echo 检测到历史Cookie和Referer，将自动沿用
    echo Cookie: !saved_cookie!
    echo Referer: !saved_referer!
    echo.
    set "user_cookie=!saved_cookie!"
    set "user_referer=!saved_referer!"
) else (
    set /p "user_cookie=请输入Cookie值："
    set /p "user_referer=请输入Referer值："
    set "saved_cookie=!user_cookie!"
    set "saved_referer=!user_referer!"
)

echo.
echo 正在获取当前学生信息...
echo ---------------------------
curl --location --request POST "https://yun.keshufang.com/lesson/prepare/get-user-info" --header "referer: !user_referer!" --header "Cookie: !user_cookie!" > %temp%\student_info.json 2>nul
for /f "delims=" %%i in ('jq -r ".data.userName" %temp%\student_info.json') do set "userName=%%i"
for /f "delims=" %%i in ('jq -r ".data.realName" %temp%\student_info.json') do set "realName=%%i"
echo 姓名：%realName%
echo 学号：%userName%
del %temp%\student_info.json
echo ---------------------------

set /p "user_viewHash=请输入ViewHash值："
set /p "minutes=请输入要请求的分钟数："
set /a "total_requests=minutes * 60 / 10"

if !total_requests! lss 1 (
    echo 错误：计算出的请求次数必须大于0，请重新输入！
    pause
    goto start
)

echo.
echo 关键参数已设置完成！
echo 将请求!total_requests!次，合计有效时长≈!minutes!分钟

set /p "confirm=确认开始执行，此操作将不可逆转？(y/n)："
if /i "!confirm!" neq "y" (
    echo 操作已取消！
    pause
    goto start
)

echo.
echo 开始发送课书房刷课请求...
echo ---------------------------
for /l %%i in (1,1,!total_requests!) do (
    echo 正在发送第 %%i 次请求...
    start /b "" curl --location --request POST "https://yun.keshufang.com/lesson/learning-log/res-log" --header "referer: !user_referer!" --header "Cookie: !user_cookie!" --form "viewHash=!user_viewHash!" >nul 2>&1
)
echo ---------------------------
echo 本轮请求已经全部调度完成！
echo.

set /p "again=是否需要继续刷课？(y=重新开始/n=退出)："
if /i "!again!" equ "y" (
    echo 准备重新开始（将沿用之前的Cookie和Referer）...
    timeout /t 2 /nobreak >nul
    goto start
) else (
    echo 操作已结束，感谢使用！
    pause
    exit /b
)

:: Copyright By 王健铮（Yichen9247）