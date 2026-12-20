# Плагин шелла caelestia: из чего он собран и как собрать снова

Шелл caelestia — это две части, и их версии обязаны совпадать:

- **QML** — файлы интерфейса в `~/.config/quickshell/caelestia`;
- **плагин** — C++-модули `Caelestia.*` в `/usr/lib/qt6/qml/Caelestia`, собираются
  руками из сабмодуля `profiles/caelestia/shell`.

Сейчас обе части — коммит **`f7447a81`** (v2.5.0, 19.10.2026). На него и
закреплён сабмодуль.

## Что ломается, если версии разошлись

20.12.2026 плагин пересобрали из сабмодуля, сдвинутого на `bcbb5d5` (на 108
коммитов новее), а QML остался от `f7447a81`. Шелл запустился, но в логе
`IUtils is not defined` в `CachingImage.qml`: не грузились обои, картинки в
лаунчере, значки трея. Откат сабмодуля на старый закоммиченный `750e67d`
тоже не годится: там нет модуля `I18n`, который QML импортирует.

Правило: сабмодуль двигается только вместе с QML. Обновил одно — обнови и
пересобери другое, потом закоммить указатель сабмодуля.

## Собрать и установить

```bash
cd ~/dotfiles/profiles/caelestia/shell
git checkout "$(git -C ~/dotfiles ls-tree HEAD profiles/caelestia/shell | awk '{print $3}')"
cmake --fresh -S . -B ~/.cache/caelestia-plugin-build -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DGIT_REVISION="$(git rev-parse HEAD)" \
    -DENABLE_MODULES='extras;plugin' \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DINSTALL_LIBDIR=usr/lib/caelestia \
    -DINSTALL_QMLDIR=usr/lib/qt6/qml \
    -DINSTALL_QSCONFDIR=etc/xdg/quickshell/caelestia
cmake --build ~/.cache/caelestia-plugin-build
sudo cmake --install ~/.cache/caelestia-plugin-build
```

`-DGIT_REVISION` записывает коммит в `CMakeCache.txt` сборки: по нему
`rigger check caelestia` сверяет, из какой версии собран плагин.

## Проверить

```bash
# ни одной ненайденной библиотеки
for f in $(find /usr/lib/qt6/qml/Caelestia -name '*.so'); do ldd "$f" | grep 'not found'; done
```

Пусто — хорошо. Если что-то `not found` (так было 20.12 с `libsndio.so.7`
после обновления системы), виновата чужая библиотека, собранная под старую
версию: найти её по `objdump -p` и `pacman -Qo` и пересобрать, например
`paru -S --rebuild libcava`.

После установки переключиться на caelestia и посмотреть свежий лог шелла:
`qs log` по последнему каталогу в `/run/user/$UID/quickshell/by-id/`.
Ошибок `ReferenceError` про `Caelestia.*` быть не должно.
