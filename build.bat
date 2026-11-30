@echo off
setlocal EnableExtensions
set "MSYS2_BIN=C:\msys64\ucrt64\bin"
set "PATH=%MSYS2_BIN%;%PATH%"
set "OUTPUT=MiniCraft3D.exe"
set "TEMP_OUTPUT=MiniCraft3D.new.exe"

if not exist "%MSYS2_BIN%\g++.exe" (
    echo MSYS2 UCRT64 GCC was not found at %MSYS2_BIN%.
    exit /b 1
)

if exist "%TEMP_OUTPUT%" del /q "%TEMP_OUTPUT%"

g++ main.cpp src/gameplay/gameplay.cpp -o "%TEMP_OUTPUT%" -std=c++17 -O2 -Wall -Wextra -I C:\msys64\ucrt64\include -L C:\msys64\ucrt64\lib -lglfw3 -lglew32 -lopengl32 -lgdi32 -luser32 -lshell32
if errorlevel 1 (
    if exist "%TEMP_OUTPUT%" del /q "%TEMP_OUTPUT%"
    echo.
    echo Build failed. The existing %OUTPUT% was left unchanged.
    exit /b 1
)

for %%D in (glfw3.dll glew32.dll libstdc++-6.dll libgcc_s_seh-1.dll libwinpthread-1.dll) do (
    if not exist "%MSYS2_BIN%\%%D" (
        del /q "%TEMP_OUTPUT%" 2>nul
        echo.
        echo Required runtime library %%D was not found in %MSYS2_BIN%.
        echo Install or repair the MSYS2 UCRT64 GLFW and GLEW packages.
        exit /b 1
    )
)

move /Y "%TEMP_OUTPUT%" "%OUTPUT%" >nul
if errorlevel 1 (
    if exist "%TEMP_OUTPUT%" del /q "%TEMP_OUTPUT%"
    echo.
    echo Could not replace %OUTPUT%. Make sure the game is closed and try again.
    exit /b 1
)

for %%D in (glfw3.dll glew32.dll libstdc++-6.dll libgcc_s_seh-1.dll libwinpthread-1.dll) do (
    copy /Y "%MSYS2_BIN%\%%D" "%%D" >nul
    if errorlevel 1 (
        echo Failed to copy runtime library %%D.
        exit /b 1
    )
)

echo.
echo Build successful.
echo Runtime DLLs were copied beside %OUTPUT%.
echo Distribute the EXE together with all five DLL files.
echo Run %OUTPUT%
