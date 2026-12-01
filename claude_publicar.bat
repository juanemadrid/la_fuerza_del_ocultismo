@echo off
REM ============================================================
REM  PUBLICA la version probada en la app real (rama main).
REM  Usar solo cuando Claude confirme que las pruebas salieron bien.
REM ============================================================
cd /d "%~dp0"
set LOG=claude_subir_log.txt
echo Publicando la version probada...
echo ===== PUBLICAR %date% %time% ===== > %LOG%
git push origin HEAD:main >> %LOG% 2>&1
echo RESULTADO publicar: %ERRORLEVEL% >> %LOG%
git log -1 --oneline >> %LOG% 2>&1
echo ===== FIN %date% %time% ===== >> %LOG%
echo Listo. Ya puedes cerrar esta ventana.
timeout /t 5 >nul
