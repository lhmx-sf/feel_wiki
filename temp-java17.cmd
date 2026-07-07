@echo off
setlocal enabledelayedexpansion
set "JAVA_HOME=C:\Users\lhmx\.jdks\ms-17.0.19"
set "PATH=%JAVA_HOME%\bin;D:\software\apache-maven-3.9.11\bin;%PATH%"
echo JAVA_HOME=!JAVA_HOME!
where java
where mvn.cmd
mvn.cmd -version
