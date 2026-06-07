@echo off
chcp 65001 >nul
title Balatro

REM ============================================
REM  如果 Godot 不在以下路径，请自行修改
REM ============================================
set GODOT=C:\Program Files\Godot\Godot_v4.6-stable_win64.exe

if not exist "%GODOT%" (
    echo Error: Cannot find %GODOT%
    echo Please edit StartGame.bat and set the correct Godot path.
    pause
    exit /b 1
)

"%GODOT%" --path "%~dp0"
