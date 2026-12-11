function ls --wraps='lsd --group-directories-first --header' --description 'alias ls=lsd --group-directories-first --header'
    lsd --group-directories-first --header $argv
end
