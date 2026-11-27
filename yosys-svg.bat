@echo off
setlocal
if "%~1"=="" (
  echo usage: %~nx0 ^<module^>
  exit /b 1
)
cd /d "%~dp0%~1" || exit /b 1

REM yosys -p "read_verilog -sv %~1.sv; prep -top %~1; techmap; opt; show -format svg -prefix %~1_rtl"
REM exit 1

REM yosys -p "read_verilog -sv %~1.sv; prep -top %~1; show -format dot -prefix %~1_rtl"
REM if errorlevel 1 exit /b 1

REM yosys -p "read_verilog -sv %~1.sv; hierarchy -top %~1; proc; opt; techmap; opt; write_json %~1.json"
REM if errorlevel 1 exit /b 1

REM yosys -p "read_verilog -sv %~1.sv; prep -top %~1; techmap; opt; write_json %~1_yosys.json"
REM if errorlevel 1 exit /b 1

yosys -p "read_verilog -sv %~1.sv; prep -top %~1; write_json %~1_yosys.json"
if errorlevel 1 exit /b 1
call netlistsvg "%~1_yosys.json" -o "%~1.svg"
if errorlevel 1 exit /b 1

powershell -NoProfile -Command "$p='%~1.svg'; $c=[IO.File]::ReadAllText($p); $c=$c.Replace('<style>','<rect width=''100%%'' height=''100%%'' fill=''#ffffff'' stroke=''none''/><style>'); $enc=New-Object System.Text.UTF8Encoding $false; [IO.File]::WriteAllText($p,$c,$enc)"
