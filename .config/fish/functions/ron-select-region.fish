function ron-select-region
    load-color-vars

    set -l format "$argv[1]"
    set -l background (test -n "$color0"; and echo "$(echo $color0)69"; or echo "#d0d0d0aa")
    set -l border (test -n "$color7"; and echo "$color7"; or echo "#ffffff")

    set -l args -b $background -c $border -w 3
    if test -n "$format"
        set -a args -f $format
    end

    slurp $args
end
