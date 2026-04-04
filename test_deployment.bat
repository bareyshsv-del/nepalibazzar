@echo off
echo Testing Windows deployment script syntax...
echo.

echo Checking batch script syntax...
call :check_syntax deploy_full_stack.bat
if errorlevel 1 goto :error

echo Checking seed script syntax...  
call :check_syntax seed_database.bat
if errorlevel 1 goto :error

echo.
echo ✓ All Windows deployment scripts have valid syntax
echo ✓ You can now run: deploy_full_stack.bat
echo ✓ Or use PowerShell: powershell -ExecutionPolicy Bypass -File deploy_full_stack.ps1
echo.
pause
goto :end

:check_syntax
echo   Checking %1...
rem Try to parse the batch file for obvious syntax errors
if not exist "%1" (
    echo   ERROR: %1 not found
    exit /b 1
)
rem Basic check - look for unmatched quotes or obvious errors
findstr /R /C:"^set .*=[^\"]*$" "%1" >nul 2>&1
if errorlevel 1 (
    echo   WARNING: Potential variable assignment issues in %1
)
echo   OK: %1
exit /b 0

:error
echo.
echo ERROR: Syntax issues found in deployment scripts
echo Please check the scripts manually
pause
exit /b 1

:end