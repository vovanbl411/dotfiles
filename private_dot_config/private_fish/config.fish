set -x KIMI_DISABLE_TELEMETRY 1
set -gx CODEX_DISABLE_TELEMETRY 1
set -gx CODEX_DISABLE_ANALYTICS 1
set -gx OPENAI_DISABLE_TELEMETRY 1
set -gx OTEL_SDK_DISABLED true
set -gx OTEL_TRACES_EXPORTER none
set -gx OTEL_METRICS_EXPORTER none
set -gx OTEL_LOGS_EXPORTER none
set -gx DO_NOT_TRACK 1
set -gx SENTRY_DSN ""
set -gx NO_UPDATE_NOTIFIER 1
set -gx CODEX_DISABLE_UPDATE_CHECK 1

if status is-interactive; and isatty stdin; and set -l gpg_tty (tty)
    set -gx GPG_TTY "$gpg_tty"
    if test -w "$HOME/.gnupg"; and command -q gpg-connect-agent
        gpg-connect-agent updatestartuptty /bye > /dev/null 2>&1
    end
end

function fish_greeting
    echo Здарова, Заебал!
    echo The time is (set_color yellow)(date +%T)(set_color normal) and this machine is called $hostname
end

fish_add_path --path --global "$HOME/.cargo/bin" "$HOME/.npm-global/bin" "$HOME/.local/bin"
if command -q mise
    mise activate fish | source
end
