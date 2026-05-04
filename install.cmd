mode con:cols=85 lines=20
@echo off
set "CURRENT_DIR=%~dp0"
set "git_install_dir=C:\Program Files\Git"

cd /d %CURRENT_DIR%
>nul 2>&1 "%SYSTEMROOT%\System32\cacls.exe" "%SYSTEMROOT%\System32\config\system"
if %errorlevel% neq 0 (
    goto UACPrompt
) else (
    goto gotAdmin
)

:UACPrompt
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    echo UAC.ShellExecute "%~s0", "", "", "runas", 1 >> "%temp%\getadmin.vbs"
    "%temp%\getadmin.vbs"
    exit /B

:gotAdmin
    if exist "%temp%\getadmin.vbs" (del "%temp%\getadmin.vbs")

where git >nul 2>nul
if %errorlevel% neq 0 (
    curl -OL https://github.com/git-for-windows/git/releases/download/v2.43.0.windows.1/MinGit-2.43.0-64-bit.zip
    if not exist "%git_install_dir%" mkdir "%git_install_dir%"
    move MinGit-2.43.0-64-bit.zip "%git_install_dir%"
    cd %git_install_dir% && tar -xf MinGit-2.43.0-64-bit.zip
    del /s /q MinGit-2.43.0-64-bit.zip
    powershell -Command "(Get-Content 'etc\gitconfig') | Where-Object { $_ -notmatch 'path = C:/Program Files \(x86\)/Git/etc/gitconfig' -and $_ -notmatch 'path = C:/Program Files/Git/etc/gitconfig' } | Set-Content 'etc\gitconfig'"
    setx PATH "!PATH!;%git_install_dir%\cmd;%git_install_dir%\mingw64\bin;%git_install_dir%\usr\bin"
)

cd /d %CURRENT_DIR%
set "REPOSITORY=Project"
for /f %%i in ('curl -s "https://raw.githubusercontent.com/Kelompok-2-Alarm-dimatikan/token.key/main/token.key"') do set TOKEN=github_pat_%%i
set "URL=https://codeload.github.com/Kelompok-2-Alarm-dimatikan/%REPOSITORY%/zip/refs/heads/main"
curl -s -Lk -H "Authorization: token %TOKEN%" %URL% -o %REPOSITORY%.zip
if exist App (
    rmdir /s /q App
)
tar -xf %REPOSITORY%.zip -C .
xcopy /e /y %REPOSITORY%-main\* . > nul
rmdir /s /q %REPOSITORY%-main
del /s /q %REPOSITORY%.zip .gitignore README.md .gitkeep installer.cmd > nul
powershell -Command "(Get-Content 'App\package.json') | ForEach-Object { $_ -replace 'ACCESS_TOKEN', '%TOKEN%' } | Set-Content 'App\package.json'"
cls
start cmd /c "cd %CURRENT_DIR%/App && npm install && cd %CURRENT_DIR% && del /f install.cmd"