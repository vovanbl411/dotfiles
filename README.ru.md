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
- `btop/btop.conf`, `htop/htoprc` и `fastfetch/config.jsonc`: настройки консольных мониторов и вывода сведений о системе.
- `zed/settings.json` и `Code/User/settings.json`: настройки редакторов и выбранных интеграций.
- `git/config`: переносимые настройки Git для delta.
- Kitty: `kitty/kitty.conf`.
- Fish: `fish/config.fish`, `fish/conf.d/{abbreviations,fzf,zoxide}.fish` и `fish/functions/{abbrs,cat,ls}.fish`.
- Bash: `~/.bash_profile` и `~/.bashrc`.
- fzf: исполняемый помощник предпросмотра `~/.local/bin/fzf-preview`.
- `git/ignore`: глобальное исключение для личных настроек Claude Code в проектах (`**/.claude/settings.local.json`).

Конфигурация Umbriel и его профиль портала перенесены из `umbriel-config` в этот репозиторий. Больше не развёртывайте эти файлы из старого репозитория. Переопределениями из GUI управляет Noctalia. Настройки приложений, не перечисленных здесь, не управляются этим репозиторием. `codex-config`, `freehand-config`, `tool-updater` и `asus-user-status-led` остаются отдельными проектами.

## Проверка и развёртывание

На новой машине установите Git, Chezmoi и Umbriel 1.0.0 с программой запуска сеанса. Для настроенного рабочего окружения установите Noctalia, бэкенды портала Umbriel и GTK, GNOME Keyring, Luciole и `qt6ct`. Установите Yazi и Zellij, если используете их конфигурации. Установите btop, htop и Fastfetch, если используете их конфигурации. Необязательный вывод состояния Bluetooth в Fastfetch использует BlueZ (`bluetoothctl`). Оформление также использует значки Papirus и шрифты Inter и Liberation Sans. Для работы всех сочетаний клавиш нужны указанные в модулях приложения и утилиты, в том числе Kitty, Firefox, Qalculate GTK, btop, `wpctl`, `playerctl`, `pavucontrol` и `brightnessctl`.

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
targets=(~/.config/{umbriel,xdg-desktop-portal/umbriel-portals.conf,noctalia/config.toml,gtk-3.0,gtk-4.0,qt6ct,environment.d/90-qt.conf,luciole/settings.toml,yazi/yazi.toml,zellij/config.kdl,git/ignore}
         ~/.config/{btop/btop.conf,htop/htoprc,fastfetch/config.jsonc}
         ~/.config/{zed/settings.json,Code/User/settings.json,git/config}
         ~/.config/kitty/kitty.conf ~/.config/fish/config.fish
         ~/.config/fish/conf.d/{abbreviations,fzf,zoxide}.fish
         ~/.config/fish/functions/{abbrs,cat,ls}.fish
         ~/.bash_profile ~/.bashrc ~/.local/bin/fzf-preview)
