@echo off
echo Stopping Apache Tomcat...
set "JAVA_HOME=C:\Program Files\Java\jdk-17"
set "CATALINA_HOME=C:\Users\Maha\Downloads\apache-tomcat-9.0.122-windows-x64\apache-tomcat-9.0.122"
call "%CATALINA_HOME%\bin\catalina.bat" stop
echo Apache Tomcat stopped.
