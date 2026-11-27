@echo off
setlocal
if "%~1"=="" (
  echo usage: %~nx0 ^<module^>
  exit /b 1
)
cd /d "%~dp0%~1" || exit /b 1

iverilog -g2012 -o "%~1.vvp" "%~1.sv" "%~1_tb.sv"
if errorlevel 1 exit /b 1

vvp "%~1.vvp"
if errorlevel 1 exit /b 1
