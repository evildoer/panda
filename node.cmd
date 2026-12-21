@echo off
rem ============================================================
rem  PANDAMIA BOT -- один файл на всё: и лаунчер, и шим Node.
rem
rem  Двойной клик (без аргументов) -- запуск бота, окно живое:
rem  Ctrl+C, затем Y -- бот остановлен, консоль осталась, можно
rem  делать git push и снова запускать: node . (или node.cmd).
rem  Закрыть окно -- команда exit.
rem
rem  node .                    -- то же самое из консоли.
rem  node script.js аргументы  -- обычный запуск скрипта.
rem
rem  Нет папки node_modules (скачали ZIP с GitHub) -- node.cmd сам
rem  поставит зависимости встроенным Node (npm ci) в этом же окне.
rem
rem  В этой папке `node` -- совместимая версия из папки (боту
rem  нужен Node >= 22, а системный бывает старым; native-модули
rem  в node_modules собраны именно под неё). Вне этой папки
rem  работает обычный системный node.
rem
rem  Кодировки: комментарии и сообщения -- по-русски в CP866,
rem  команды -- только ASCII. Свои сообщения печатаем при chcp 866
rem  (в UTF-8-консоли CP866 был бы мусором), а бот и npm работают
rem  при chcp 65001 (иначе русский текст бота -- мусор).
rem ============================================================
if /i "%~1"=="APP" goto app
if "%~1"=="" (cmd /K call "%~f0" APP & exit /b)
setlocal
chcp 65001 >nul 2>&1
set "NDIR="
set "NEXE="
for /f "delims=" %%E in ('dir /b /ad "%~dp0node-v*-win-x64" 2^>nul') do if exist "%~dp0%%E\node.exe" if not defined NDIR set "NDIR=%~dp0%%E"
if defined NDIR set "NEXE=%NDIR%\node.exe"
if not defined NEXE set "NEXE=node.exe"
if defined NDIR set "PATH=%NDIR%;%PATH%"
call :deps
if errorlevel 1 (endlocal & exit /b 1)
if /i "%~1"=="DEPS" (endlocal & exit /b 0)
"%NEXE%" %*
endlocal & exit /b %errorlevel%

:deps
rem v2.250 -- нет зависимостей: ставим сами (npm ci встроенным Node) в этом же окне
if exist "%~dp0node_modules\discord.js\package.json" exit /b 0
if not exist "%~dp0package-lock.json" exit /b 0
set "NPMCMD="
if defined NDIR if exist "%NDIR%\npm.cmd" set "NPMCMD=%NDIR%\npm.cmd"
if not defined NPMCMD goto deps_nonpm
chcp 866 >nul 2>&1
echo.
echo [node] Первый запуск: ставлю программы, которые нужны боту (npm ci).
echo [node] Нужен интернет. Это займёт около минуты, окно не закрывай.
echo.
call "%NPMCMD%" ci --prefix "%~dp0." --no-audit --no-fund
if errorlevel 1 goto deps_fail
echo.
echo [node] Готово: программы установлены.
chcp 65001 >nul 2>&1
exit /b 0
:deps_fail
echo.
echo [node] Не получилось поставить программы. Чаще всего это нет интернета.
echo [node] Проверь интернет и запусти node.cmd ещё раз (двойной клик по нему).
chcp 65001 >nul 2>&1
exit /b 1
:deps_nonpm
chcp 866 >nul 2>&1
echo [node] В папке бота нет встроенного Node (папки node-v*-win-x64).
echo [node] Скачай ZIP с ботом заново, распакуй целиком и запусти node.cmd.
chcp 65001 >nul 2>&1
exit /b 1

:app
chcp 65001 >nul 2>&1
set "NDIR="
for /f "delims=" %%E in ('dir /b /ad "%~dp0node-v*-win-x64" 2^>nul') do if exist "%~dp0%%E\node.exe" if not defined NDIR set "NDIR=%~dp0%%E"
if defined NDIR set "PATH=%NDIR%;%PATH%"
rem v2.247: no parenthesized block around %NDIR% -- a path with "(" or ")" (e.g. "panda-main (1)") breaks cmd parsing inside ( ... )
chcp 866 >nul 2>&1
if defined NDIR echo [node] Встроенный Node: %NDIR%
if not defined NDIR echo [node] Встроенный Node не найден -- запускаю системный node
title PANDAMIA BOT
pushd "%~dp0"
call "%~dp0node.cmd" DEPS
if errorlevel 1 (popd & exit /b 1)
chcp 866 >nul 2>&1
echo [%DATE% %TIME%] --- БОТ ЗАПУЩЕН. Остановить: Ctrl+C, затем Y. Запустить снова: node . ---
chcp 65001 >nul 2>&1
call "%~dp0node.cmd" .
chcp 866 >nul 2>&1
echo [%DATE% %TIME%] --- БОТ ОСТАНОВЛЕН. Запустить снова: node . ; закрыть окно: exit ---
chcp 65001 >nul 2>&1
popd
exit /b
