@echo off
chcp 936 >nul
setlocal enabledelayedexpansion
echo ==========================================
echo   图书管理系统 环境自检
echo ==========================================
echo.

echo [1/7] JDK
where java >nul 2>nul
if errorlevel 1 ( echo   [X] 找不到 java，检查 JAVA_HOME 与 PATH ) else ( java -version 2>&1 | findstr /i "version" )
echo.

echo [2/7] Maven
where mvn >nul 2>nul
if errorlevel 1 ( echo   [X] 找不到 mvn，用源码构建时才需要 ) else ( mvn -v 2>&1 | findstr /i "Apache Maven" )
echo.

echo [3/7] MySQL
sc query MySQL | find "RUNNING" >nul
if errorlevel 1 (
  echo   [X] MySQL 服务未运行，执行: net start MySQL
) else (
  echo   [OK] 服务运行中
)
"C:\mysql8\bin\mysql.exe" -uroot -proot -N -e "select concat('   [OK] 可连接, 版本 ', version());" 2>nul
if errorlevel 1 echo   [X] root/root 连不上，请改 jdbc.properties 的账号密码
"C:\mysql8\bin\mysql.exe" -uroot -proot -N -e "use library_db; select concat('   [OK] library_db 已导入, 图书 ', count(*), ' 本') from t_book;" 2>nul
if errorlevel 1 echo   [X] library_db 不存在，请双击 导入数据库.bat
echo.

echo [4/7] Tomcat
if "%CATALINA_HOME%"=="" set "CATALINA_HOME=%TC%"
if not exist "%CATALINA_HOME%\bin\startup.bat" (
  echo   [X] 找不到 Tomcat: %CATALINA_HOME%
  goto :afterTomcat
)
for %%p in ("%CATALINA_HOME%") do set "TCNAME=%%~nxp"
echo   [OK] 目录: %CATALINA_HOME%
echo   [OK] 版本标识: !TCNAME!
echo !TCNAME! | findstr /i /c:"-10." /c:"-11." /c:"-12." >nul
if not errorlevel 1 (
  echo   [X] 版本过高！必须是 Tomcat 9.x，10/11/12 使用 jakarta.* 命名空间，部署本应用会 404 或 500
)
:afterTomcat
netstat -ano | findstr ":8080" | findstr "LISTENING" >nul
if errorlevel 1 ( echo   [X] 8080 未监听，Tomcat 没起来，双击 启动.bat ) else ( echo   [OK] 8080 正在监听 )
echo.

echo [5/7] 部署文件
if exist "%CATALINA_HOME%\webapps\library-management.war" (
  echo   [OK] 有 library-management.war
) else (
  if exist "%CATALINA_HOME%\webapps\library-management\WEB-INF\web.xml" (
    echo   [OK] 有已解压目录
  ) else (
    echo   [X] webapps 下没有本项目，请复制 03-部署包\library-management.war 进去
  )
)
if exist "%CATALINA_HOME%\webapps\library-management" (
  if not exist "%CATALINA_HOME%\webapps\library-management\WEB-INF" (
    echo   [X] 存在半残目录 webapps\library-management，删掉它再重启 Tomcat
  )
)
echo.

echo [6/7] 应用日志中的启动失败
if exist "%CATALINA_HOME%\logs\localhost.%date:~0,4%-%date:~5,2%-%date:~8,2%.log" (
  findstr /c:"启动失败" "%CATALINA_HOME%\logs\localhost.%date:~0,4%-%date:~5,2%-%date:~8,2%.log" >nul
  if not errorlevel 1 echo   [X] 日志里有 Context 启动失败，多半是数据库连不上，见 04-文档\README.md 的 404 排查
)
echo   [OK] 检查完成（无输出表示未发现启动失败记录）
echo.

echo [7/7] 访问测试
powershell -NoProfile -Command "try{ $r=Invoke-WebRequest -UseBasicParsing -Uri 'http://localhost:8080/library-management/login' -TimeoutSec 8; Write-Host ('   [OK] 登录页 HTTP ' + $r.StatusCode) }catch{ Write-Host '   [X] 访问失败，等待 20 秒再试（war 解压中）' }"
echo.
echo 地址: http://localhost:8080/library-management/login
echo 账号: admin / 123456
echo 日志: %CATALINA_HOME%\logs\library-management.log
pause
