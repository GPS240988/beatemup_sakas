@echo off
REM =========================================================================
REM tools/limpar_vercel.bat
REM Limpeza automatica de deploys antigos da Vercel
REM =========================================================================

set "KEEP_COUNT=%~1"
if "%KEEP_COUNT%"=="" set "KEEP_COUNT=3"

echo [Vercel Clean] Iniciando limpeza de deploys antigos (mantendo os ultimos %KEEP_COUNT% + producao)...
python "%~dp0cleanup_vercel_deployments.py" --execute --keep %KEEP_COUNT%
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [ERRO] Ocorreu uma falha na limpeza. Verifique as mensagens acima.
    pause
    exit /b %ERRORLEVEL%
)
echo.
echo [Vercel Clean] Limpeza concluida com sucesso!
pause

