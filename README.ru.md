# Dotfiles

[English](README.md) · Русский

## Обзор

Персональная конфигурация рабочей станции под управлением Chezmoi. Основная рабочая копия — `~/myGit-repositories/dotfiles`. Редактируйте исходники, а не развёрнутые файлы; каталог `private_dot_config/` соответствует `~/.config/`.

## Управляемая конфигурация

Под управлением Chezmoi находится 52 файла:

- Umbriel: `umbriel/config.toml` и подключаемые по относительным путям модули запуска и окружения сеанса, ввода, мониторов, раскладки, оформления, анимаций, правил окон и сочетаний клавиш. `xdg-desktop-portal/umbriel-portals.conf` выбирает Umbriel и GTK по умолчанию, GNOME Keyring для Secret и Luciole с резервным GTK для FileChooser.
- Темы рабочего стола: `noctalia/config.toml`, настройки потребителей тем GTK 3/4 и Qt 6, а также `environment.d/90-qt.conf`, который выбирает `qt6ct`.
- Приложения: `luciole/settings.toml`, `yazi/yazi.toml`, `zellij/config.kdl`, `btop/btop.conf`, `htop/htoprc` и `fastfetch/config.jsonc`.
- Терминал и оболочки: `kitty/kitty.conf`, `glow/glow.yml`, `fish/config.fish`, `fish/conf.d/{abbreviations,fzf,zoxide}.fish`, `fish/functions/{abbrs,cat,ls}.fish`, `~/.bash_profile`, `~/.bashrc` и `~/.local/bin/fzf-preview`.
- Редакторы и Git: `zed/settings.json`, `Code/User/settings.json`, `nano/nanorc` и `nano/syntax/*.nanorc`, `git/config` (пейджер delta, навигация и номера строк) и `git/ignore` (исключает `**/.claude/settings.local.json`).

Если путь не начинается с `~/`, он указан относительно `~/.config/`.

## Требования

- **Базовые компоненты и рабочий стол:** Git, Chezmoi и Bash; Umbriel 1.0.0 с программой запуска сеанса; Noctalia 5.7.0; бэкенды портала Umbriel и GTK, GNOME Keyring, Luciole и `qt6ct`. Для оформления используются значки Papirus и шрифты Inter и Liberation Sans. Сочетания клавиш Umbriel используют Kitty, Firefox, Qalculate GTK, btop, `wpctl`, `playerctl`, `pavucontrol` и `brightnessctl`.
- **Терминал и консольные утилиты:** Kitty с `kitten` и шрифтом Noto Sans Mono, Fish, fzf, zoxide, `bat` и `lsd`. Помощник предпросмотра использует `/bin/sh`, `file`, `awk`, `rsvg-convert`, `bsdtar` и FFmpeg с поддержкой PNG; графику выводит Kitty через `icat`. Интеграции оболочек используют mise и `gpg-connect-agent` при наличии. Для некоторых сокращений нужны утилиты Gentoo/Portage с `doas`, systemd или `delta`. При необходимости установите Yazi, Zellij, btop, htop и Fastfetch; необязательный модуль Bluetooth в Fastfetch использует BlueZ (`bluetoothctl`). Для пейджера Git нужен `delta`.
- **Редакторы:** GNU nano 9.3 для управляемого `nanorc`. Zed и VS Code используют JetBrains Mono Nerd Font, запасной шрифт Maple Mono и соответствующие расширения Material Icon Theme. В VS Code используются `redhat.vscode-yaml`, `anthropic.claude-code`, расширение Kubernetes с Helm и kubectl, а также `noctalia.noctaliatheme` **0.0.5** для настроенной интеграции темы.

## Установка и развёртывание

На новой машине клонируйте исходники без развёртывания. Пропустите этот шаг, если рабочая копия уже есть.

```bash
mkdir -p "$HOME/myGit-repositories"
git clone https://github.com/vovanbl411/dotfiles.git "$HOME/myGit-repositories/dotfiles"
```

В локальной конфигурации Chezmoi (по умолчанию `~/.config/chezmoi/chezmoi.toml`) задайте параметр верхнего уровня `sourceDir`: укажите абсолютный путь к рабочей копии и сохраните остальные настройки.

```toml
sourceDir = "/home/YOUR_USER/myGit-repositories/dotfiles"
```

