@echo off
title SIGMATERIAL - Deployment Script
echo =========================================
echo SIGMATERIAL - Create Portable Version
echo =========================================
echo.

REM Check if executable exists in common build locations
set EXE_FOUND=0
set SOURCE_EXE=""

REM Check buildR_AppSigmaterial folder (main build location)
if exist "..\buildR_AppSigmaterial\resource\appAppSigmaterial.exe" (
    set SOURCE_EXE=..\buildR_AppSigmaterial\resource\appAppSigmaterial.exe
    set EXE_FOUND=1
)

REM Check build_AppSigmaterial folder (alternative build location)
if exist "..\build_AppSigmaterial\resource\appAppSigmaterial.exe" (
    set SOURCE_EXE=..\build_AppSigmaterial\resource\appAppSigmaterial.exe
    set EXE_FOUND=1
)

REM Check Qt Creator default build locations
if exist "build-Desktop_Qt_*-Release\resource\appAppSigmaterial.exe" (
    for /f %%i in ('dir /b "build-Desktop_Qt_*-Release\resource\appAppSigmaterial.exe" 2^>nul') do (
        set SOURCE_EXE=build-Desktop_Qt_*-Release\resource\appAppSigmaterial.exe
        set EXE_FOUND=1
    )
)

if exist "build-release\resource\appAppSigmaterial.exe" (
    set SOURCE_EXE=build-release\resource\appAppSigmaterial.exe
    set EXE_FOUND=1
)

if exist "build-Desktop_Qt_*-Debug\resource\appAppSigmaterial.exe" (
    for /f %%i in ('dir /b "build-Desktop_Qt_*-Debug\resource\appAppSigmaterial.exe" 2^>nul') do (
        set SOURCE_EXE=build-Desktop_Qt_*-Debug\resource\appAppSigmaterial.exe
        set EXE_FOUND=1
    )
)

if %EXE_FOUND%==0 (
    echo ERROR: Executable not found!
    echo.
    echo Please build the project first using Qt Creator:
    echo 1. Open Qt Creator
    echo 2. Load CMakeLists.txt
    echo 3. Build Project
    echo.
    echo Expected locations:
    echo - build-Desktop_Qt_*-Release\resource\appAppSigmaterial.exe
    echo - build-Desktop_Qt_*-Debug\resource\appAppSigmaterial.exe
    echo - build-release\resource\appAppSigmaterial.exe
    echo.
    pause
    exit /b 1
)

echo Found executable: %SOURCE_EXE%
echo.

REM Create deployment folder
if exist "deployment" (
    echo Cleaning previous deployment...
    rmdir /s /q "deployment"
)

echo Creating deployment folder...
mkdir deployment

REM Copy executable
echo Copying executable...
copy "%SOURCE_EXE%" "deployment\"

REM Try to find and run windeployqt
set WINDEPLOYQT_FOUND=0
set QT_PATHS=C:\Qt\6.8.0\mingw_64\bin C:\Qt\6.7.0\mingw_64\bin C:\Qt\6.5.0\mingw_64\bin C:\QtFramework\6.9.0\mingw_64\bin

for %%P in (%QT_PATHS%) do (
    if exist "%%P\windeployqt.exe" (
        echo Running windeployqt from %%P...
        "%%P\windeployqt.exe" --qmldir resource --compiler-runtime deployment\appAppSigmaterial.exe
        set WINDEPLOYQT_FOUND=1
        goto :windeployqt_done
    )
)

:windeployqt_done

if %WINDEPLOYQT_FOUND%==0 (
    echo WARNING: windeployqt not found!
    echo You may need to manually copy Qt DLLs
    echo Or run: windeployqt --qmldir resource deployment\appAppSigmaterial.exe
    echo.
)

REM Copy assets
if exist "assets" (
    echo Copying assets...
    xcopy "assets" "deployment\assets\" /e /i /y /q
) else (
    echo WARNING: assets folder not found
)

REM Copy database
if exist "sigmaterial.db" (
    echo Copying database...
    copy "sigmaterial.db" "deployment\"
)

REM Create launcher
echo Creating launcher script...
echo @echo off > "deployment\Jalankan_SIGMATERIAL.bat"
echo title SIGMATERIAL Application >> "deployment\Jalankan_SIGMATERIAL.bat"
echo echo Starting SIGMATERIAL... >> "deployment\Jalankan_SIGMATERIAL.bat"
echo start appAppSigmaterial.exe >> "deployment\Jalankan_SIGMATERIAL.bat"

REM Create readme
echo Creating README...
echo SIGMATERIAL Application > "deployment\README.txt"
echo ======================= >> "deployment\README.txt"
echo. >> "deployment\README.txt"
echo How to run: >> "deployment\README.txt"
echo 1. Double-click appAppSigmaterial.exe >> "deployment\README.txt"
echo 2. Or run Jalankan_SIGMATERIAL.bat >> "deployment\README.txt"
echo. >> "deployment\README.txt"
echo This is a portable version. >> "deployment\README.txt"
echo No installation required. >> "deployment\README.txt"

echo.
echo =========================================
echo DEPLOYMENT COMPLETED!
echo =========================================
echo.
echo Files created in: deployment\
echo Main executable: deployment\appAppSigmaterial.exe
echo Launcher script: deployment\Jalankan_SIGMATERIAL.bat
echo.
echo You can now:
echo 1. Copy 'deployment' folder to any Windows PC
echo 2. Run the application without installing Qt
echo 3. Distribute as portable application
echo.

REM Show deployment folder contents
echo Deployment contents:
dir deployment /b

echo.
set /p RUN_TEST="Test the application now? (y/n): "
if /i "%RUN_TEST%"=="y" (
    echo Starting application...
    start deployment\appAppSigmaterial.exe
)

echo.
echo Press any key to exit...
pause >nul
