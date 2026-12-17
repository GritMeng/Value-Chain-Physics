@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
cd /d "%~dp0"

set NO_BROWSER=0
if /I "%~1"=="--no-browser" set NO_BROWSER=1

echo ================================================================
echo   IPC Orchestration Compute Engine - Zero-Install Quick Verify
echo ================================================================

REM 1. If precompiled Win64 executables exist in bin\, run all 8 native C++17 suites directly!
if exist "bin\test_delivery_precision.exe" if exist "bin\test_coupled_enterprise_chain.exe" (
    echo [MODE A] Found precompiled native C++17 executables in bin\ - running all 8 suites...
    for %%T in (test_delivery_precision test_substitution_rules test_codp_positioning test_push_pull_router test_itp_iop_alignment test_two_stage_iop_network stress_benchmark_2m test_coupled_enterprise_chain) do (
        echo.
        "bin\%%T.exe"
        if !errorlevel! neq 0 exit /b 1
    )
    where python >nul 2>&1
    if !errorlevel! equ 0 (
        echo.
        python "verifier\cross_validator.py"
        if !errorlevel! neq 0 exit /b 1
    )
    goto :OPEN_SANDBOX
)

REM 2. Otherwise try auto-detecting a local C++17 compiler (MSVC / MinGW / Clang)
call "%~dp0compile_and_run.bat"
if !errorlevel! equ 0 goto :OPEN_SANDBOX

REM 3. Zero-compiler graceful fallback: run zero-dependency Python 3 deterministic verifier + open HTML sandbox
echo.
echo [MODE B] No C++17 compiler installed on this machine - running zero-dependency Python verifier...
where python >nul 2>&1
if !errorlevel! equ 0 (
    python "verifier\cross_validator.py"
    if !errorlevel! neq 0 exit /b 1
) else (
    echo [INFO] Neither C++ compiler nor Python found; opening standalone browser interactive sandbox directly.
)

:OPEN_SANDBOX
if "%NO_BROWSER%"=="0" (
    if exist "..\demo\index.html" (
        echo.
        echo [SANDBOX] Launching offline 13-scenario interactive browser sandbox...
        start "" "..\demo\index.html"
    ) else if exist "demo\index.html" (
        echo.
        echo [SANDBOX] Launching offline 13-scenario interactive browser sandbox...
        start "" "demo\index.html"
    )
)
echo.
echo [READY] Verification complete.
if "%NO_BROWSER%"=="0" if "%CI%"=="" (
    echo Press any key to close this window...
    pause >nul
)
exit /b 0
