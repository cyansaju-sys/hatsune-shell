#!/bin/sh
# Lo que no dan los sensores de Plasma con un identificador fijo en cualquier equipo:
# temperaturas, ventiladores, batería, particiones e IP. Un dato por línea, separado con "|".
export LC_ALL=C

read_file() {
    cat "$1" 2>/dev/null
}

for hwmon in /sys/class/hwmon/hwmon*; do
    chip=$(read_file "$hwmon/name")
    for input in "$hwmon"/temp*_input "$hwmon"/fan*_input; do
        value=$(read_file "$input")
        [ -n "$value" ] || continue
        sensor=${input##*/}
        sensor=${sensor%_input}
        case $sensor in
            temp*) kind=temp ;;
            *) kind=fan ;;
        esac
        printf '%s|%s|%s|%s\n' "$kind" "$chip" "$(read_file "$hwmon/${sensor}_label")" "$value"
    done
done

# Solo las baterías del equipo, no las de mandos o ratones
for battery in /sys/class/power_supply/BAT*; do
    [ -r "$battery/capacity" ] || continue
    # Según el equipo se informa en energía (µWh) o en carga (µAh)
    unit=energy
    [ -r "$battery/energy_full" ] || unit=charge
    power=$(read_file "$battery/power_now")
    if [ -z "$power" ]; then
        current=$(read_file "$battery/current_now")
        voltage=$(read_file "$battery/voltage_now")
        [ -n "$current" ] && [ -n "$voltage" ] && power=$((current / 1000 * (voltage / 1000)))
    fi
    printf 'bat|%s|%s|%s|%s|%s|%s\n' "$(read_file "$battery/capacity")" "$(read_file "$battery/status")" \
        "$(read_file "$battery/${unit}_full")" "$(read_file "$battery/${unit}_full_design")" \
        "$(read_file "$battery/cycle_count")" "$power"
    break
done

# Una línea por dispositivo: btrfs monta el mismo varias veces
df -P -B1 -x tmpfs -x devtmpfs -x efivarfs -x overlay -x squashfs 2>/dev/null | awk '
    NR > 1 && !seen[$1]++ {
        mount = $6
        for (i = 7; i <= NF; i++) mount = mount " " $i
        printf "disk|%s|%s|%s\n", mount, $3, $2
    }'

ip -4 -o addr show scope global 2>/dev/null | awk '
    $2 !~ /^(docker|br-|veth|virbr)/ { sub("/.*", "", $4); printf "ip|%s|%s\n", $2, $4 }'
