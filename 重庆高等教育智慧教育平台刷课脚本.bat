@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

set "saved_sg="
set "saved_ts="
set "saved_kcid="
set "saved_sqlp="

:start
cls
echo 警告：此脚本仅适用于重庆高教智慧平台，学习使用
echo.
call .\libs\install-jq.bat

if defined saved_kcid (
    echo 检测到历史输入值，将自动沿用
    echo.
    set "Sg=!saved_sg!"
    set "Ts=!saved_ts!"
    set "KCID=!saved_kcid!"
    set "Sqlp=!saved_sqlp!"
) else (
    set /p "KCID=请输入KCID: "
    set /p "Sg=请输入Sg: "
    set /p "Ts=请输入Ts: "
    set /p "Sqlp=请输入Sqlp: "
    set "saved_kcid=!KCID!"
    set "saved_sg=!Sg!"
    set "saved_ts=!Ts!"
    set "saved_sqlp=!Sqlp!"
)

echo.
echo 正在获取当前课程信息...
echo ------------------------
curl --location --request GET "https://www.cqooc.com/api/student/course/index?KCID=!KCID!" --header "Sg: !Sg!" --header "Sqlp: !Sqlp!" --header "Ts: !Ts!" > %temp%\course_info.json 2>nul
for /f "delims=" %%i in ('jq -r ".result.KCXX | .FZR, .ZYMC, .MC, .XXMC" %temp%\course_info.json') do (
    if not defined ZJJS (
        set "ZJJS=%%i"
    ) else if not defined ZYMC (
        set "ZYMC=%%i"
    ) else if not defined KCMC (
        set "KCMC=%%i"
    ) else if not defined XXMC (
        set "XXMC=%%i"
    )
)
echo 主讲教师：%ZJJS%
echo 专业名称: %ZYMC%
echo 学校名称: %XXMC%
echo 课程名称: %KCMC%
del %temp%\course_info.json
echo ------------------------

set /p "KJID=请输入KJID: "
set /p "minutes=请输入要请求的分钟数："
set /a "DQJD=minutes * 60"

echo.
echo 开始发送重庆高教刷课请求
start /b "" curl --location --request PUT "https://www.cqooc.com/api/student/course/lesson/record?KCID=!KCID!&KJID=!KJID!&DQJD=!DQJD!"  --header "Sg: !Sg!" --header "Sqlp: !Sqlp!" --header "Ts: !Ts!"  >nul 2>&1
echo ------------------------
echo 本轮请求已经全部调度完成
echo.

set /p "again=是否需要继续刷课？(y=重新开始/n=退出)："
if /i "!again!" equ "y" (
    echo 准备重新开始（需要再次输入KJID）...
    timeout /t 2 /nobreak >nul
    goto start
) else (
    echo 操作已结束，感谢使用！
    pause
    exit /b
)

:: Copyright By 王健铮（Yichen9247）