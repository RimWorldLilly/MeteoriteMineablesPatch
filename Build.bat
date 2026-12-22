@echo off
setlocal

cd /d "%~dp0"

where dotnet >nul 2>&1
if errorlevel 1 (
    echo [ERROR] .NET SDK를 찾을 수 없습니다.
    exit /b 1
)

dotnet build "MeteoriteMineablesPatch.sln" --configuration Release --nologo
set "BUILD_RESULT=%ERRORLEVEL%"

if not "%BUILD_RESULT%"=="0" (
    echo [ERROR] 빌드에 실패했습니다.
    exit /b %BUILD_RESULT%
)

echo [SUCCESS] 빌드가 완료되었습니다.
exit /b 0
