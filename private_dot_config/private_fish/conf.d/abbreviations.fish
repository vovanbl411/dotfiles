if status is-interactive
    # Git
    abbr --add gst 'git status'
    abbr --add gd 'git diff'
    abbr --add gds 'git diff --staged'
    abbr --add gl 'git log --oneline --decorate -n 15'
    abbr --add gcm 'git commit -m'
    abbr --add gp 'git push'
    abbr --add ga 'git add'
    abbr --add gsw 'git switch'
    abbr --add gb 'git branch'
    abbr --add gf 'git fetch'
    abbr --add gsh 'git show'
    abbr --add gshs "git -c core.pager='delta --side-by-side' show"

    # Gentoo / Portage
    abbr --add eu 'equery uses'
    abbr --add esync 'doas emerge --sync'
    abbr --add eup 'doas emerge -auDNv'
    abbr --add einfo 'equery meta'
    abbr --add efiles 'equery files'
    abbr --add eowner 'equery belongs'

    # systemctl
    abbr --add sstat 'systemctl status'
    abbr --add sustat 'systemctl --user status'
    abbr --add sfail 'systemctl --failed'
    abbr --add sufail 'systemctl --user --failed'

    # journalctl
    abbr --add jb 'journalctl -b'
    abbr --add ju 'journalctl -u'
    abbr --add jf 'journalctl -fu'
    abbr --add juser 'journalctl --user'
    abbr --add juf 'journalctl --user -fu'

    # Files
    abbr --add ll 'ls -lah'
    abbr --add lt 'lsd --tree --depth 2'
end
