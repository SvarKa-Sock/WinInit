@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
title WinInit v0.1
color 0B

set "REPO_URL=https://raw.githubusercontent.com/SvarKa-Sock/WinInit/refs/heads/main/lists"
set "CACHE_DIR=%TEMP%\WinInit_Lists"

net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Requesting Administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

where winget >nul 2>&1
if %errorlevel% neq 0 (
    cls
    echo =====================================
    echo         WinGet Not Detected!
    echo =====================================
    echo It looks like you are using Windows LTSC or Server.
    echo WinGet is required for WinInit to work.
    echo.
    set /p wg_choice="Install WinGet now via PowerShell? [Y/N]: "
    if /i "!wg_choice!"=="Y" (
        echo.
        echo [*] Installing NuGet and Microsoft.WinGet.Client...
        powershell -NoProfile -ExecutionPolicy Bypass -Command "$progressPreference = 'silentlyContinue'; Install-PackageProvider -Name NuGet -Force | Out-Null; Set-PSRepository -Name PSGallery -InstallationPolicy Trusted; Install-Module -Name Microsoft.WinGet.Client -Force -Repository PSGallery | Out-Null; Repair-WinGetPackageManager -AllUsers"
        where winget >nul 2>&1
        if !errorlevel! neq 0 (
            echo [!] Failed to install WinGet automatically. Press any key to exit.
            pause >nul
            exit /b
        )
        echo [+] WinGet installed successfully!
        timeout /t 2 >nul
    ) else (
        echo [!] Cannot continue without WinGet. Exiting...
        timeout /t 2 >nul
        exit /b
    )
)

set "NET_STATUS=Offline"
set "LIST_VER=Built-in"
call :LOAD_BUILTIN

cls
echo =====================================
echo            WinInit v0.1
echo =====================================
echo [*] Syncing package lists...

if not exist "%CACHE_DIR%" mkdir "%CACHE_DIR%"

curl -fsSL "%REPO_URL%/version.txt" -o "%CACHE_DIR%\version.txt" >nul 2>&1
if %errorlevel% equ 0 (
    set /p remote_ver=<"%CACHE_DIR%\version.txt"
    if not "!remote_ver!"=="" (
        set "LIST_VER=!remote_ver!"
        set "NET_STATUS=Online"
    )
)

call :SYNC_CAT 1 "distributives.txt"
call :SYNC_CAT 2 "software.txt"
call :SYNC_CAT 3 "browsers.txt"

set "queue_count=0"

:MAIN_MENU
cls
echo =====================================
echo        WinInit v0.1 [!NET_STATUS!]
echo        Lists: !LIST_VER!
echo =====================================
echo [1] Distributives
echo [2] Essential Software
echo [3] Browsers
echo -------------------------------------
echo [Q] View / Manage Queue (!queue_count!)
echo [I] Install Queue (!queue_count!)
echo [0] Exit
echo =====================================
set "choice="
set /p choice="Select an option: "

if "%choice%"=="1" call :CATEGORY "Distributives" 1 & goto MAIN_MENU
if "%choice%"=="2" call :CATEGORY "Essential Software" 2 & goto MAIN_MENU
if "%choice%"=="3" call :CATEGORY "Browsers" 3 & goto MAIN_MENU
if /i "%choice%"=="Q" call :MANAGE_QUEUE & goto MAIN_MENU
if /i "%choice%"=="I" call :INSTALL_QUEUE & goto MAIN_MENU
if "%choice%"=="0" exit /b
goto MAIN_MENU

:SYNC_CAT
set "s_num=%~1"
set "s_file=%~2"
curl -fsSL "%REPO_URL%/%s_file%" -o "%CACHE_DIR%\%s_file%" >nul 2>&1
if %errorlevel% equ 0 (
    set "tmp_idx=0"
    for /f "usebackq tokens=1,2,3 delims=|" %%A in ("%CACHE_DIR%\%s_file%") do (
        if not "%%A"=="" (
            set /a tmp_idx+=1
            set "c%s_num%_id_!tmp_idx!=%%A"
            set "c%s_num%_name_!tmp_idx!=%%B"
            set "c%s_num%_arch_!tmp_idx!=%%C"
        )
    )
    if !tmp_idx! gtr 0 (
        set "cat%s_num%_count=!tmp_idx!"
    )
)
exit /b

:LOAD_BUILTIN
set "cat1_count=4"
set "c1_id_1=Microsoft.VCRedist.2015+.x64"
set "c1_name_1=Visual C++ 2015-2022 Redistributable (x64)"
set "c1_arch_1="
set "c1_id_2=Microsoft.DotNet.DesktopRuntime.10"
set "c1_name_2=.NET 10 Desktop Runtime (x64)"
set "c1_arch_2="
set "c1_id_3=Microsoft.DirectX"
set "c1_name_3=DirectX End-User Runtime [EXPERIMENTAL]"
set "c1_arch_3="
set "c1_id_4=Microsoft.VCRedist.2015+.x86"
set "c1_name_4=Visual C++ 2015-2022 Redistributable (x86)"
set "c1_arch_4=x86"

set "cat2_count=3"
set "c2_id_1=7zip.7zip"
set "c2_name_1=7-Zip Archiver"
set "c2_arch_1="
set "c2_id_2=SumatraPDF.SumatraPDF"
set "c2_name_2=SumatraPDF Reader"
set "c2_arch_2="
set "c2_id_3=VideoLAN.VLC"
set "c2_name_3=VLC Media Player"
set "c2_arch_3="

