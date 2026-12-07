@echo off
rem P-MERGE installer: installs / replaces P-MERGE, creates the desktop icon, opens P-MERGE.
rem Usage, in a terminal opened in this folder:  .\install      (cmd.exe: install)
rem Option: .\install -NoLaunch   (install only, do not open P-MERGE)
rem No administrator rights are needed: everything goes to your own user folders.
setlocal
set "PMPS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "PMDIR=%~dp0"
if not exist "%PMPS%" (
  echo Windows PowerShell 5.1 is required: powershell.exe was not found.
  exit /b 1
)
rem Files unzipped from a download carry a "downloaded from the internet" mark, and Windows
rem asks for a confirmation before running a marked script. The mark is removed first (the
rem same as Properties ^> Unblock), so the installer then runs without any question.
"%PMPS%" -NoLogo -NoProfile -Command "Get-ChildItem -LiteralPath $env:PMDIR -Recurse -File | Unblock-File" >nul 2>&1
"%PMPS%" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%PMDIR%setup\Install-PMerge.ps1" %*
set "PMRC=%ERRORLEVEL%"
if not "%PMRC%"=="0" pause
exit /b %PMRC%
