@echo off
REM 绕过 PowerShell 脚本执行策略，调用同目录的 set-domain.ps1
REM 用法：scripts\set-domain.cmd blog.example.com
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0set-domain.ps1" %*
pause
