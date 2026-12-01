@echo off
REM ============================================================
REM  Sube los cambios de Claude a la rama de PRUEBAS (desarrollo).
REM  No toca la app publicada. GitHub la revisa y compila sola.
REM  El mensaje del cambio esta en claude_mensaje.txt
REM  El resultado queda en claude_subir_log.txt
REM ============================================================
cd /d "%~dp0"
set LOG=claude_subir_log.txt
echo Subiendo cambios a la rama de pruebas...
echo ===== INICIO %date% %time% ===== > %LOG%
git add lib web android test pubspec.yaml pubspec.lock firestore.rules storage.rules .github .gitignore assets claude_subir.bat claude_publicar.bat >> %LOG% 2>&1
git commit -F claude_mensaje.txt >> %LOG% 2>&1
echo RESULTADO commit: %ERRORLEVEL% >> %LOG%
git push --force origin HEAD:desarrollo >> %LOG% 2>&1
echo RESULTADO push: %ERRORLEVEL% >> %LOG%
git log -1 --oneline >> %LOG% 2>&1
echo ===== FIN %date% %time% ===== >> %LOG%
echo Listo. Ya puedes cerrar esta ventana.
timeout /t 5 >nul
