@echo off
setlocal EnableExtensions DisableDelayedExpansion

rem Exports each .mscz in the music repo to mxls\*.mxl, then commits and pushes them.
rem Scores whose .mxl is already up to date are skipped.
rem To force a full re-export, delete the .mxl files and run this again.

set "REPO=%USERPROFILE%\Documents\GitHub\music"

rem To use a specific MuseScore, put its full path here. Leave blank to auto-detect.
set "MSCORE="

for %%P in (
    "%ProgramFiles%\MuseScore 4\bin\MuseScore4.exe"
    "%ProgramFiles%\MuseScore 3\bin\MuseScore3.exe"
    "%ProgramFiles(x86)%\MuseScore 3\bin\MuseScore3.exe"
) do if not defined MSCORE if exist "%%~P" set "MSCORE=%%~P"

if not defined MSCORE (
    echo ERROR: MuseScore not found. Set MSCORE near the top of this script.
    exit /b 1
)

rem --- 1. Go to the repo ---
cd /d "%REPO%" || exit /b 1
if not exist "mxls\" mkdir "mxls" || exit /b 1

rem --- 2. Convert ---
rem Export to a temp folder first, so a failed export never replaces a good .mxl.
set "WORK=%TEMP%\export-mxl-%RANDOM%%RANDOM%"
mkdir "%WORK%" || exit /b 1

set /a FOUND=0
set /a CONVERTED=0
set /a FAILED=0
for %%F in (*.mscz) do (
    set /a FOUND+=1
    set "STALE=1"
    rem xcopy /D /L only lists the .mscz if it is newer than the .mxl. Nothing is copied.
    if exist "mxls\%%~nF.mxl" (
        set "STALE="
        xcopy /D /L /F /Y "%%F" "mxls\%%~nF.mxl" 2>nul | findstr /L /C:" -> " >nul && set "STALE=1"
    )
    if defined STALE (
        echo Converting "%%F"
        "%MSCORE%" -o "%WORK%\%%~nF.mxl" "%%F" && move /Y "%WORK%\%%~nF.mxl" "mxls\" >nul && (
            set /a CONVERTED+=1
        ) || (
            echo FAILED: "%%F"
            set /a FAILED+=1
        )
    )
)
rmdir /s /q "%WORK%"

if %FOUND% equ 0 (
    echo No .mscz files found in "%REPO%".
    exit /b 0
)
if %FAILED% gtr 0 (
    echo ERROR: %FAILED% conversion^(s^) failed. Nothing was committed.
    exit /b 1
)

rem --- 3. Stage, commit, push (only the .mxl files) ---
git add -- "mxls/*.mxl" || exit /b 1

git diff --cached --quiet -- "mxls/*.mxl"
if errorlevel 1 (
    git commit -m "Update MXL exports" -- "mxls/*.mxl" || exit /b 1
) else (
    echo No .mxl changes to commit.
)

git push || exit /b 1

set /a SKIPPED=FOUND-CONVERTED
echo Done: %CONVERTED% converted, %SKIPPED% already up to date.
exit /b 0
