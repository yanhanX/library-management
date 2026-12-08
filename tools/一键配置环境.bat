@echo off
chcp 936 >nul
cd /d "%~dp0"
echo 正在探测本机 JDK / Maven / Tomcat / MySQL 安装位置 ...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0一键配置环境.ps1"