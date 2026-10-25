function fish_greeting
    set_color normal
    chafa ~/Pictures/recodex.png
    #chafa -s 35x20 ~/Pictures/robul.png
    date
    echo \n
    echo "Battery: "
    upower -i $(upower -e | grep 'BAT') | grep -E "state|percentage"
    echo \n

end
