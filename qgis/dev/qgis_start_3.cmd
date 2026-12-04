@echo off
REM QGIS starting bat
REM 	History:	First version / pos / 2024-08-29
REM				  	Add better parameter handling / pos / 2025-12-16
REM				  	add new environment variables & custom python scripts  / rekjuh / 2026-11-6
REM				  	add profiles, new parameters  / rekjuh & joonaris / 2026-10
REM				  	fix paths (relative to qgis folder), select profile, run custom python with --code / 2026-12-04

REM You can also execute this from command-line.
REM Optional parameter: nogui = do not use custom UI file
setlocal EnableExtensions

REM ---------------------------------------------------------------------------
REM		Custom settings
REM ---------------------------------------------------------------------------
SET QGIS_VERSION=3.40.7
SET QGIS_EXE_PATH=C:\Program Files\QGIS 3.40.7\bin\qgis-ltr-bin.exe
SET QGIS_PROFILE=kayttaja
REM ---------------------------------------------------------------------------

REM Check that we have QGIS executable
IF NOT EXIST "%QGIS_EXE_PATH%" (
	echo Not found QGIS executable in "%QGIS_EXE_PATH%"
	PAUSE
	GOTO EXIT
)

REM This script is in qgis\dev, all parameter files are relative to qgis folder
SET "DEV_DIR=%~dp0"
pushd "%~dp0.."
SET "QGIS_DIR=%CD%"
popd

REM Profiles are read from %QGIS_DIR%\qgis_profiles\profiles\<profile name>
REM (QGIS always adds "profiles" folder under QGIS_CUSTOM_CONFIG_PATH)
if exist "%QGIS_DIR%\qgis_profiles\profiles" SET "QGIS_CUSTOM_CONFIG_PATH=%QGIS_DIR%\qgis_profiles"
if not exist "%QGIS_DIR%\qgis_profiles\profiles\%QGIS_PROFILE%" echo NOTE: profile folder qgis_profiles\profiles\%QGIS_PROFILE% not found, QGIS creates a new empty profile
if exist "%QGIS_DIR%\parameters\qgis_global_settings.ini" SET "QGIS_GLOBAL_SETTINGS_FILE=%QGIS_DIR%\parameters\qgis_global_settings.ini"
if exist "%QGIS_DIR%\parameters\qgis_opencl_program_folder" SET "QGIS_OPENCL_PROGRAM_FOLDER=%QGIS_DIR%\parameters\qgis_opencl_program_folder"
if exist "%QGIS_DIR%\misc" SET "QGIS_LOG_FILE=%QGIS_DIR%\misc\qgis_log.log"

REM QGIS_LOG_FILE = all messages will be appended to this file rather than to stdout.
REM if exist "%QGIS_DIR%\misc\qgis_debug.log" SET "QGIS_DEBUG_FILE=%QGIS_DIR%\misc\qgis_debug.log"
REM If QGIS_DEBUG_FILE is not set, messages from all files are printed

REM Custom Python is run with --code: PYQGIS_STARTUP runs before iface exists,
REM --code runs after the main window is created (iface is available)
SET "QGIS_CODE_ARGS="
if exist "%QGIS_DIR%\parameters\custom_python.py" SET QGIS_CODE_ARGS=--code "%QGIS_DIR%\parameters\custom_python.py"

if exist "%DEV_DIR%pgservice.conf" (
 SET "PGSERVICEFILE=%DEV_DIR%pgservice.conf"
 echo Using local PGSERVICEFILE: %DEV_DIR%pgservice.conf
)

REM Custom UI file (optional)
SET "QGIS_CUSTOM_UI_FILE=%QGIS_DIR%\parameters\qgis_customization.ini"
SET guivar=%1

if "%guivar%" == "" (
	echo No parameter, proceed normally
) else (
	if "%guivar%"=="nogui" (
		echo No custom UI file in use
		SET "QGIS_CUSTOM_UI_FILE="
	) else (
		echo Using GUI file, if exists
	)
)

if not defined QGIS_CUSTOM_UI_FILE goto noguifile
if not exist "%QGIS_CUSTOM_UI_FILE%" goto noguifile

echo Start QGIS %QGIS_VERSION% with profile %QGIS_PROFILE% and custom UI file
START "QGIS 3.40.7 custom GUI" "%QGIS_EXE_PATH%" --profile %QGIS_PROFILE% --customizationfile "%QGIS_CUSTOM_UI_FILE%" %QGIS_CODE_ARGS%
goto exit

:noguifile
echo Start QGIS %QGIS_VERSION% with profile %QGIS_PROFILE%
START "QGIS 3.40.7" "%QGIS_EXE_PATH%" --profile %QGIS_PROFILE% %QGIS_CODE_ARGS%

:exit
echo Exiting
endlocal
REM EXIT


REM		End of command file
REM ------------------------------------------------------------------------------------
