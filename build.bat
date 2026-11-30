@echo off
setlocal EnableExtensions
set "MSYS2_BIN=C:\msys64\ucrt64\bin"
set "MSYS2_LIB=C:\msys64\ucrt64\lib"
set "PATH=%MSYS2_BIN%;%PATH%"
set "OUTPUT=MiniCraft3D.exe"
set "TEMP_OUTPUT=MiniCraft3D.new.exe"

if not exist "%MSYS2_BIN%\g++.exe" (
    echo MSYS2 UCRT64 GCC was not found at %MSYS2_BIN%.
    exit /b 1
)

for %%L in (libglfw3.a libglew32.a) do (
    if not exist "%MSYS2_LIB%\%%L" (
        echo.
        echo Required static library %%L was not found in %MSYS2_LIB%.
        echo Install or repair the MSYS2 UCRT64 GLFW and GLEW packages.
        exit /b 1
    )
)

if exist "%TEMP_OUTPUT%" del /q "%TEMP_OUTPUT%"

g++ main.cpp src/gameplay/gameplay.cpp -o "%TEMP_OUTPUT%" -std=c++17 -O2 -Wall -Wextra -DGLEW_STATIC -I "%MSYS2_BIN%\..\include" -L "%MSYS2_LIB%" -static-libgcc -static-libstdc++ -Wl,-Bstatic -lglfw3 -lglew32 -Wl,-Bdynamic -lopengl32 -lgdi32 -luser32 -lshell32
if errorlevel 1 (
    if exist "%TEMP_OUTPUT%" del /q "%TEMP_OUTPUT%"
    echo.
    echo Static build failed. The existing %OUTPUT% was left unchanged.
    exit /b 1
)

move /Y "%TEMP_OUTPUT%" "%OUTPUT%" >nul
if errorlevel 1 (
    if exist "%TEMP_OUTPUT%" del /q "%TEMP_OUTPUT%"
    echo.
    echo Could not replace %OUTPUT%. Make sure the game is closed and try again.
    exit /b 1
)

echo.
echo Static build successful.
echo GLFW, GLEW, libstdc++ and libgcc are linked into %OUTPUT%.
echo Windows system libraries such as opengl32.dll remain OS dependencies.
echo Distribute %OUTPUT% by itself; atlas.ppm is optional.
echo Run %OUTPUT%
