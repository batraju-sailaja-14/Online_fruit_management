@echo off
echo ========================================================
echo   Starting Online Fruit Shop Management System
echo ========================================================

set "JAVA_HOME=C:\Program Files\Java\jdk-17"
set "CATALINA_HOME=C:\Users\Maha\Downloads\apache-tomcat-9.0.122-windows-x64\apache-tomcat-9.0.122"

echo 1. Ensuring project is built and deployed...
call "%~dp0build.bat"

echo 2. Launching Apache Tomcat 9 Server...
start "Apache Tomcat - Online Fruit Shop" "%CATALINA_HOME%\bin\catalina.bat" run

ping 127.0.0.1 -n 4 > nul

echo 3. Opening Fruit Shop in your Web Browser...
start "" "http://localhost:8081/OnlineFruitShop/"

echo ========================================================
echo Application running at: http://localhost:8081/OnlineFruitShop/
echo Admin credentials: admin / admin123
echo Customer credentials: customer / customer123
echo ========================================================
