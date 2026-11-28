@echo off
:: ============================================
:: CYBERDEFENCE OSINT TOOL
:: Brave Search API - Web + News
:: Usage: osint.bat
:: ============================================

setlocal EnableDelayedExpansion

:: CONFIG - put your key here or in a .env file
set "BRAVE_KEY=BSA...HERE"
set "OUTPUT_DIR=%USERPROFILE%\osint_reports"

:: Create output folder if missing
if not exist "%OUTPUT_DIR%" mkdir "%OUTPUT_DIR%"

:menu
cls
echo.
echo ============================================
echo   CYBERDEFENCE OSINT TOOL
echo   Brave Search API | v1.0
echo ============================================
echo.
echo   [1] Web Search
echo   [2] News Search
echo   [3] IP/Domain Recon
echo   [4] Threat Intel (CVE)
echo   [5] Tech Stack Fingerprint
echo   [6] Exit
echo.
set /p choice="Select option: "

if "%choice%"=="1" goto websearch
if "%choice%"=="2" goto newsearch
if "%choice%"=="3" goto iprecon
if "%choice%"=="4" goto cve
if "%choice%"=="5" goto techstack
if "%choice%"=="6" goto end
goto menu

:: ============================================
:: WEB SEARCH
:: ============================================
:websearch
set /p query="Enter search query: "
set /p count="Results (default 10): "
if "%count%"=="" set count=10

echo.
echo [^] Searching: %query%
echo.

curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=%query:^"=%26&count=%count%" > "%TEMP%\osint_web.json"

:: Parse results
echo.
echo ============================================
echo   RESULTS
echo ============================================
echo.
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_web.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  [' + $_.title + ']'); Write-Host ('    ' + $_.url); Write-Host ('    ' + $_.description.Substring(0, [Math]::Min(120, $_.description.Length))); Write-Host '' }"') do @echo %%i
echo.
echo Report saved to: %OUTPUT_DIR%\web_%date:~6,4%%date:~3,2%%date:~0,2%.txt
powershell -Command "(Get-Content '%TEMP%\osint_web.json' | ConvertFrom-Json).web.results | ForEach-Object { $_.title; $_.url; $_.description; '' }" > "%OUTPUT_DIR%\web_%date:~6,4%%date:~3,2%%date:~0,2%.txt"

pause
goto menu

:: ============================================
:: NEWS SEARCH
:: ============================================
:newsearch
set /p query="Enter news query: "
set /p count="Results (default 10): "
if "%count%"=="" set count=10

echo.
echo [^] News: %query%
echo.

curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/news/search?q=%query:^"=%26&count=%count%" > "%TEMP%\osint_news.json"

echo.
echo ============================================
echo   NEWS RESULTS
echo ============================================
echo.
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_news.json' | ConvertFrom-Json).results | ForEach-Object { Write-Host ('  [' + $_.meta.description + ']'); Write-Host ('    ' + $_.title); Write-Host ('    ' + $_.url); Write-Host ('    ' + $_.age); Write-Host '' }"') do @echo %%i
echo.
echo Report saved to: %OUTPUT_DIR%\news_%date:~6,4%%date:~3,2%%date:~0,2%.txt
powershell -Command "(Get-Content '%TEMP%\osint_news.json' | ConvertFrom-Json).results | ForEach-Object { $_.title; $_.url; $_.meta.description; $_.age; '' }" > "%OUTPUT_DIR%\news_%date:~6,4%%date:~3,2%%date:~0,2%.txt"

pause
goto menu

:: ============================================
:: IP / DOMAIN RECON
:: ============================================
:iprecon
set /p target="Enter IP or domain: "

echo.
echo ============================================
echo   RECON: %target%
echo ============================================
echo.

echo [1] Shodan-style search...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=%target+shodan+OR+censys+OR+port+scan&count=5" > "%TEMP%\osint_ip1.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_ip1.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.title); Write-Host ('    ' + $_.url); Write-Host '' }"') do @echo %%i

echo [2] Subdomain enumeration...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=site:%target&count=10" > "%TEMP%\osint_ip2.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_ip2.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.url); Write-Host ('    ' + $_.description.Substring(0, [Math]::Min(100, $_.description.Length))); Write-Host '' }"') do @echo %%i

