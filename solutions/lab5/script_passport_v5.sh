#!/bin/bash


TMP_DIR="PASSPORT/tmp"
LOG_DIR="PASSPORT/log"
LOG_FILE="${LOG_DIR}/report.log"
SUDO_CMD="" 
PATH="$PATH:/usr/sbin:/sbin"

#die: сообщение об ошибке в stderr и выход
die() {
    echo "[ОШИБКА] $*" >&2
    exit 1
}

#usage: справка при -h
usage() {
    cat <<EOF
Использование: $0 [-h] [файл_отчёта]

Скрипт инвентаризации системы с аудитом безопасности.
Формат отчёта: v5

Параметры:
  файл_отчёта   Путь к итоговому файлу (по умолчанию: PASSPORT/inventory.txt)
  -h            Показать эту справку и выйти

Требования: запуск от root или от пользователя с sudo.
EOF
    exit 0
}

#cleanup: удаление временных файлов
cleanup() {
    if [ -d "$TMP_DIR" ]; then
        find "$TMP_DIR" -name "*.tmp" -delete 2>/dev/null
    fi
}

#check_privileges: проверка прав
check_privileges() {
    if [ "$(id -u)" -eq 0 ]; then
        SUDO_CMD=""
        echo "[INFO] Запущено от root."
        return 0
    fi

    if id -nG | grep -qw sudo && command -v sudo &>/dev/null; then
        SUDO_CMD="sudo"
        echo "[INFO] Запущено от $(whoami) с правами sudo."
        return 0
    fi

    die "Недостаточно прав. Запустите от root или от пользователя из группы sudo."
}

#check_tool: проверка наличия утилиты
#$1 — имя команды, $2 — имя пакета
check_tool() {
    local tool="$1"
    local package="${2:-$1}"
    if ! command -v "$tool" &>/dev/null; then
        echo "[ПРЕДУПРЕЖДЕНИЕ] Утилита '$tool' не найдена. Установите: sudo apt install $package" >&2
        return 1
    fi
    return 0
}

#write_section: запись раздела в отчёт
#$1 — заголовок, $2 — путь к .tmp файлу
write_section() {
    local title="$1"
    local tmp_file="$2"
    {
        echo "=== ${title} ==="
        if [ -f "$tmp_file" ] && [ -s "$tmp_file" ]; then
            cat "$tmp_file"
        else
            echo "(нет данных)"
        fi
        echo ""
    } >> "$OUTPUT_FILE"
}


log_run() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | format=v5 | user=$(whoami) | report=${OUTPUT_FILE}"  >> "$LOG_FILE"
}


# Если передан -h — показать справку и выйти
[ "$1" = "-h" ] || [ "$1" = "--help" ] && usage


OUTPUT_FILE="${1:-PASSPORT/inventory.txt}"



check_privileges


mkdir -p "$TMP_DIR" "$LOG_DIR"


trap cleanup EXIT INT TERM


#  ЭТАП 1: СБОР СЫРЫХ ДАННЫХ во временные файлы


echo "[INFO] Этап 1: сбор данных..."


date                          > "$TMP_DIR/date.tmp"
hostname                      > "$TMP_DIR/host.tmp"
{ whoami; echo "---"; who; }  > "$TMP_DIR/userinfo.tmp"
pwd                           > "$TMP_DIR/directory.tmp"
ls                            > "$TMP_DIR/files.tmp"

uname -s   > "$TMP_DIR/kernel_name.tmp"
uname -r   > "$TMP_DIR/kernel_release.tmp"
uname -m   > "$TMP_DIR/arch.tmp"

grep -E '^VERSION_ID=' /etc/os-release | cut -d= -f2 | tr -d '"' > "$TMP_DIR/version_os.tmp"

grep -m1 'model name' /proc/cpuinfo | awk -F': ' '{print $2}'  > "$TMP_DIR/cpu_model.tmp"
grep -m1 'cpu MHz'    /proc/cpuinfo | awk -F': ' '{print $2}'  > "$TMP_DIR/cpu_mhz.tmp"

nproc                                       > "$TMP_DIR/cores.tmp"
lscpu | grep -i 'cache'                     > "$TMP_DIR/cache.tmp"
free -h | awk '/^Mem:/ {print $2}'           > "$TMP_DIR/memory.tmp"

