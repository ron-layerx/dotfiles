# no process spawn: on the work mac every process start costs ~260ms
function ron-theme-get
    read -l theme <?~/.cache/theme; or set theme dark
    echo $theme
end
