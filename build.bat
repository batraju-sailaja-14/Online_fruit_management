@echo off
echo ========================================================
echo   Building Online Fruit Shop Management System
echo ========================================================

set "JAVA_HOME=C:\Program Files\Java\jdk-17"
set "TOMCAT_DIR=C:\Users\Maha\Downloads\apache-tomcat-9.0.122-windows-x64\apache-tomcat-9.0.122"
set "PROJECT_DIR=%~dp0"

echo [1/3] Compiling Java Servlet classes with javac...
if not exist "%PROJECT_DIR%WebContent\WEB-INF\classes" mkdir "%PROJECT_DIR%WebContent\WEB-INF\classes"

powershell -NoProfile -ExecutionPolicy Bypass -File "%PROJECT_DIR%compile.ps1"
if %errorlevel% neq 0 (
    echo [ERROR] Compilation failed!
    pause
    exit /b %errorlevel%
)
echo [SUCCESS] Java Servlets compiled.

echo [2/3] Deploying to Apache Tomcat webapps...
if exist "%TOMCAT_DIR%\webapps\OnlineFruitShop" (
    rmdir /s /q "%TOMCAT_DIR%\webapps\OnlineFruitShop"
)
xcopy /s /e /i /y "%PROJECT_DIR%WebContent" "%TOMCAT_DIR%\webapps\OnlineFruitShop" > nul
echo [SUCCESS] Deployed to Tomcat webapps\OnlineFruitShop

echo [3/3] Build completed successfully!
echo ========================================================
