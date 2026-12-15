@echo off
rem Ally Handheld Console : lance le jeu sans la fenetre du lanceur (reglages dans options.ini).
rem "Ally Handheld Console.cmd -Bilan" affiche le bilan de la derniere partie.
title Ally Handheld
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\lancer-ally.ps1" %*
pause
