# Wine и Proton для инди-игр

Коротко: **Wine проще и легче**, Proton нужен только для игр в Steam.
Многие Unity-инди имеют нативную Linux-сборку — её стоит попробовать
первой, тогда ни Wine, ни Proton не понадобятся.

## Установка

```bash
./scripts/additional/install-wine.sh          # Wine + winetricks (рекомендуется)
./scripts/additional/install-wine.sh --steam  # Steam; Proton включается в нём
./scripts/additional/install-wine.sh --dry-run
./scripts/additional/install-wine.sh --yes
```

Скрипт рассчитан на Debian 13. Он включает архитектуру `i386`:
Wine — для 32-битных игр (`wine32:i386`), Steam — потому что ему нужен
`steam-libs-i386`. Это тянет заметный объём пакетов. `--steam` ставит
`steam-installer` из `contrib`.

Если `contrib`/`non-free` ещё не подключены, скрипт добавляет их в
`/etc/apt/sources.list` и делает `apt update`. `winetricks` при этом
ставится из upstream в `/usr/local/bin`, без зависимости от `contrib`.

## Если `wine32` не ставится

Частая причина — `libxkbcommon0:amd64` из `trixie-backports` (1.13.x),
а `libxkbcommon0:i386` в trixie только 1.7.0-2. Для multiarch версии
amd64 и i386 должны совпадать. Для стабильной системы откатить четыре
пакета:

```bash
sudo apt install --allow-downgrades \
  libxkbcommon0=1.7.0-2 \
  libxkbcommon-dev=1.7.0-2 \
  libxkbcommon-x11-0=1.7.0-2 \
  libxkbregistry0=1.7.0-2
```

Проверить:

```bash
apt-cache policy libxkbcommon0 libxkbcommon0:i386
```

Потом снова `./scripts/additional/install-wine.sh`. Включать `trixie-backports`
ради i386-версии 1.13 не нужно — это менее стабильный путь.

## Wine

Первый запуск любого `.exe` создаёт префикс `~/.wine`:

```bash
wine game.exe
winecfg
winetricks
```

Из Yazi и меню приложений используется `wine-exe` — он переходит в
каталог файла и запускает `wine app_name.exe`, чтобы игра искала
ресурсы относительно своей папки:

```bash
wine-exe /path/to/game.exe
```

Для 32-битной игры — отдельный префикс:

```bash
WINEARCH=win32 WINEPREFIX=~/.wine32 wine game.exe
```

Если не хватает библиотек, их добивают через `winetricks`:
`vcrun2019`, `dotnet48`, `d3dx9` и т.п. Каждый такой пакет лучше
ставить в отдельный префикс, чтобы не ломать остальные игры.

## Proton

Proton — это Steam Play, отдельной программы вне Steam нет. После
`--steam`:

1. Запустить `steam` и принять лицензию.
2. Настройки → Совместимость → включить Steam Play для всех игр.
3. Proton скачается при первом запуске игры.

Для не-Steam игр Proton неудобен: нужен `umu-launcher` или Lutris,
а это ещё один слой. Проще запустить `.exe` через Wine.

## Слабый Celeron N4120 и 4 ГБ ОЗУ

- **Нативная сборка сначала.** У Unity-игр она бывает чаще, чем кажется.
- **720p и низкие настройки.** 4 ГБ — главное ограничение, не видео.
- **Браузер закрыть.** Steam-клиент и браузер вместе съедают память.
- **Wine обычно легче Proton** на UHD 600: OpenGL/wined3d против
  Vulkan/DXVK. Для старых D3D9-игр разница заметна.
- **Swap/zram** помогают не падать, но не добавляют FPS.
- Anti-cheat и онлайн-игры в Wine/Proton часто не работают — это не
  чинится настройками.

## Ограничения

- 32-битные игры требуют `i386`, 64-битные — нет.
- Proton обновляется вместе со Steam; Wine — из репозитория Debian.
- На 4 ГБ даже нативные игры могут тормозить: это железо, а не слой
  совместимости.
