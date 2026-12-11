# Dotfiles

[English](README.md) · Русский

Персональная конфигурация рабочей станции под управлением Chezmoi. Редактируйте исходники, а не развёрнутые файлы. Основная рабочая копия — `~/myGit-repositories/dotfiles`; каталог `private_dot_config/` соответствует `~/.config/`.

## Управляемая конфигурация

- Umbriel 1.0.0: главный файл и модули запуска сеанса, ввода, мониторов, раскладки, оформления, анимаций, правил окон и сочетаний клавиш.
- `xdg-desktop-portal/umbriel-portals.conf` для сеанса Umbriel: бэкенды Umbriel и GTK, GNOME Keyring для Secret, Luciole с резервным GTK для FileChooser.
- Декларативный `config.toml` Noctalia, настройки потребителей тем GTK 3/4 и Qt 6, а также `environment.d/90-qt.conf`, который выбирает `qt6ct`.
- `luciole/settings.toml`: настройки файлового браузера и диалога выбора файлов.
- `yazi/yazi.toml`: настройки файлового менеджера и предпросмотра.
- `zellij/config.kdl`: набор сочетаний клавиш, выбор темы и поведение при запуске.
- `git/ignore`: глобальное исключение для личных настроек Claude Code в проектах (`**/.claude/settings.local.json`).

Конфигурация Umbriel и его профиль портала перенесены из `umbriel-config` в этот репозиторий. Больше не развёртывайте эти файлы из старого репозитория. Переопределениями из GUI управляет Noctalia. Настройки Kitty, оболочки и других не перечисленных здесь приложений не управляются этим репозиторием. `codex-config`, `freehand-config`, `tool-updater` и `asus-user-status-led` остаются отдельными проектами.

## Проверка и развёртывание

На новой машине установите Git, Chezmoi и Umbriel 1.0.0 с программой запуска сеанса. Для настроенного рабочего окружения установите Noctalia, бэкенды портала Umbriel и GTK, GNOME Keyring, Luciole и `qt6ct`. Установите Yazi и Zellij, если используете их конфигурации. Оформление также использует значки Papirus и шрифты Inter и Liberation Sans. Для работы всех сочетаний клавиш нужны указанные в модулях приложения и утилиты, в том числе Kitty, Firefox, Qalculate GTK, btop, `wpctl`, `playerctl`, `pavucontrol` и `brightnessctl`.

Примеры рассчитаны на Bash. На новой машине клонируйте исходники без развёртывания. Если основная рабочая копия уже существует, пропустите клонирование.

```bash
mkdir -p "$HOME/myGit-repositories"
git clone https://github.com/vovanbl411/dotfiles.git "$HOME/myGit-repositories/dotfiles"
```

В локальной конфигурации Chezmoi (по умолчанию `~/.config/chezmoi/chezmoi.toml`) задайте параметр верхнего уровня `sourceDir`: укажите абсолютный путь к рабочей копии для своего пользователя и сохраните остальные настройки.

```toml
sourceDir = "/home/YOUR_USER/myGit-repositories/dotfiles"
```

Проверьте путь к исходникам и откройте рабочую копию штатными командами Chezmoi, не передавая путь к источнику в аргументах. Чтобы выйти из оболочки, открытой `chezmoi cd`, выполните `exit`.

```bash
chezmoi source-path
chezmoi cd
```

Проверьте конфигурацию Umbriel и просмотрите изменения только выбранных целей перед развёртыванием:

```bash
umbriel config validate --json -c "$(chezmoi source-path)/private_dot_config/umbriel/config.toml"
targets=(~/.config/{umbriel,xdg-desktop-portal/umbriel-portals.conf,noctalia/config.toml,gtk-3.0,gtk-4.0,qt6ct,environment.d/90-qt.conf,luciole/settings.toml,yazi/yazi.toml,zellij/config.kdl,git/ignore})
chezmoi diff "${targets[@]}"
```

Валидация Umbriel должна вернуть `"valid": true` без диагностик. На новой машине проверьте в `outputs.toml` и `window-rules.toml` режимы и привязки мониторов. Если путь к HOME отличается, проверьте абсолютный путь к палитре в `qt6ct/qt6ct.conf`. Служба ASUS NumberPad и сочетание клавиш для `user-status-led` зависят от оборудования и требуют отдельной установки, если используются.

После проверки diff владелец может развернуть цели командой `chezmoi apply --interactive "${targets[@]}"`. Она записывает выбранную конфигурацию в `~/.config/`; если diff пуст, пропустите этот шаг. Развёрнутую конфигурацию Umbriel проверьте командой `umbriel config validate --json -c ~/.config/umbriel/config.toml`.

## Управление настройками Luciole, Yazi и Zellij

Chezmoi управляет проверенной базовой конфигурацией Luciole. После намеренных изменений в GUI проверьте `chezmoi diff ~/.config/luciole/settings.toml`, затем перенесите изменения в исходники командой `chezmoi re-add ~/.config/luciole/settings.toml` и проверьте diff исходников. Не добавляйте `colors.toml`, файлы блокировки и рабочие данные Luciole: палитрой управляет Noctalia.

Для Yazi Chezmoi управляет только `yazi/yazi.toml`. Noctalia управляет существующей привязкой темы в `yazi/theme.toml` и генерирует `yazi/flavors/noctalia.yazi/`.

Для Zellij Chezmoi управляет только `zellij/config.kdl`. Noctalia генерирует `zellij/themes/noctalia.kdl`; локальные экспорты сочетаний клавиш, раскладки, скачанные плагины и состояние сеансов остаются вне Chezmoi.

## Umbriel и генерация тем

`umbriel/config.toml` подключает соседние модули и файлы из `keybinds/` по относительным путям. Alt+Space открывает launcher Noctalia, Super+Space переключает раскладку клавиатуры. Необязательные локальные эффекты `acous_audio` и `acous_audio_16` не управляются и не нужны для работы.

Umbriel запускает Noctalia. Управляемая конфигурация Noctalia включает встроенные шаблоны для Umbriel, GTK, Qt и других потребителей. После развёртывания Noctalia сама создаёт `umbriel/noctalia.toml` и другие файлы тем; не добавляйте их в Chezmoi. Подключение файла в Umbriel необязательное, поэтому базовая конфигурация работает и до генерации.

## Персонализация Noctalia

`noctalia/config.toml` задаёт базовую конфигурацию для Noctalia 5.7.0. Изменения из GUI сохраняются в `settings.toml` в каталоге состояния Noctalia и имеют приоритет. Noctalia также управляет историями, кэшами, загруженными каталогами, подготовленными к запуску файлами плагинов и сгенерированными темами.

В базовой конфигурации включены одиннадцать community-шаблонов, которые генерируют файлы тем, не меняя основные конфиги приложений. Дополнительные шаблоны, которые могут менять конфиги, профили или установленные ресурсы, на новой машине не воспроизводятся; текущий выбор в GUI остаётся без изменений. Прежде чем добавлять конфиги приложений в Chezmoi, проверьте хуки включённых шаблонов. Например, встроенные хуки Kitty, btop и cava могут менять их основные конфиги. Сохраните имеющиеся импорты GTK и необязательное подключение палитры Umbriel, чтобы хукам не пришлось добавлять их.

При смене оборудования проверьте имена выходов для панели, дока, уведомлений, OSD и экрана блокировки, а также позиции виджетов экрана блокировки. Для закреплённых приложений нужны соответствующие desktop ID. Обои и видеоролики mpvpaper — внешние ресурсы: выбирайте и назначайте их локально. Точные назначения медиафайлов в базовую конфигурацию не входят.