{
    cat /sys/class/dmi/id/board_vendor 2>/dev/null
    cat /sys/class/dmi/id/board_name   2>/dev/null
} > "$TMP_DIR/board.tmp"

{
    cat /sys/class/dmi/id/bios_version 2>/dev/null
    cat /sys/class/dmi/id/bios_date    2>/dev/null
} > "$TMP_DIR/bios.tmp"

lspci > "$TMP_DIR/pci.tmp" 2>/dev/null


#Пользователи
{
    while IFS=: read -r username _ uid _; do
        if [ "$uid" -ge 1000 ] 2>/dev/null || [ "$username" = "root" ]; then

            echo "Пользователь: $username (UID=$uid)"

            groups_list=$(id -nG "$username" 2>/dev/null)
            echo "  Группы: ${groups_list:-н/д}"

            pw_change=$(LC_ALL=C $SUDO_CMD chage -l "$username" 2>/dev/null | grep "Last password change" | sed 's/.*: //')
            echo "  Последняя смена пароля: ${pw_change:-н/д}"

            last_login=""
            if command -v lastlog2 &>/dev/null; then
                last_login=$($SUDO_CMD lastlog2 -u "$username" 2>/dev/null | tail -1 | awk '{$1=""; sub(/^ /,""); print}')
            elif command -v lslogins &>/dev/null; then
                last_login=$(lslogins --logins="$username" --noheadings -o LAST-LOGIN 2>/dev/null | xargs)
            fi
            echo "  Последний вход: ${last_login:-(нет данных)}"
            echo ""
        fi
    done < <(getent passwd)
} > "$TMP_DIR/users.tmp"

#Параметры sshd
{
    if check_tool sshd openssh-server; then
        echo "Эффективные параметры (sshd -T):"
        echo ""

        PARAMS="permitrootlogin port logingracetime maxauthtries passwordauthentication pubkeyauthentication"

        for param in $PARAMS; do
            value=$($SUDO_CMD sshd -T 2>/dev/null | grep -i "^${param} " | head -1 | awk '{print $2}')

            if grep -riqE "^\s*${param}\b" /etc/ssh/sshd_config /etc/ssh/sshd_config.d/ 2>/dev/null; then
                src="[задан явно]"
            else
                src="[по умолчанию]"
            fi

            echo "  $param = ${value:-н/д} $src"
        done
    else
        echo "(sshd не установлен)"
    fi
} > "$TMP_DIR/sshd.tmp"

#5 процессов по памяти
ps -eo pid,ppid,user,%mem,cmd --sort=-%mem | head -6 > "$TMP_DIR/top5mem.tmp"

#Подозрительные учётные записи
{
    echo "Пользователи с пустым паролем в /etc/shadow:"
    empty=$($SUDO_CMD awk -F: '$2 == "" {print "  " $1}' /etc/shadow 2>/dev/null)
    echo "${empty:-  (не найдены)}"
    echo ""

    echo "Пользователи с UID=0 (кроме root):"
    uid0=$(awk -F: '$3 == 0 && $1 != "root" {print "  " $1}' /etc/passwd 2>/dev/null)
    echo "${uid0:-  (не найдены)}"
} > "$TMP_DIR/suspicious.tmp"

#SUID
{
    echo "В /usr/bin:"
    suid_bin=$(find /usr/bin -perm -4000 -ls  2>/dev/null)
    echo "${suid_bin:-  (не найдены)}"
    echo ""
    echo "В /usr/sbin:"
    suid_sbin=$(find /usr/sbin -perm -4000 -ls  2>/dev/null)
    echo "${suid_sbin:-  (не найдены)}"
} > "$TMP_DIR/suid.tmp"

