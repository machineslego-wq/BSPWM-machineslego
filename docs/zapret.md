# zapret — установка и управление DPI-bypass

`zapret` — обёртка над [zapret-discord-youtube-linux](https://github.com/Sergeydigl3/zapret-discord-youtube-linux)
(порт стратегий Flowseal для Linux). Это не официальный `zapret2`:
внутри `nfqws` и готовые `.bat`-стратегии, а не Lua-движок `nfqws2`.

Каталог по умолчанию — `~/.local/share/zapret-linux`. Переопределить
можно переменной `ZAPRET_DIR`:

```bash
ZAPRET_DIR=/opt/zapret zapret status
```

## Первая установка

Нужны `git`, `curl`, `nftables` (или `iptables`) и `sudo`. Если
чего-то нет, `zapret install` предложит доустановить это через `apt`.

```bash
zapret install
```

Что делает:
1. клонирует `Sergeydigl3/zapret-discord-youtube-linux` в `~/.local/share/zapret-linux`;
2. запускает `./service.sh download-deps --default` — скачивает `nfqws` и стратегии.

Сервис на этом шаге не включается: сначала нужна рабочая стратегия.

Дальше:

```bash
zapret tune       # авто-подбор под домены, которые спросит
zapret menu       # или ручное меню service.sh
zapret start      # запустить сервис
zapret status
```

`zapret tune youtube` — то же, но сразу по `www.youtube.com` и `youtu.be`.
Результаты: `auto_tune_results.txt` в каталоге zapret; выбранную стратегию
потом можно сохранить через `zapret menu` или `service.sh config set`.

## Обновление

```bash
zapret update     # git pull + download-deps
zapret restart    # если сервис уже запущен
```

Если стратегия перестала работать после обновления — `zapret tune`
заново или выбери другую через `zapret menu`.

## Статус

```bash
zapret status
```

Показывает:
- путь и короткий git-хеш;
- `conf.env` (`strategy`, `interface`, gamefilter);
- вывод `service.sh service status`;
- запущенные процессы `nfqws`.

Если zapret ещё не установлен, команда так и скажет и не будет падать
с трейсбеком.

## Остальные команды

| Команда | Что делает |
|---|---|
| `zapret start` | запустить сервис |
| `zapret stop` | остановить |
| `zapret restart` | перезапустить |
| `zapret menu` | интерактивное меню `service.sh` |
| `zapret strategies` | список доступных стратегий |
| `zapret logs` | `journalctl -u zapret_discord_youtube -f` |
| `zapret remove` | удалить сервис; каталог остаётся |

Имя systemd-юнита — `zapret_discord_youtube`. Если upstream его
переименует, `zapret logs` берёт имя из `src/lib/constants.sh`, а не
из хардкода.

## Ограничения

- Основной путь — `nftables`; upstream также умеет `iptables`, но он
  менее обкатан.
- Не запускай одновременно другой DPI-bypass (`zapret2`, GoodbyeDPI,
  `zapret-gtk` и т.п.) — правила nftables и NFQUEUE будут конфликтовать.
- `download-deps` и `service` требуют `sudo`; `status`, `strategies`
  и `logs` — нет.
- Авто-подбор перебирает стратегии и может идти долго. Это нормально:
  лучше один раз прогнать `zapret tune`, чем искать вручную.
