@echo off
setlocal EnableExtensions
pushd "%~dp0"
if errorlevel 1 (
    echo Could not open the project directory.
    exit /b 1
)

if not exist "pubspec.yaml" (
    echo pubspec.yaml was not found. Run this file from the Flutter project.
    popd
    exit /b 1
)

set "CURRENT_VERSION="
for /f "tokens=2" %%V in ('findstr /b /c:"version:" "pubspec.yaml"') do set "CURRENT_VERSION=%%V"
if not defined CURRENT_VERSION (
    echo Could not find the version in pubspec.yaml.
    popd
    exit /b 1
)

set "VERSION_NAME="
set "VERSION_CODE="
for /f "tokens=1,2 delims=+" %%A in ("%CURRENT_VERSION%") do (
    set "VERSION_NAME=%%A"
    set "VERSION_CODE=%%B"
)
if not defined VERSION_CODE set "VERSION_CODE=0"

set "VERSION_MAJOR="
set "VERSION_MINOR="
set "VERSION_PATCH="
for /f "tokens=1-3 delims=." %%A in ("%VERSION_NAME%") do (
    set "VERSION_MAJOR=%%A"
    set "VERSION_MINOR=%%B"
    set "VERSION_PATCH=%%C"
)
if not defined VERSION_MAJOR goto invalid_version
if not defined VERSION_MINOR goto invalid_version
if not defined VERSION_PATCH goto invalid_version
echo(%VERSION_NAME%| findstr /r /x "[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*" >nul
if errorlevel 1 goto invalid_version
echo(%VERSION_CODE%| findstr /r /x "[0-9][0-9]*" >nul
if errorlevel 1 goto invalid_version

set /a NEXT_PATCH=VERSION_PATCH+1
set /a NEXT_CODE=VERSION_CODE+1
set "NEXT_VERSION=%VERSION_MAJOR%.%VERSION_MINOR%.%NEXT_PATCH%"

call :write_version "%NEXT_VERSION%+%NEXT_CODE%"
if errorlevel 1 (
    echo Could not update pubspec.yaml.
    popd
    exit /b 1
)

echo Building release APK %NEXT_VERSION% (version code %NEXT_CODE%)...
flutter build apk --release
if errorlevel 1 (
    echo Release build failed. Restoring the previous pubspec.yaml version.
    call :write_version "%CURRENT_VERSION%"
    popd
    exit /b 1
)

set "APK_DIR=build\app\outputs\flutter-apk"
if not exist "%APK_DIR%\app-release.apk" (
    echo Build completed, but app-release.apk was not found in "%APK_DIR%".
    popd
    exit /b 1
)

move /y "%APK_DIR%\app-release.apk" "%APK_DIR%\naiyyo_%NEXT_VERSION%.apk" >nul
if errorlevel 1 (
    echo Could not rename the release APK.
    popd
    exit /b 1
)

echo Created %APK_DIR%\naiyyo_%NEXT_VERSION%.apk
popd
exit /b 0

:invalid_version
echo pubspec.yaml must use a numeric version name such as 1.0.0 with an optional +build_number.
popd
exit /b 1

:write_version
powershell -NoProfile -ExecutionPolicy Bypass -Command "$path = 'pubspec.yaml'; $content = [IO.File]::ReadAllText($path); $pattern = [regex]::new('(?m)^version:.*$'); $updated = $pattern.Replace($content, 'version: %~1', 1); if ($updated -eq $content) { exit 1 }; [IO.File]::WriteAllText($path, $updated, [Text.UTF8Encoding]::new($false))"
exit /b %errorlevel%