#Диски
{
    if check_tool lsblk util-linux && check_tool blockdev util-linux; then
        echo "Устройство | Объём | Сектор (Б) | Секторов | Модель"

        while IFS= read -r line; do
            eval "$line"
            [ "$TYPE" != "disk" ] && continue

            sector_size=$($SUDO_CMD blockdev --getss "$NAME" 2>/dev/null)
            sectors_count=$($SUDO_CMD blockdev --getsz "$NAME" 2>/dev/null)
            model=$(echo "$MODEL" | xargs)

            echo "${NAME:-—} | ${SIZE:-—} | ${sector_size:-—} | ${sectors_count:-—} | ${model:-—}"
        done < <(LC_ALL=C lsblk -dpn -e7 -P -o NAME,TYPE,SIZE,MODEL 2>/dev/null)
    fi
} > "$TMP_DIR/disks.tmp"

#Разделы
{
    if check_tool lsblk util-linux && check_tool blkid util-linux; then
        echo "Раздел | Диск | Размер | Таблица разделов | PARTUUID"

        while IFS= read -r disk_line; do
            eval "$disk_line"
            [ "$TYPE" != "disk" ] && continue

            disk_name="$NAME"
            disk_pttype="$PTTYPE"
            if [ -z "$disk_pttype" ]; then
                disk_pttype=$(LC_ALL=C $SUDO_CMD blkid -o value -s PTTYPE "$disk_name" 2>/dev/null)
            fi

            has_parts=0
            while IFS= read -r part_line; do
                eval "$part_line"
                [ "$TYPE" != "part" ] && continue

                has_parts=1
                pttype="${PTTYPE:-$disk_pttype}"
                partuuid="$PARTUUID"
                if [ -z "$partuuid" ]; then
                    partuuid=$(LC_ALL=C $SUDO_CMD blkid -o value -s PARTUUID "$NAME" 2>/dev/null)
                fi

                echo "${NAME:-—} | ${PKNAME:-$disk_name} | ${SIZE:-—} | ${pttype:-—} | ${partuuid:-—}"
            done < <(LC_ALL=C lsblk -pn -e7 -P -o NAME,PKNAME,TYPE,SIZE,PTTYPE,PARTUUID "$disk_name" 2>/dev/null)

            # Если на диске нет разделов — выводим строку с прочерками
            if [ "$has_parts" -eq 0 ]; then
                echo "— | ${disk_name} | — | ${disk_pttype:-—} | —"
            fi
        done < <(LC_ALL=C lsblk -dpn -e7 -P -o NAME,TYPE,PTTYPE 2>/dev/null)
    fi
} > "$TMP_DIR/partitions.tmp"

#Файловые системы
{
    if check_tool lsblk util-linux && check_tool blkid util-linux; then
        echo "Устройство | Тип | UUID | Метка | Размер | Занято | Исп.%"
        seen=""

        while IFS= read -r line; do
            eval "$line"

            # Пропускаем уже выведенные устройства (LV на нескольких PV повторяются)
            if echo "$seen" | grep -qxF "$NAME"; then
                continue
            fi

            # Пропускаем внутренние служебные суб-тома зеркала LVM
            if echo "$NAME" | grep -qE '_r(meta|image)_[0-9]+$'; then
                continue
            fi

            # Пропускаем сами диски без ФС и всё лишнее (например, CD-ROM)
            if [ "$TYPE" = "disk" ] && [ -z "$FSTYPE" ]; then
                continue
            fi
            if [ "$TYPE" != "part" ] && [ "$TYPE" != "lvm" ] && [ "$TYPE" != "disk" ] && ! echo "$TYPE" | grep -q '^raid'; then
                continue
            fi

            seen="${seen}${NAME}"$'\n'

            fstype="$FSTYPE"
            uuid="$UUID"
            label="$LABEL"

            if [ -z "$fstype" ]; then
                fstype=$(LC_ALL=C $SUDO_CMD blkid -o value -s TYPE "$NAME" 2>/dev/null)
            fi
            if [ -z "$uuid" ] && [ -n "$fstype" ]; then
                uuid=$(LC_ALL=C $SUDO_CMD blkid -o value -s UUID "$NAME" 2>/dev/null)
            fi
            if [ -z "$label" ] && [ -n "$fstype" ]; then
                label=$(LC_ALL=C $SUDO_CMD blkid -o value -s LABEL "$NAME" 2>/dev/null)
            fi

            fs_size="${SIZE:-—}"
            fs_used="—"
            fs_pcent="—"

            if [ -n "$MOUNTPOINT" ] && [ "$MOUNTPOINT" != "[SWAP]" ] && [ -d "$MOUNTPOINT" ]; then
                df_info=$(LC_ALL=C $SUDO_CMD df -PhT "$MOUNTPOINT" 2>/dev/null | awk 'NR==2 {print $3, $4, $6}')
                if [ -n "$df_info" ]; then
                    read -r fs_size fs_used fs_pcent <<< "$df_info"
                fi
            fi

            echo "${NAME:-—} | ${fstype:-—} | ${uuid:-—} | ${label:-—} | ${fs_size:-—} | ${fs_used:-—} | ${fs_pcent:-—}"
        done < <(LC_ALL=C lsblk -f -pn -e7 -P -o NAME,TYPE,FSTYPE,UUID,LABEL,SIZE,MOUNTPOINT 2>/dev/null)
    fi
} > "$TMP_DIR/filesystems.tmp"

