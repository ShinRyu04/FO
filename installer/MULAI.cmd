@echo off
chcp 65001 >nul
rem Public release launcher. Keep this file in the same folder as fucking-opencode.exe.
set PORT=20134
set HOST=127.0.0.1
set CORS_ORIGIN=*
set MAX_PROMPT_TOKENS=65536
set FIRST_EVENT_TIMEOUT_MS=60000
set UPSTREAM_EGRESS_RETRIES=8
set FUCKING_OPENCODE_STATE_DIR=%USERPROFILE%\.fucking-opencode

echo ============================================================
echo  fucking-opencode
echo  Gateway:  http://127.0.0.1:20134
echo  Panel:    http://127.0.0.1:20134/
echo  Health:   http://127.0.0.1:20134/health
echo  Models:   http://127.0.0.1:20134/v1/models
echo  Stop:     press Ctrl+C in this window
echo ============================================================
echo.

if not exist "fucking-opencode.exe" (
  echo [error] fucking-opencode.exe was not found in this folder.
  echo         Extract the whole ZIP, do not copy only the .cmd file.
  pause
  exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -Path '%~dp0' -Filter '*.exe' | Unblock-File" >nul 2>&1

if not exist "%FUCKING_OPENCODE_STATE_DIR%" mkdir "%FUCKING_OPENCODE_STATE_DIR%"
set RUNLOG=%FUCKING_OPENCODE_STATE_DIR%\run.log

powershell -NoProfile -ExecutionPolicy Bypass -Command "& '%~dp0fucking-opencode.exe' 2>&1 | Tee-Object -FilePath '%RUNLOG%'; exit $LASTEXITCODE"
set EXITCODE=%ERRORLEVEL%
echo.
echo Gateway exited (exit=%EXITCODE%).
if not "%EXITCODE%"=="0" (
  echo ---------------- Last log lines ----------------
  powershell -NoProfile -Command "if (Test-Path '%RUNLOG%') { Get-Content '%RUNLOG%' -Tail 25 } else { echo 'No log file found' }"
  echo ---------------- System ----------------
  ver
  powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object -ExpandProperty Name" 2>nul
  echo Full log: %RUNLOG%
)
pause
