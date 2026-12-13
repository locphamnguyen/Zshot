@echo off
rem Zshot CI runner (label zshot-win). PATH set here: the runner does not read .path for bash (default bash = WSL).
set "PATH=C:\Program Files\Git\bin;C:\Program Files\Git\usr\bin;C:\Program Files\Git\cmd;C:\Program Files\GitHub CLI;C:\Windows\System32;C:\Windows;C:\Windows\System32\Wbem;C:\Windows\System32\WindowsPowerShell\v1.0"
cd /d D:\zshot-runner
:lap
start "" /b /belownormal /wait cmd /c run.cmd >> D:\zshot-runner-tools\runner.log 2>&1
timeout /t 30 /nobreak >nul
goto lap
