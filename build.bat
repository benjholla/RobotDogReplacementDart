@echo off
REM Dockerized build wrapper for Windows (CMD / PowerShell)
REM Builds all Bambu-ready .3mf and Binary .stl dart models into exports\
setlocal enabledelayedexpansion

set "IMAGE_NAME=robot-dog-dart-builder:latest"
set "SCRIPT_DIR=%~dp0"
REM Strip trailing backslash so Docker volume mount quoting never breaks
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

set "REBUILD_IMAGE=0"
set "FORWARD_ARGS="

:parse_args
if "%~1"=="" goto :args_done
if /I "%~1"=="--rebuild-image" (
    set "REBUILD_IMAGE=1"
    shift
    goto :parse_args
)
if /I "%~1"=="-h" goto :show_help
if /I "%~1"=="--help" goto :show_help
set "FORWARD_ARGS=!FORWARD_ARGS! %1"
shift
goto :parse_args

:show_help
echo Usage: build.bat [wrapper options] [build options] [-D param=value ...]
echo.
echo Builds 3D-printable .3mf and Binary .stl dart models into exports\ using Docker.
echo.
echo Wrapper options:
echo   --rebuild-image   Force rebuilding the Docker builder image
echo   -h, --help        Show this help message
echo.
echo Build options ^(forwarded to scripts/build_models.sh inside Docker^):
echo   --part ^<name^>     Build only one variant ^(2pc_shaft, 2pc_tip, 2pc_tip_exact,
echo                     full_exact, full_split_halves, fit_test_single, fit_test_pack^)
echo   --render          Also regenerate PNG plots in renders\
echo   --no-verify       Skip watertight/manifold STL verification
echo   -D key=value      Override any parameter in cad/robot_dog_dart.scad
echo.
echo Examples:
echo   build.bat
echo   build.bat --part 2pc_shaft --part 2pc_tip
echo   build.bat --part 2pc_tip -D tip_bore_clearance=0.00
echo   build.bat --render
exit /b 0

:args_done
where docker >nul 2>nul
if errorlevel 1 (
    echo Error: Docker is not installed or not on PATH. 1>&2
    echo Install Docker Desktop for Windows and try again. 1>&2
    exit /b 1
)

docker info >nul 2>nul
if errorlevel 1 (
    echo Error: Docker daemon is not running. Please start Docker Desktop and try again. 1>&2
    exit /b 1
)

set "NEED_BUILD=%REBUILD_IMAGE%"
if "%NEED_BUILD%"=="0" (
    docker image inspect "%IMAGE_NAME%" >nul 2>nul
    if errorlevel 1 set "NEED_BUILD=1"
)

if "%NEED_BUILD%"=="1" (
    echo ==^> Building Docker image %IMAGE_NAME%...
    docker build -t "%IMAGE_NAME%" "%SCRIPT_DIR%"
    if errorlevel 1 exit /b 1
)

if not exist "%SCRIPT_DIR%\exports" mkdir "%SCRIPT_DIR%\exports"

echo ==^> Running containerized CAD build...
docker run --rm -v "%SCRIPT_DIR%:/work" "%IMAGE_NAME%" %FORWARD_ARGS%
exit /b %errorlevel%
