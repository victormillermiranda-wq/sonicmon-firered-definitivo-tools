@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul 2>&1
title PUBLICAR SONICMON FIRERED TOOLS NO GITHUB

set "PACKAGE=%~dp0"
set "REPO=C:\Users\Gamer\Documents\GitHub\sonicmon-firered-definitivo-tools"
set "REMOTE=https://github.com/victormillermiranda-wq/sonicmon-firered-definitivo-tools.git"
set "REPORT=%~dp0RELATORIO_PUBLICACAO_GITHUB.txt"
set "GIT_EXE="

where git.exe >nul 2>&1
if not errorlevel 1 set "GIT_EXE=git.exe"
if not defined GIT_EXE (
  for /f "delims=" %%G in ('dir /b /s /a:-d "%LOCALAPPDATA%\GitHubDesktop\app-*\resources\app\git\cmd\git.exe" 2^>nul ^| sort /r') do (
    if not defined GIT_EXE set "GIT_EXE=%%G"
  )
)
if not defined GIT_EXE goto :NO_GIT

if not exist "%REPO%\.git" (
  if not exist "C:\Users\Gamer\Documents\GitHub" md "C:\Users\Gamer\Documents\GitHub" >nul 2>&1
  "%GIT_EXE%" clone "%REMOTE%" "%REPO%"
  if errorlevel 1 goto :FAIL
)

for %%D in (engine profiles tests docs) do if not exist "%REPO%\%%D" md "%REPO%\%%D" >nul 2>&1
xcopy "%PACKAGE%engine" "%REPO%\engine\" /E /I /Y /Q >nul
xcopy "%PACKAGE%profiles" "%REPO%\profiles\" /E /I /Y /Q >nul
xcopy "%PACKAGE%tests" "%REPO%\tests\" /E /I /Y /Q >nul
xcopy "%PACKAGE%docs" "%REPO%\docs\" /E /I /Y /Q >nul
copy /Y "%PACKAGE%manifest.json" "%REPO%\manifest.json" >nul
copy /Y "%PACKAGE%README.md" "%REPO%\README.md" >nul
copy /Y "%PACKAGE%.gitignore" "%REPO%\.gitignore" >nul
copy /Y "%PACKAGE%.gitattributes" "%REPO%\.gitattributes" >nul

pushd "%REPO%"
"%GIT_EXE%" add --all
"%GIT_EXE%" commit -m "Publica canal stable 0.1.0"
"%GIT_EXE%" branch -M main
"%GIT_EXE%" push -u origin main
if errorlevel 1 goto :FAIL_POPD
(
echo STATUS: SUCESSO
echo REPOSITORIO: https://github.com/victormillermiranda-wq/sonicmon-firered-definitivo-tools
echo VERSAO: 0.1.0
echo NENHUMA ROM FOI PUBLICADA.
)> "%REPORT%"
popd
start "" notepad.exe "%REPORT%"
exit /b

:FAIL_POPD
popd
:FAIL
(
echo STATUS: FALHA
echo Verifique se o repositorio existe e se o GitHub Desktop esta conectado.
echo Nenhuma ROM foi alterada.
)> "%REPORT%"
start "" notepad.exe "%REPORT%"
pause
exit /b

:NO_GIT
(
echo STATUS: GIT NAO ENCONTRADO
echo Abra ou instale o GitHub Desktop e tente novamente.
)> "%REPORT%"
start "" notepad.exe "%REPORT%"
pause
