#!/bin/sh
lock() {
    i3lock
}

# Snapshot layouts/programs/Chrome windows while they still exist (see i3-session)
save_session() {
    "$HOME/.config/i3/scripts/i3-session" save >/dev/null 2>&1
}

case "$1" in
    lock)
        lock
        ;;
    save)
        save_session
        ;;
    logout)
        save_session
        i3-msg exit
        ;;
    suspend)
        #lock && systemctl suspend
        systemctl suspend
        ;;
    hibernate)
        #lock && systemctl hibernate
        systemctl hibernate
        ;;
    reboot)
        save_session
        systemctl reboot
        ;;
    shutdown)
        save_session
        systemctl poweroff
        ;;
    *)
        echo "Usage: $0 {lock|save|logout|suspend|hibernate|reboot|shutdown}"
        exit 2
esac

exit 0
