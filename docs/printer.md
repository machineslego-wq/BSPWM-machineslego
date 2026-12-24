# HP LaserJet MFP M28a — печать и сканирование

МФУ с USB-подключением: печать, копирование, сканирование. Сети и
Wi-Fi у модели `a` нет, поэтому всё идёт через один USB-кабель.

Установка и настройка — `scripts/additional/install-printer.sh` (вне `install.sh`,
как LAMP и zram).

## Как устроено

- `ipp-usb` публикует USB-принтер как IPP-over-USB на `127.0.0.1`,
  `avahi` объявляет его службой `_ipp._tcp`.
- CUPS создаёт очередь с моделью `everywhere` (PWG Raster/URF) —
  отдельный драйвер HP для печати не нужен.
- `sane-airscan` сканирует по eSCL через тот же `ipp-usb`.
- `hplip` ставится как запасной драйвер, но `hpaio` для этой модели
  виснет на несколько минут, поэтому скрипт его отключает.
  Очередь `hp:/usb` не создаётся: `ipp-usb` и `hplip` не могут
  одновременно владеть устройством.

Диагностика: `ipp-usb check`, `ipp-usb status`.

## Установка

```bash
./scripts/additional/install-printer.sh
```

Скрипт ставит `cups`, `cups-filters`, `cups-pk-helper`,
`system-config-printer`, `ipp-usb`, `avahi-daemon`, `libnss-mdns`,
`usbutils`, `sane-utils`, `sane-airscan`, `simple-scan`, `hplip`, затем:

- включает `cups` и `avahi-daemon`, при необходимости стартует `ipp-usb`;
- добавляет пользователя в группы `lpadmin` и `lp` — нужен повторный вход;
- отключает `hpaio` в `/etc/sane.d/dll.d/hplip`;
- создаёт очередь `HP-LaserJet-MFP-M28a`, ставит её по умолчанию и A4
  (печать вручную с двух сторон: автодуплекса у M28a нет).

Принтер лучше включить и подключить заранее. Если его не было,
после подключения — `./scripts/additional/install-printer.sh --add`.

## Каждый день

| Что | Как |
|---|---|
| Печать | `lp -d HP-LaserJet-MFP-M28a файл` или Ctrl+P в приложении |
| Настройки CUPS | <http://localhost:631> |
| Настройки в GTK | `system-config-printer` |
| Сканирование | `simple-scan` |
| Скан из консоли | `scanimage -L`, затем `scanimage -d airscan:… -o out.png` |
| Состояние | `./scripts/additional/install-printer.sh --status` |
| Тестовый скан | `./scripts/additional/install-printer.sh --scan-test` |

## Если не работает

| Симптом | Проверить |
|---|---|
| Печать молчит | `ipp-usb status`, `driverless`, `lpstat -v`; переподключить USB; `journalctl -u cups -n 50` |
| Нет сканера | `scanimage -L` — должно быть `airscan:e0:HP LaserJet MFP M28a …`; `systemctl status ipp-usb` |
| `scheduler is not running` | `sudo systemctl start cups` |
| Веб-интерфейс не пускает | группа `lpadmin` и повторный вход |
| Скан идёт 4 минуты и падает | выбран `hpaio`; он должен быть отключён, скан — через `airscan` |

## Запасной путь: hplip

Только печать, сканирование при этом не работает.

```bash
sudo systemctl stop ipp-usb && sudo systemctl mask ipp-usb
sudo lpadmin -x HP-LaserJet-MFP-M28a
sudo hp-setup -i      # USB, PPD «HP LaserJet MFP M28-M31»
```

Вернуться к обычной схеме:

```bash
sudo systemctl unmask ipp-usb && sudo systemctl start ipp-usb
./scripts/additional/install-printer.sh --add
```

Проприетарный плагин HP (`hp-plugin`) для M28a не нужен.
