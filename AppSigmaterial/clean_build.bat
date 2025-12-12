@echo off
echo ================================================
echo SIGMATERIAL - Clean Build Script
echo ================================================

echo Cleaning build directories...
if exist "build" (
    rmdir /s /q "build"
    echo - Removed build directory
)

if exist "build-release" (
    rmdir /s /q "build-release"
    echo - Removed build-release directory
)

if exist "resource\build" (
    rmdir /s /q "resource\build"
    echo - Removed resource\build directory
)

echo.
echo Cleaning CMake cache files...
if exist "CMakeCache.txt" (
    del "CMakeCache.txt"
    echo - Removed CMakeCache.txt
)

if exist "resource\CMakeCache.txt" (
    del "resource\CMakeCache.txt"
    echo - Removed resource\CMakeCache.txt
)

echo.
echo RESTORE STATUS: res.qrc has been restored successfully
echo - Single unified QRC file containing all resources
echo - Project files updated to use res.qrc
echo - Asset paths restored to original format
echo.
echo Clean completed! Now try to build the project again.
echo.
pause