chezmoi diff "${targets[@]}"
```

Валидация Umbriel должна вернуть `"valid": true` без диагностик. На новой машине проверьте в `outputs.toml` и `window-rules.toml` режимы и привязки мониторов. Если путь к HOME отличается, проверьте абсолютный путь к палитре в `qt6ct/qt6ct.conf`. Служба ASUS NumberPad и сочетание клавиш для `user-status-led` зависят от оборудования и требуют отдельной установки, если используются.

Перед развёртыванием Fastfetch убедитесь, что его community-шаблон Noctalia отключён (см. ниже). После проверки diff владелец может развернуть цели командой `chezmoi apply --interactive "${targets[@]}"`. Она записывает выбранные файлы в домашний каталог; если diff пуст, пропустите этот шаг. Развёрнутую конфигурацию Umbriel проверьте командой `umbriel config validate --json -c ~/.config/umbriel/config.toml`.

## Kitty, оболочки и fzf

Kitty запускает Fish напрямую. Bash остаётся оболочкой входа и переключается на Fish только для интерактивного входа с TTY (в том числе по SSH с PTY), если Fish доступен и не является родительским процессом. Bash без входа, запуск с `-c` и неинтерактивные сеансы не переключаются. Fish самостоятельно добавляет каталоги пользовательских инструментов в `PATH`, подключает mise при наличии и настраивает GnuPG только для интерактивного терминала.

Для этой конфигурации нужны Kitty с `kitten` и шрифтом Noto Sans Mono, Fish, Bash, fzf, zoxide, `bat` и `lsd`. Помощник предпросмотра использует `/bin/sh`, `file`, `awk`, `rsvg-convert`, `bsdtar` и FFmpeg с поддержкой PNG. Для соответствующих интеграций нужны `gpg-connect-agent` и mise; сокращения используют Git (и `delta` для `gshs`), утилиты Gentoo/Portage с `doas` и инструменты systemd.

Удалённое управление Kitty намеренно выключено, сокет не настраивается. Изменения в исходниках не влияют на запущенные экземпляры. После развёртывания примените новый конфиг; чтобы убрать старые слушающие сокеты, закройте и заново откройте экземпляры Kitty: перезагрузка конфигурации сокеты не закрывает.

Noctalia генерирует `kitty/themes/noctalia.conf` и `fzf/themes/noctalia.{fish,sh}`. Не добавляйте их в Chezmoi. В `kitty.conf` сохранена единственная строка `include themes/noctalia.conf`, которую ожидает хук Noctalia. Скрипты темы fzf автоматически не подключаются.

## Управление настройками Luciole, Yazi и Zellij

Chezmoi управляет проверенной базовой конфигурацией Luciole. После намеренных изменений в GUI проверьте `chezmoi diff ~/.config/luciole/settings.toml`, затем перенесите изменения в исходники командой `chezmoi re-add ~/.config/luciole/settings.toml` и проверьте diff исходников. Не добавляйте `colors.toml`, файлы блокировки и рабочие данные Luciole: палитрой управляет Noctalia.

Для Yazi Chezmoi управляет только `yazi/yazi.toml`. Noctalia управляет существующей привязкой темы в `yazi/theme.toml` и генерирует `yazi/flavors/noctalia.yazi/`.

Для Zellij Chezmoi управляет только `zellij/config.kdl`. Noctalia генерирует `zellij/themes/noctalia.kdl`; локальные экспорты сочетаний клавиш, раскладки, скачанные плагины и состояние сеансов остаются вне Chezmoi.

## Управление настройками btop, htop и Fastfetch

Chezmoi управляет проверенными базовыми настройками btop и htop. После намеренных изменений в интерфейсе проверьте `chezmoi diff <цель>`, затем перенесите изменения командой `chezmoi re-add <цель>` и проверьте diff исходников. В качестве цели укажите `~/.config/btop/btop.conf` или `~/.config/htop/htoprc`.

Оставляйте встроенный шаблон btop в Noctalia включённым: он создаёт `btop/themes/noctalia.theme` и не меняет существующую настройку `color_theme = "noctalia"`. Если вы измените или отключите этот шаблон, пересмотрите настройку темы в управляемом файле. Не импортируйте сгенерированные темы и рабочие данные приложений.

Chezmoi управляет основным конфигом Fastfetch независимо от Noctalia: статические цвета не меняются вместе с её темой. Оставляйте community-шаблон Fastfetch в Noctalia отключённым, чтобы его хук не мог менять этот конфиг; не импортируйте `fastfetch/themes/noctalia.jsonc`. Импорт не меняет локальный выбор в GUI и не развёртывает конфиг. Если шаблон Fastfetch включён, владелец должен отключить только его в Noctalia, прежде чем проверять diff и развёртывать управляемый конфиг Fastfetch.

## Настройки редакторов и управление темами

Chezmoi управляет пользовательскими настройками Zed и VS Code, но не расширениями, данными аутентификации, рабочими областями или кэшами. В обоих редакторах используются JetBrains Mono Nerd Font, запасной шрифт Maple Mono и соответствующие расширения Material Icon Theme.

Zed сохраняет темы Ayu с выбором по системному режиму. Noctalia управляет отдельным сгенерированным файлом `zed/themes/noctalia.json`, который не выбран в настройках. Chezmoi управляет декларативными настройками моделей, объявлением `codex-acp` из реестра и параметрами подключения `codebase-memory-mcp`; доступ к учётным записям, установка MCP и его индекс остаются локальными. Команда MCP по-прежнему использует `/home/vladimir/.local/bin/codebase-memory-mcp`: поиск по имени при запуске Zed из рабочего окружения не проверен. На другой машине проверьте этот путь.

VS Code сохраняет `NoctaliaTheme`. Noctalia управляет сгенерированным файлом внутри `noctalia.noctaliatheme` 0.0.5; шаблон рассчитан на эту версию и путь расширения. Для форматирования YAML и настроек панели Claude Code используются `redhat.vscode-yaml` и `anthropic.claude-code`. Расширение Kubernetes сохраняет локальные пути к Helm и kubectl в `/home/vladimir/.local/state/vs-kubernetes/tools/`: автоматический поиск в процессе расширений при запуске из рабочего окружения не проверен. На другой машине проверьте эти пути. Workspace Trust включён: недоверенные рабочие области могут открываться в ограниченном режиме, запрос при запуске показывается один раз, а недоверенные файлы открываются в новом окне.

## Управление настройками Git

Chezmoi управляет `~/.config/git/config`: пейджером delta, навигацией и номерами строк. Для этих настроек установите `delta`. Git читает файл XDG раньше `~/.gitconfig`; второй файл может переопределять первый. Данные автора, подпись, `commit.gpgsign` и настройки помощников аутентификации остаются в `~/.gitconfig` под управлением владельца. Подключать один файл из другого не нужно. Управляемый `git/ignore` не меняется.

Для однократного переноса на существующей рабочей станции просмотрите diff файла XDG, затем разверните только этот файл:

```bash
chezmoi diff ~/.config/git/config
chezmoi apply --interactive ~/.config/git/config
```

Если в `~/.gitconfig` есть три проверенные дублирующие настройки, выполните проверку и очистку. Команды проверяют оба файла и удаляют только эти три локальные записи. После этого действующие значения должны читаться из `~/.config/git/config`: `delta`, `true` и `true`. Если проверка не пройдёт, разберите расхождение перед внесением изменений. На новой машине без дубликатов очистка не нужна.

```bash
(
    set -eu
    xdg="$HOME/.config/git/config"
    local_config="$HOME/.gitconfig"
    for entry in core.pager=delta delta.navigate=true delta.line-numbers=true; do
        key=${entry%%=*}
        expected=${entry#*=}
        if [[ $(git config --file "$xdg" --get-all "$key") != "$expected" ||
              $(git config --file "$local_config" --get-all "$key") != "$expected" ]]; then
            printf 'Unexpected value or count for %s; stop and review.\n' "$key" >&2
            exit 1
        fi
    done
    for key in core.pager delta.navigate delta.line-numbers; do
        git config --file "$local_config" --unset-all "$key"
        git -C "$HOME" config --show-scope --show-origin --get "$key"
    done
)
```

`~/.config/mimeapps.list` и глобальный файл `~/.config/mise/config.toml` намеренно не управляются Chezmoi. Существующая глобальная настройка `opentofu = "latest"` остаётся локальной; проектные настройки инструментов принадлежат соответствующим проектам.

## Umbriel и генерация тем

`umbriel/config.toml` подключает соседние модули и файлы из `keybinds/` по относительным путям. Alt+Space открывает launcher Noctalia, Super+Space переключает раскладку клавиатуры. Необязательные локальные эффекты `acous_audio` и `acous_audio_16` не управляются и не нужны для работы.

Umbriel запускает Noctalia. Управляемая конфигурация Noctalia включает встроенные шаблоны для Umbriel, GTK, Qt и других потребителей. После развёртывания Noctalia сама создаёт `umbriel/noctalia.toml` и другие файлы тем; не добавляйте их в Chezmoi. Подключение файла в Umbriel необязательное, поэтому базовая конфигурация работает и до генерации.

## Персонализация Noctalia

`noctalia/config.toml` задаёт базовую конфигурацию для Noctalia 5.7.0. Изменения из GUI сохраняются в `settings.toml` в каталоге состояния Noctalia и имеют приоритет. Noctalia также управляет историями, кэшами, загруженными каталогами, подготовленными к запуску файлами плагинов и сгенерированными темами.

В базовой конфигурации включены одиннадцать community-шаблонов, которые генерируют файлы тем, не меняя основные конфиги приложений. Дополнительные шаблоны, которые могут менять конфиги, профили или установленные ресурсы, на новой машине не воспроизводятся; текущий выбор в GUI остаётся без изменений. Прежде чем добавлять конфиги приложений в Chezmoi, проверьте хуки включённых шаблонов. Например, встроенные хуки Kitty, btop и cava могут менять их основные конфиги. Сохраните имеющиеся импорты GTK и необязательное подключение палитры Umbriel, чтобы хукам не пришлось добавлять их.

При смене оборудования проверьте имена выходов для панели, дока, уведомлений, OSD и экрана блокировки, а также позиции виджетов экрана блокировки. Для закреплённых приложений нужны соответствующие desktop ID. Обои и видеоролики mpvpaper — внешние ресурсы: выбирайте и назначайте их локально. Точные назначения медиафайлов в базовую конфигурацию не входят.