#Точки монтирования
{
    if check_tool findmnt util-linux; then
        echo "Смонтированные дисковые ФС:"
        echo "Источник | Точка монтирования | Тип | Опции"

        while IFS= read -r line; do
            eval "$line"
            echo "$SOURCE" | grep -q '^/dev/' || continue
            echo "$SOURCE" | grep -q '^/dev/loop' && continue

            echo "${SOURCE:-—} | ${TARGET:-—} | ${FSTYPE:-—} | ${OPTIONS:-—}"
        done < <(LC_ALL=C findmnt --real -n -P -o SOURCE,TARGET,FSTYPE,OPTIONS 2>/dev/null)

        echo ""
        echo "Сверка с /etc/fstab:"
        if [ -r /etc/fstab ]; then
            unmounted=0
            while read -r fs_dev fs_mnt fs_type fs_opts _ _ || [ -n "$fs_dev" ]; do
                [ -z "$fs_dev" ] && continue
                echo "$fs_dev" | grep -q '^#' && continue
                [ "$fs_type" = "swap" ] || [ "$fs_mnt" = "none" ] && continue

                if findmnt -rn --mountpoint "$fs_mnt" &>/dev/null; then
                    echo "  [смонтировано]    $fs_mnt ($fs_type) <- $fs_dev"
                else
                    echo "  [НЕ СМОНТИРОВАНО] $fs_mnt ($fs_type) <- $fs_dev"
                    unmounted=$((unmounted + 1))
                fi
            done < /etc/fstab
            echo "Несмонтированных записей в /etc/fstab: $unmounted"
        else
            echo "  (нет доступа к /etc/fstab)"
        fi
    fi
} > "$TMP_DIR/mounts.tmp"

#LVM
{
    if ! command -v pvs &>/dev/null || ! command -v vgs &>/dev/null || ! command -v lvs &>/dev/null; then
        echo "LVM не используется"
    else
        pv_data=$(LC_ALL=C $SUDO_CMD pvs --noheadings 2>/dev/null | xargs)
        vg_data=$(LC_ALL=C $SUDO_CMD vgs --noheadings 2>/dev/null | xargs)
        lv_data=$(LC_ALL=C $SUDO_CMD lvs --noheadings 2>/dev/null | xargs)

        if [ -z "$pv_data" ] && [ -z "$vg_data" ] && [ -z "$lv_data" ]; then
            echo "LVM не используется"
        else
            echo "Физические тома (PV):"
            LC_ALL=C $SUDO_CMD pvs --separator=' | ' -o pv_name,vg_name,pv_fmt,pv_attr,pv_size,pv_free 2>/dev/null
            echo ""

            echo "Группы томов (VG):"
            LC_ALL=C $SUDO_CMD vgs --separator=' | ' -o vg_name,pv_count,lv_count,vg_attr,vg_size,vg_free,vg_extent_size 2>/dev/null
            echo ""

            echo "Логические тома (LV):"
            LC_ALL=C $SUDO_CMD lvs --separator=' | ' -o lv_name,vg_name,lv_attr,lv_size,segtype,copy_percent,origin 2>/dev/null
            echo ""

            echo "Отображение и устройства LV:"
            LC_ALL=C $SUDO_CMD lvs -a --separator=' | ' -o lv_name,vg_name,lv_attr,lv_size,segtype,copy_percent,devices 2>/dev/null
        fi
    fi
} > "$TMP_DIR/lvm.tmp"

