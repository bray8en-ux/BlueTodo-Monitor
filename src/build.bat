@echo off
setlocal EnableExtensions

set "SRC_DIR=%~dp0"
for %%I in ("%SRC_DIR%..") do set "ROOT_DIR=%%~fI"
set "APP_DIR=%ROOT_DIR%\app"
set "OUT_EXE=%APP_DIR%\BlueTodo.exe"
set "CSC=%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"

echo ==================================================
echo  BlueTodo Monitor - Local Source Build Script
echo ==================================================

if not exist "%CSC%" (
    echo [ERROR] .NET Framework 4.x compiler not found:
    echo         %CSC%
    goto :fail
)

if not exist "%APP_DIR%\Microsoft.Web.WebView2.Core.dll" (
    echo [ERROR] Missing WebView2 dependency: %APP_DIR%\Microsoft.Web.WebView2.Core.dll
    goto :fail
)

if not exist "%APP_DIR%\Microsoft.Web.WebView2.WinForms.dll" (
    echo [ERROR] Missing WebView2 dependency: %APP_DIR%\Microsoft.Web.WebView2.WinForms.dll
    goto :fail
)

if not exist "%SRC_DIR%app.manifest" (
    echo [ERROR] Missing manifest: %SRC_DIR%app.manifest
    goto :fail
)

if not exist "%SRC_DIR%app.ico" (
    echo [ERROR] Missing icon: %SRC_DIR%app.ico
    goto :fail
)

echo [INFO] Compiler : %CSC%
echo [INFO] Output   : %OUT_EXE%
echo [INFO] Compiling C# host (x64, .NET Framework 4.x)...

"%CSC%" ^
    /nologo ^
    /target:winexe ^
    /platform:x64 ^
    /optimize+ ^
    /utf8output ^
    /win32manifest:"%SRC_DIR%app.manifest" ^
    /win32icon:"%SRC_DIR%app.ico" ^
    /out:"%OUT_EXE%" ^
    /r:System.dll ^
    /r:System.Core.dll ^
    /r:System.Drawing.dll ^
    /r:System.Windows.Forms.dll ^
    /r:"%APP_DIR%\Microsoft.Web.WebView2.Core.dll" ^
    /r:"%APP_DIR%\Microsoft.Web.WebView2.WinForms.dll" ^
    "%SRC_DIR%AssemblyInfo.cs" ^
    "%SRC_DIR%NativeMethods.cs" ^
    "%SRC_DIR%StorageHelper.cs" ^
    "%SRC_DIR%WidgetForm.cs" ^
    "%SRC_DIR%Program.cs"

if errorlevel 1 (
    echo [ERROR] Compilation failed with exit code %errorlevel%.
    goto :fail
)

echo.
echo [OK] Build succeeded: %OUT_EXE%
echo [INFO] SHA-256 checksum:
certutil -hashfile "%OUT_EXE%" SHA256
echo.
call :maybe_pause %1
exit /b 0

:fail
echo.
call :maybe_pause %1
exit /b 1

:maybe_pause
if /i "%~1"=="--no-pause" exit /b 0
echo %cmdcmdline% | find /i "/c" >nul
if not errorlevel 1 pause
exit /b 0