echo [3] Breach/leak check...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=%target+breach+OR+leak+OR+exposed&count=5" > "%TEMP%\osint_ip3.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_ip3.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.title); Write-Host ('    ' + $_.url); Write-Host '' }"') do @echo %%i

echo.
echo Report saved to: %OUTPUT_DIR%\recon_%target%.txt
powershell -Command "Get-Content '%TEMP%\osint_ip1.json','%TEMP%\osint_ip2.json','%TEMP%\osint_ip3.json' | ForEach-Object { (ConvertFrom-Json $_).web.results | ForEach-Object { $_.title; $_.url; '' } }" > "%OUTPUT_DIR%\recon_%target%.txt" 2>nul

pause
goto menu

:: ============================================
:: CVE / THREAT INTEL
:: ============================================
:cve
set /p cve="Enter CVE or vulnerability: "

echo.
echo ============================================
echo   THREAT INTEL: %cve%
echo ============================================
echo.

echo [1] CVE details...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=%cve+CVE+OR+vulnerability+OR+exploit&count=5" > "%TEMP%\osint_cve1.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_cve1.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.title); Write-Host ('    ' + $_.url); Write-Host ('    ' + $_.description.Substring(0, [Math]::Min(150, $_.description.Length))); Write-Host '' }"') do @echo %%i

echo [2] Exploit availability...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=%cve+exploit+OR+PoC+OR+metasploit&count=5" > "%TEMP%\osint_cve2.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_cve2.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.title); Write-Host ('    ' + $_.url); Write-Host '' }"') do @echo %%i

echo [3] Vendor advisory...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=%cve+advisory+OR+patch+OR+fix&count=3" > "%TEMP%\osint_cve3.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_cve3.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.title); Write-Host ('    ' + $_.url); Write-Host '' }"') do @echo %%i

echo.
echo Report saved to: %OUTPUT_DIR%\cve_%cve%.txt

pause
goto menu

:: ============================================
:: TECH STACK FINGERPRINT
:: ============================================
:techstack
set /p target="Enter domain: "

echo.
echo ============================================
echo   TECH STACK: %target%
echo ============================================
echo.

echo [1] Server/stack...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=site:%target+OR+%22%target%22+server+OR+stack+OR+technology&count=10" > "%TEMP%\osint_tech1.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_tech1.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.title); Write-Host ('    ' + $_.url); Write-Host ('    ' + $_.description.Substring(0, [Math]::Min(120, $_.description.Length))); Write-Host '' }"') do @echo %%i

echo [2] CDN/Hosting...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=%target+CDN+OR+hosting+OR+cloudflare+OR+akamai&count=5" > "%TEMP%\osint_tech2.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_tech2.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.title); Write-Host ('    ' + $_.url); Write-Host '' }"') do @echo %%i

echo [3] Exposed endpoints...
curl -s -H "Accept: application/json" -H "X-Subscription-Token: %BRAVE_KEY%" "https://api.search.brave.com/res/v1/web/search?q=site:%target+admin+OR+login+OR+api+OR+wp-login&count=5" > "%TEMP%\osint_tech3.json"
for /f "delims=" %%i in ('powershell -Command "(Get-Content '%TEMP%\osint_tech3.json' | ConvertFrom-Json).web.results | ForEach-Object { Write-Host ('  ' + $_.url); Write-Host ('    ' + $_.description.Substring(0, [Math]::Min(100, $_.description.Length))); Write-Host '' }"') do @echo %%i

echo.
echo Report saved to: %OUTPUT_DIR%\tech_%target%.txt

pause
goto menu

:: ============================================
:: END
:: ============================================
:end
echo.
echo OSINT session complete.
echo Reports in: %OUTPUT_DIR%
echo.
pause
del "%TEMP%\osint_web.json" 2>nul
del "%TEMP%\osint_news.json" 2>nul
del "%TEMP%\osint_ip1.json" 2>nul
del "%TEMP%\osint_ip2.json" 2>nul
del "%TEMP%\osint_ip3.json" 2>nul
del "%TEMP%\osint_cve1.json" 2>nul
del "%TEMP%\osint_cve2.json" 2>nul
del "%TEMP%\osint_cve3.json" 2>nul
del "%TEMP%\osint_tech1.json" 2>nul
del "%TEMP%\osint_tech2.json" 2>nul
del "%TEMP%\osint_tech3.json" 2>nul
endlocal   