set "cat3_count=3"
set "c3_id_1=Google.Chrome"
set "c3_name_1=Google Chrome"
set "c3_arch_1="
set "c3_id_2=Mozilla.Firefox"
set "c3_name_2=Mozilla Firefox"
set "c3_arch_2="
set "c3_id_3=Brave.Brave"
set "c3_name_3=Brave Browser"
set "c3_arch_3="
exit /b

:CATEGORY
set "cat_title=%~1"
set "cat_num=%~2"
set "max_items=!cat%cat_num%_count!"

:CAT_LOOP
cls
echo =====================================
echo  %cat_title%
echo =====================================
for /l %%N in (1,1,!max_items!) do (
    set "cur_id=!c%cat_num%_id_%%N!"
    set "cur_name=!c%cat_num%_name_%%N!"
    
    set "in_q= "
    for /l %%K in (1,1,!queue_count!) do (
        if "!q_id_%%K!"=="!cur_id!" set "in_q=*"
    )
    echo [%%N] [!in_q!] !cur_name!
)
echo -------------------------------------
echo [*] = In queue
echo [Q] View / Manage Queue (!queue_count!)
echo [I] Install Queue (!queue_count!)
echo [0] Back to Main Menu
echo =====================================
set "sub="
set /p sub="Select an option: "

if "%sub%"=="0" exit /b
if /i "%sub%"=="Q" (
    call :MANAGE_QUEUE
    goto CAT_LOOP
)
if /i "%sub%"=="I" (
    call :INSTALL_QUEUE
    goto CAT_LOOP
)
if "%sub%"=="" goto CAT_LOOP

set "valid=0"
for /l %%N in (1,1,!max_items!) do (
    if "%sub%"=="%%N" set "valid=1"
)
if "!valid!"=="0" goto CAT_LOOP

set "sel_id=!c%cat_num%_id_%sub%!"
set "sel_name=!c%cat_num%_name_%sub%!"
set "sel_arch=!c%cat_num%_arch_%sub%!"

for /l %%K in (1,1,!queue_count!) do (
    if "!q_id_%%K!"=="!sel_id!" (
        echo [!] Already in queue!
        timeout /t 1 >nul
        goto CAT_LOOP
    )
)

set /a queue_count+=1
set "q_id_!queue_count!=!sel_id!"
set "q_name_!queue_count!=!sel_name!"
set "q_arch_!queue_count!=!sel_arch!"
echo [+] Added: !sel_name!
timeout /t 1 >nul
goto CAT_LOOP

:MANAGE_QUEUE
cls
echo =====================================
echo          Installation Queue
echo =====================================
if !queue_count! equ 0 (
    echo Queue is empty.
    echo =====================================
    pause
    exit /b
)

for /l %%K in (1,1,!queue_count!) do (
    echo [%%K] !q_name_%%K! ^(!q_id_%%K!^)
)
echo -------------------------------------
echo [I] Install Queue (!queue_count!)
echo [C] Clear all
echo [0] Back
echo =====================================
set "del="
set /p del="Enter number to REMOVE or option: "

if "%del%"=="0" exit /b
if /i "%del%"=="I" (
    call :INSTALL_QUEUE
    exit /b
)
if /i "%del%"=="C" (
    for /l %%K in (1,1,!queue_count!) do (
        set "q_id_%%K="
        set "q_name_%%K="
        set "q_arch_%%K="
    )
    set "queue_count=0"
    goto MANAGE_QUEUE
)

set "valid_del=0"
for /l %%K in (1,1,!queue_count!) do (
    if "%del%"=="%%K" set "valid_del=1"
)
if "!valid_del!"=="0" goto MANAGE_QUEUE

set /a last_minus_one=!queue_count!-1
for /l %%K in (%del%,1,!last_minus_one!) do (
    set /a nxt=%%K+1
    for %%N in (!nxt!) do (
        set "q_id_%%K=!q_id_%%N!"
        set "q_name_%%K=!q_name_%%N!"
        set "q_arch_%%K=!q_arch_%%N!"
    )
)
set "q_id_!queue_count!="
set "q_name_!queue_count!="
set "q_arch_!queue_count!="
set /a queue_count-=1
goto MANAGE_QUEUE

:INSTALL_QUEUE
cls
if !queue_count! equ 0 (
    echo [!] Queue is empty. Nothing to install.
    timeout /t 2 >nul
    exit /b
)

echo =====================================
echo        Installing !queue_count! package(s)...
echo =====================================
for /l %%K in (1,1,!queue_count!) do (
    echo.
    echo [%%K/!queue_count!] Installing !q_name_%%K!...
    if /i "!q_arch_%%K!"=="x86" (
        winget install --id "!q_id_%%K!" -e --architecture x86 --accept-package-agreements --accept-source-agreements
    ) else (
        winget install --id "!q_id_%%K!" -e --accept-package-agreements --accept-source-agreements
    )
)

echo.
echo =====================================
echo         All tasks finished!
echo =====================================
for /l %%K in (1,1,!queue_count!) do (
    set "q_id_%%K="
    set "q_name_%%K="
    set "q_arch_%%K="
)
set "queue_count=0"
pause
exit /b