Перед развёртыванием на другой машине проверьте режимы и привязки мониторов в `umbriel/outputs.toml` и `umbriel/window-rules.toml`, а также имена выходов, позиции виджетов экрана блокировки и desktop ID закреплённых приложений в Noctalia. Обои и видеоролики mpvpaper хранятся локально. Пользовательская служба ASUS NumberPad и сочетание клавиш для `user-status-led` зависят от оборудования и требуют отдельной установки, если используются. Проверьте абсолютный путь к палитре в `qt6ct/qt6ct.conf` и пути редакторов, указанные ниже.

Штатными командами проверьте путь к исходникам, валидируйте конфигурацию Umbriel и просмотрите изменения (в примерах используется Bash):

```bash
chezmoi source-path
umbriel config validate --json -c "$(chezmoi source-path)/private_dot_config/umbriel/config.toml"
chezmoi diff
```

Umbriel должен вернуть `"valid": true` без диагностик. Убедитесь, что шаблон Fastfetch отключён, как описано ниже. Развёртывайте только проверенные изменения; при выборочном обновлении передайте одинаковые пути целей в `diff` и `apply`. Если diff пуст, пропустите развёртывание. После развёртывания проверьте файлы и повторите валидацию Umbriel:

```bash
chezmoi apply --interactive
chezmoi verify
umbriel config validate --json -c ~/.config/umbriel/config.toml
```

## Кто управляет настройками

- **Noctalia:** Umbriel запускает Noctalia. Chezmoi управляет базовой конфигурацией; переопределения из GUI в файле `settings.toml` в каталоге состояния Noctalia имеют приоритет. Noctalia управляет сгенерированными темами, палитрами, каталогами, ресурсами плагинов и рабочими данными. Оставляйте встроенные шаблоны Kitty, btop, GTK, Qt и Umbriel включёнными. Сохраняйте единственную строку `include themes/noctalia.conf` в Kitty, `color_theme = "noctalia"` в btop, импорты `noctalia.css` в GTK, путь к палитре Qt и необязательное подключение `noctalia.toml` в Umbriel. Umbriel работает без сгенерированной палитры; необязательные локальные эффекты `acous_audio` и `acous_audio_16` тоже не управляются Chezmoi.
- **bat, lsd и Glow:** Оставляйте community-шаблоны `bat`, `lsd` и `glow` включёнными: все три заданы в базовой конфигурации Noctalia. Noctalia создаёт `bat/themes/noctalia.tmTheme` и `lsd/colors.yaml`; её хуки задают выбор тем в `bat/config` и `lsd/config.yaml`, а также обновляют кэш bat. Эти файлы и `~/.cache/bat/` не управляются Chezmoi. Chezmoi управляет `glow/glow.yml`, а Noctalia — необходимым `glow/noctalia.json`. Noctalia должна создать этот файл, прежде чем Glow сможет использовать настроенную тему. Абсолютный путь привязан к этой рабочей станции: укажите другой путь при смене домашнего каталога или каталога конфигурации.
- **Другие темы:** Noctalia управляет `colors.toml` для Luciole, привязкой `theme.toml` и файлами `flavors/noctalia.yazi/` для Yazi, `themes/noctalia.kdl` для Zellij и `fzf/themes/noctalia.{fish,sh}` (автоматически не подключаются). У Fastfetch отдельная управляемая конфигурация со статическими цветами: **оставляйте community-шаблон Fastfetch в Noctalia отключённым**, в том числе в переопределениях из GUI, чтобы его хук не мог перезаписать `fastfetch/config.jsonc`.
- **Zed:** Chezmoi управляет настройками моделей, объявлением `codex-acp` из реестра и параметрами подключения `codebase-memory-mcp`. Учётные записи, установка MCP и его индекс остаются локальными. Для MCP задан исполняемый файл `/home/vladimir/.local/bin/codebase-memory-mcp`. Zed выбирает тему Ayu по системному режиму, а не отдельную тему, которую генерирует Noctalia.
- **VS Code:** Workspace Trust включён: недоверенные рабочие области могут открываться в ограниченном режиме, запрос при запуске показывается один раз, недоверенные файлы открываются в новом окне. В VS Code выбрана тема `NoctaliaTheme`; Noctalia записывает файл темы в каталог указанной версии расширения. Расширение Kubernetes использует явные локальные пути в `/home/vladimir/.local/state/vs-kubernetes/tools/`. На другой машине проверьте пути к исполняемым файлам, которые используют интеграции обоих редакторов; не рассчитывайте, что процессы, запущенные из рабочего окружения, найдут их по имени.
- **Git и локальные данные:** Git читает `~/.config/git/config` раньше `~/.gitconfig`, который может переопределить эти настройки. Храните данные автора, настройки подписи (включая `commit.gpgsign`) и помощников аутентификации в локальном `~/.gitconfig`; подключать один файл из другого не нужно. Учётные данные, расширения редакторов, кэши, истории, рабочие данные приложений и данные рабочих областей не управляются Chezmoi. MIME-ассоциации (`~/.config/mimeapps.list`) и глобальные настройки mise (`~/.config/mise/config.toml`, включая локальный выбор `opentofu`) намеренно остаются вне управления; настройки инструментов проектов хранятся в соответствующих проектах.
- **Отдельные проекты:** `codex-config`, `freehand-config`, `tool-updater` и `asus-user-status-led` остаются независимыми. Системная конфигурация, сборка пакетов, оверлеи и инфраструктура не входят в область этого репозитория.

