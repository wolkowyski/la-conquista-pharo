@echo off
rem Abre La Conquista en Pharo 9. --interactive tiene que ir despues de la imagen.
start "" "%~dp0vm\Pharo.exe" "%~dp0LaConquista.image" --interactive
