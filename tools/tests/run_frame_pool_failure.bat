@echo off
setlocal
cd /d "%~dp0..\.."
if errorlevel 1 exit /b 1
if not "%~2"=="" goto usage
if "%~1"=="" (
    set "TEST_MODE=release"
    set "TEST_FLAGS=/MT /O2 /DNDEBUG"
) else if /i "%~1"=="debug" (
    set "TEST_MODE=debug"
    set "TEST_FLAGS=/MTd"
) else if /i "%~1"=="release" (
    set "TEST_MODE=release"
    set "TEST_FLAGS=/MT /O2 /DNDEBUG"
) else goto usage
set "TEST_DIR=build\tests\frame_pool_failure\%TEST_MODE%"
if not exist "%TEST_DIR%" mkdir "%TEST_DIR%"
if not exist "%TEST_DIR%" exit /b 1
for %%I in ("%TEST_DIR%") do set "TEMP=%%~fI"
set "TMP=%TEMP%"
cl /nologo /std:c++latest /EHsc /Gy %TEST_FLAGS% /DNOMINMAX /I src /I thirdparty\dxsdk\Include /Fo%TEST_DIR%\ /Fe%TEST_DIR%\test.exe tools\tests\frame_pool_failure.cpp src\hyperlib\memory\frame_pool.cpp /link /OPT:REF user32.lib
if errorlevel 1 exit /b 1
"%TEST_DIR%\test.exe"
exit /b %errorlevel%

:usage
echo Usage: %~nx0 [debug^|release] 1>&2
exit /b 1