### GNU nano

Nano сначала читает системный `nanorc`. Среди пользовательских настроек приоритет над `~/.config/nano/nanorc` может получить `~/.nanorc` или другой файл по пути `$XDG_CONFIG_HOME/nano/nanorc`. Управляемый файл не меняет `/etc/nanorc` и его подключения синтаксисов, использует цвета терминальной палитры Kitty/Noctalia и не переназначает клавиши. Позиции курсора и файлы блокировок создаёт nano; Chezmoi ими не управляет.

Локальное подключение дополняет установленные определения Gentoo подсветкой TOML (`.toml`), Fish (`.fish` и строки `#!` для Fish), HCL/Terraform/OpenTofu (`.hcl`, `.tf`, `.tfvars`, `.tofu`, `.tofuvars`), INI (включая `.ini`, `.cfg`, `.desktop`), юнитов systemd и их дополнений `.conf`, Dockerfile/Containerfile, конфигурации Git (например, `.gitconfig`, `.gitmodules`, `.git/config` и `~/.config/git/config`) и KDL (`.kdl`). JSON-варианты файлов Terraform сохраняют системную подсветку JSON. На другой машине проверьте, какие определения уже подключены системной конфигурацией, прежде чем добавлять те же синтаксисы локально.

Определения для TOML, Fish, HCL, INI, Dockerfile и конфигурации Git адаптированы из [scopatz/nanorc на ревизии `1aa64a8`](https://github.com/scopatz/nanorc/tree/1aa64a86cf4c750e4d4788ef1a19d7a71ab641dd). В файле TOML сохранено уведомление MIT; остальные пять распространяются по GPL-3.0-or-later (см. [текст GPL](LICENSES/GPL-3.0.txt)). Правила для systemd и KDL написаны для этого репозитория. Эти определения предназначены для подсветки, а не для проверки формата.

Команда `chezmoi diff --recursive ~/.config/nano` показывает только управляемые файлы nano, не развёртывая их. После развёртывания `nano --listsyntaxes` должен показать дополнительные и системные синтаксисы, в том числе `ebuild` и `/etc/portage` на этой рабочей станции Gentoo.

## Сопровождение

В Umbriel Alt+Space открывает меню запуска Noctalia, а Super+Space переключает раскладку клавиатуры.

Kitty запускает Fish напрямую; удалённое управление отключено, сокет не настраивается. Чтобы вступили в силу настройки, читаемые только при запуске, перезапустите Kitty. Bash остаётся оболочкой входа и переключается на Fish только при интерактивном входе с TTY, в том числе по SSH с PTY, если Fish доступен и не является родительским процессом. Bash без входа, запуск с `-c` и неинтерактивные сеансы не переключаются. Fish самостоятельно добавляет каталоги пользовательских инструментов, подключает mise при наличии и настраивает GnuPG только для интерактивного терминала. В Fish выбор файлов через fzf использует помощник предпросмотра, а выбор каталогов показывает дерево через `lsd`.

После намеренного изменения настроек в Luciole, btop или htop просмотрите diff нужного файла. Если изменения должны войти в базовую конфигурацию, перенесите в исходники только этот файл. Например:

```bash
chezmoi diff ~/.config/luciole/settings.toml
chezmoi re-add ~/.config/luciole/settings.toml
git -C "$(chezmoi source-path)" diff -- private_dot_config/luciole/private_settings.toml
```

Проверьте итоговый diff исходников. Перед изменением интеграций с темами проверьте, не записывают ли включённые хуки Noctalia данные в управляемые файлы; сохраняйте ожидаемые ими подключения и настройки выбора тем.