#Docker
{
    if ! check_tool docker docker-ce; then
        echo "Docker не установлен"
    elif ! systemctl is-active --quiet docker; then
        echo "Docker установлен, служба не запущена"
    else
        client_ver=$($SUDO_CMD docker version --format '{{.Client.Version}}' 2>/dev/null)
        server_ver=$($SUDO_CMD docker version --format '{{.Server.Version}}' 2>/dev/null)
        echo "Версия клиента: ${client_ver:-н/д}"
        echo "Версия сервера: ${server_ver:-н/д}"
        echo ""

        echo "Образы:"
        images_list=$($SUDO_CMD docker images --format '{{.Repository}} | {{.Tag}} | {{.ID}} | {{.Size}}' 2>/dev/null)
        if [ -n "$images_list" ]; then
            echo "Репозиторий | Тег | ID | Размер"
            echo "$images_list"
        else
            echo "(образов нет)"
        fi
        echo ""

        echo "Запущенные контейнеры:"
        containers_list=$($SUDO_CMD docker ps --format '{{.ID}} | {{.Names}} | {{.Image}} | {{.Status}} | {{.Ports}}' 2>/dev/null)
        if [ -n "$containers_list" ]; then
            echo "ID | Имя | Образ | Статус | Порты"
            echo "$containers_list"
        else
            echo "Запущенных контейнеров нет"
        fi
    fi
} > "$TMP_DIR/docker.tmp"


echo "[INFO] Этап 2: формирование отчёта..."


{
    echo "============================================"
    echo " ПАСПОРТ СИСТЕМЫ  (формат v5)"
    echo " Дата: $(date)"
    echo " Запустил: $(whoami)"
    echo "============================================"
    echo ""
} > "$OUTPUT_FILE"

write_section "Дата"                    "$TMP_DIR/date.tmp"
write_section "Имя хоста"               "$TMP_DIR/host.tmp"
write_section "Информация о пользователе" "$TMP_DIR/userinfo.tmp"
write_section "Рабочий каталог"          "$TMP_DIR/directory.tmp"
write_section "Файлы в каталоге"         "$TMP_DIR/files.tmp"
write_section "Имя ядра"                "$TMP_DIR/kernel_name.tmp"
write_section "Версия ядра"             "$TMP_DIR/kernel_release.tmp"
write_section "Архитектура"             "$TMP_DIR/arch.tmp"
write_section "Версия ОС"              "$TMP_DIR/version_os.tmp"
write_section "Модель CPU"              "$TMP_DIR/cpu_model.tmp"
write_section "Частота CPU (MHz)"       "$TMP_DIR/cpu_mhz.tmp"
write_section "Логические ядра"         "$TMP_DIR/cores.tmp"
write_section "Размер кэша"            "$TMP_DIR/cache.tmp"
write_section "Оперативная память"      "$TMP_DIR/memory.tmp"
write_section "Материнская плата"       "$TMP_DIR/board.tmp"
write_section "BIOS"                    "$TMP_DIR/bios.tmp"
write_section "PCI-устройства"          "$TMP_DIR/pci.tmp"

write_section "Пользователи"                "$TMP_DIR/users.tmp"
write_section "Параметры sshd"              "$TMP_DIR/sshd.tmp"
write_section "Топ-5 процессов по памяти"   "$TMP_DIR/top5mem.tmp"
write_section "Подозрительные учётные записи" "$TMP_DIR/suspicious.tmp"
write_section "Файлы с SUID"                "$TMP_DIR/suid.tmp"

write_section "Диски"                       "$TMP_DIR/disks.tmp"
write_section "Разделы"                     "$TMP_DIR/partitions.tmp"
write_section "Файловые системы"            "$TMP_DIR/filesystems.tmp"
write_section "Точки монтирования"          "$TMP_DIR/mounts.tmp"
write_section "LVM"                         "$TMP_DIR/lvm.tmp"
write_section "Docker"                      "$TMP_DIR/docker.tmp"

log_run

echo "[INFO] Отчёт сохранён: $OUTPUT_FILE"
echo "[INFO] Запись добавлена в лог: $LOG_FILE"