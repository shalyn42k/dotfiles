#!/usr/bin/env bash
# session.sh — демоны рига caelestia. Контракт: start|stop.
# Абсолютный путь к СИСТЕМНОМУ quickshell, а не голый `qs`: риг может
# префиксить PATH своей сборкой quickshell, и тогда голое имя поймало бы
# несовместимый бинарь. Так было с удалённым ригом end4 (март-сборка в
# ~/qs-test-prefix, падала на pragma DefaultEnv).
set -u
QS_SYS="/usr/bin/qs"
case "${1:-}" in
    start)
        # Сам шелл здесь НЕ запускаем: он уже есть в автозапуске рига
        # (`qs -c caelestia`), и rigger держит его в scope, который гасит на
        # следующем переключении. Второй `qs -d` отсюда каждый раз падал (один
        # экземпляр уже поднят), красил стадию daemons в fail, а если бы
        # поднялся — жил бы вне scope rigger.
        "$HOME/.local/bin/kbd-theme-sync" &
        ;;
    stop)
        "$QS_SYS" -c caelestia kill 2>/dev/null || true
        ;;
    *) echo "usage: session.sh start|stop" >&2; exit 1 ;;
esac
