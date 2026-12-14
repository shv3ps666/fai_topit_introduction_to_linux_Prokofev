<div align="center">

Министерство науки и высшего образования Российской Федерации  
ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ  
УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ  
НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО  

Факультет Прикладной информатики  

Дисциплина:  
«Введение в ОС Linux»  

**ПРАКТИЧЕСКАЯ РАБОТА № 3**  
«Подсистема безопасности Linux: пользователи, права, SSH, процессы»  

</div>

<br>

**Выполнил:**  
Прокофьев М.А., группа K3121  
\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_  
*(подпись)*  

**Проверил:**  
Береснев А. Д.  
\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_  
*(отметка о выполнении)*  
\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_  
*(подпись)*  

<div align="center">

Санкт-Петербург 2026 г.

</div>

---

## Артефакты

### 1. Часть 1: вывод `sshd -T`, вывод `who` и `ss`, команды `scp`

Вывод `sshd -T` (фрагмент с изменёнными параметрами):
```text
logingracetime 30
maxauthtries 2
permitrootlogin yes
```

Вывод `who`:
```text
root     sshd pts/2   2026-11-17 19:57 (10.0.2.2)
pma      sshd pts/3   2026-11-17 19:50 (10.0.2.2)
shv3ps   sshd         2026-11-17 19:47 (10.0.2.2)
shv3ps   seat0        2026-11-17 19:46 (:0)
```

Вывод `ss -tnp`:
```text
State Recv-Q Send-Q Local Address:Port Peer Address:Port Process
ESTAB 0      0          10.0.2.15:22       10.0.2.2:60465       
ESTAB 0      0          10.0.2.15:22       10.0.2.2:54152       
ESTAB 0      0          10.0.2.15:22       10.0.2.2:52486       
```

Команды `scp`:
```powershell
PS C:\WINDOWS\system32> echo "hi, brother" > testik.txt
PS C:\WINDOWS\system32> scp -P 2221 testik.txt pma@127.0.0.1:/home/pma/
pma@127.0.0.1's password:
testik.txt                                    100%   28     5.5KB/s   00:00

PS C:\WINDOWS\system32> scp -P 55555 shv3ps@127.0.0.127:/home/shv3ps/lab3_artifacts/who_output.txt .
shv3ps@127.0.0.127's password:
who_output.txt                                100%  194    11.1KB/s   00:00
```

---

### 2. Часть 2: скрипт `script31`, вывод `id`, фрагменты `/etc/passwd` и `/etc/group`

Листинг кода 1 (`script31.sh`):
```bash
#!/bin/bash

if [ "$#" -ne 2 ]; then
    echo "Использование: $0 <количество> <начальный_номер>"
    echo "Пример: $0 5 1   — создаст пользователей u1, u2, u3, u4, u5"
    exit 1
fi


if [ "$(id -u)" -ne 0 ]; then
    echo "Ошибка: скрипт необходимо запускать от имени root (или через sudo)."
    exit 2
fi

COUNT=$1
START=$2

END=$(( START + COUNT - 1 ))

for N in $(seq "$START" "$END"); do
    USERNAME="u${N}"
    PASSWORD="DerParol${N}"

    if id "$USERNAME" &>/dev/null; then
        echo "[ПРОПУСК] Пользователь $USERNAME уже существует."
    else
        useradd -m -s /bin/bash "$USERNAME"
        echo "${USERNAME}:${PASSWORD}" | chpasswd
        echo "[СОЗДАН] Пользователь $USERNAME с паролем $PASSWORD"
    fi
done

echo ""
echo "Готово. Обработано пользователей: $COUNT (u${START}–u${END})."
```

Вывод `id u1; id u2`:
```text
uid=1003(u1) gid=1003(u1) группы=1003(u1),1008(project)
uid=1004(u2) gid=1004(u2) группы=1004(u2),1008(project)
```

Фрагмент `/etc/passwd` (`getent passwd u1 u2 u3 u4 u5`):
```text
u1:x:1003:1003::/home/u1:/bin/bash
u2:x:1004:1004::/home/u2:/bin/bash
u3:x:1005:1005::/home/u3:/bin/bash
u4:x:1006:1006::/home/u4:/bin/bash
u5:x:1007:1007::/home/u5:/bin/bash
```

Фрагмент `/etc/group` (`getent group project`):
```text
project:x:1008:u1,u2
```

Сравнение хешей в `/etc/shadow` (`sudo getent shadow u1 u2`):
```text
u1:$y$j9T$UoQ33LbYHomEZwPqH6oAQ1$i45gWKskFJVLDkQtlZC7teKFqm4SeopfQhDpeOp07e4:20774:0:99999:7:::
u2:$y$j9T$BzCTIRW6ct/I3gPB2GKbj.$5xcr2.07JuxhisPnNCyc0rGA2vHychMXeciACltw.U/:20774:0:99999:7:::
```

---

### 3. Часть 3: вывод прав всех созданных каталогов и файлов

Вывод `ls -ld` и `ls -lah`:
```text
=== Каталог /DATA ===
drwxrwxr-x 5 root project 4096 ноя 17 23:02 /DATA

=== Содержимое /DATA ===
итого 24K
drwxrwxr-x  5 root project 4,0K ноя 17 23:02 .
drwxr-xr-x 20 root root    4,0K ноя 17 22:35 ..
drwxrwxrwt  2 root root    4,0K ноя 17 22:49 sec1
drwxr-x---  2 u1   readers 4,0K ноя 17 22:56 sec2
drwxr-xr-x  2 root root    4,0K ноя 17 23:03 sec3
-rw-rw-r--  1 u1   u1        14 ноя 17 22:38 testfile_u1.txt

=== /DATA/sec1 ===
drwxrwxrwt 2 root root 4096 ноя 17 22:49 /DATA/sec1
итого 8,0K
drwxrwxrwt 2 root root    4,0K ноя 17 22:49 .
drwxrwxr-x 5 root project 4,0K ноя 17 23:02 ..
-rw-rw-r-- 1 u3   u3         0 ноя 17 22:48 file_by_u3.txt

=== /DATA/sec2 ===
drwxr-x--- 2 u1 readers 4096 ноя 17 22:56 /DATA/sec2
итого 12K
drwxr-x--- 2 u1   readers 4,0K ноя 17 22:56 .
drwxrwxr-x 5 root project 4,0K ноя 17 23:02 ..
-rw-rw-r-- 1 u1   u1        15 ноя 17 23:07 secret.txt

=== /DATA/sec3 ===
drwxr-xr-x 2 root root 4096 ноя 17 23:03 /DATA/sec3
итого 308K
drwxr-xr-x 2 root root    4,0K ноя 17 23:03 .
drwxrwxr-x 5 root project 4,0K ноя 17 23:02 ..
-rwsr-xr-x 1 u1   u1      297K ноя 17 23:03 nano
```

Список SUID-файлов в `/usr/bin` (`find /usr/bin -perm -4000 -ls`):
```text
   980653    164 -rwsr-xr-x   1 root     root       166848 июл 15 08:02 /usr/bin/ntfs-3g
   917734     72 -rwsr-xr-x   1 root     root        70888 апр 19  2025 /usr/bin/chfn
   919377     20 -rwsr-xr-x   1 root     root        18816 июл 31 18:34 /usr/bin/newgrp
   919882     84 -rwsr-xr-x   1 root     root        84360 июл 31 18:34 /usr/bin/su
   917740    116 -rwsr-xr-x   1 root     root       118168 апр 19  2025 /usr/bin/passwd
   966381     32 -rwsr-xr-x   1 root     root        30952 янв 17  2025 /usr/bin/pkexec
   920719     56 -rwsr-xr-x   1 root     root        55688 июл 31 18:34 /usr/bin/umount
   972101     40 -rwsr-xr-x   1 root     root        39224 июл 16  2025 /usr/bin/fusermount3
   917739     88 -rwsr-xr-x   1 root     root        88568 апр 19  2025 /usr/bin/gpasswd
   954413    300 -rwsr-xr-x   1 root     root       306456 апр 11  2026 /usr/bin/sudo
   917736     52 -rwsr-xr-x   1 root     root        52936 апр 19  2025 /usr/bin/chsh
   920717     72 -rwsr-xr-x   1 root     root        72072 июл 31 18:34 /usr/bin/mount
```

---

### 4. Часть 4: изменённые параметры `sshd`, команды `ssh` и `scp` с ключом

Вывод `sshd -T`:
```text
logingracetime 30
maxauthtries 2
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
authorizedkeysfile .ssh/authorized_keys
```

Команды `ssh` и `scp` с аутентификацией по ключу:
```powershell
# Передача открытого ключа на ВМ
PS C:\WINDOWS\system32> scp -P 2221 $env:USERPROFILE\.ssh\id_ed25519.pub pma@127.0.0.1:/home/pma/.ssh/authorized_keys
pma@127.0.0.1's password:
id_ed25519.pub                                100%   95    13.3KB/s   00:00

# Вход по ключу и проверка отклонения root / пароля
ssh -p 2221 pma@127.0.0.1
ssh -p 2221 root@127.0.0.1                              # отклонён (Permission denied)
ssh -p 2221 -o PubkeyAuthentication=no pma@127.0.0.1   # отклонён (Permission denied)

# Копирование script31.sh с ВМ на хост по ключу
PS C:\WINDOWS\system32> scp -P 2221 pma@127.0.0.1:/home/pma/script31.sh .
Enter passphrase for key 'C:\Users\ASUS/.ssh/id_ed25519':
script31.sh                                   100% 1006   163.7KB/s   00:00
```

---

### 5. Часть 5: файл `/etc/sudoers.d/u1`, вывод проверок ограничений, цепочка `PID–PPID`, скрипт `script32`, результаты эксперимента с `SIGHUP`

Содержимое `/etc/sudoers.d/u1`:
```text
u1 ALL=(root) /usr/bin/passwd, !/usr/bin/passwd "", !/usr/bin/passwd root
```

Вывод проверок ограничений:
```text
u1@debian:~$ sudo passwd u2
Новый пароль:
Повторите ввод нового пароля:
passwd: пароль успешно обновлён
u1@debian:~$ sudo passwd root
Извините, пользователю u1 не разрешено выполнять «/usr/bin/passwd root» как root на debian.
u1@debian:~$ sudo ls /root
Извините, пользователю u1 не разрешено выполнять «/usr/bin/ls /root» как root на debian.
u1@debian:~$ sudo passwd -S root
root P 2026-11-18 0 99999 7 -1
```

Цепочка `PID–PPID` до `PID 1` (`pstree -sp $$`):
```text
systemd(1)---sshd-session(1616)---sshd-session(1636)---sh(1637)---code-69047191fc(1659)---sh(1724)---MainThread(1728)---MainThread(+
```

Листинг кода 2 (`script32.sh`):
```bash
#!/bin/bash

while true; do
    echo "$(date '+%Y-%m-%d %H:%M:%S') PID=$$ PPID=$PPID" >> ~/lab3_artifacts/script32.log
    sleep 2
done
```

Результаты эксперимента с `SIGHUP`:
- Без `nohup` (`script32.sh &`): после закрытия SSH-сессии (`exit`) управляющий терминал отправляет процессу сигнал `SIGHUP`, процесс завершается, запись в лог прекращается.
- С `nohup` (`nohup script32.sh &`): процесс игнорирует `SIGHUP`, продолжает работу после закрытия сессии и усыновляется процессом `systemd` (`PPID = 1`).

Вывод `script32.log` при запуске через `nohup`:
```text
2026-11-18 15:25:25 PID=9432 PPID=9311
2026-11-18 15:25:27 PID=9432 PPID=9311
2026-11-18 15:25:29 PID=9432 PPID=9311
2026-11-18 15:25:31 PID=9432 PPID=9311
2026-11-18 15:25:33 PID=9432 PPID=9311
```

---

### 6. Часть 6: `script_passport_v3.sh`, сгенерированный отчёт и содержимое лога

Листинг кода 3 (`script_passport_v3.sh`):
```bash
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
Формат отчёта: v3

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
    echo "$(date '+%Y-%m-%d %H:%M:%S') | format=v3 | user=$(whoami) | report=${OUTPUT_FILE}"  >> "$LOG_FILE"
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


echo "[INFO] Этап 2: формирование отчёта..."


{
    echo "============================================"
    echo " ПАСПОРТ СИСТЕМЫ  (формат v3)"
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


log_run

echo "[INFO] Отчёт сохранён: $OUTPUT_FILE"
echo "[INFO] Запись добавлена в лог: $LOG_FILE"
```

Сгенерированный отчёт (`PASSPORT/inventory.txt`):
```text
============================================
 ПАСПОРТ СИСТЕМЫ  (формат v3)
 Дата: Ср 18 ноя 2026 21:47:03 MSK
 Запустил: root
============================================

=== Дата ===
Ср 18 ноя 2026 21:47:02 MSK

=== Имя хоста ===
debian

=== Информация о пользователе ===
root
---
shv3ps   sshd         2026-11-18 18:15 (10.0.2.2)
shv3ps   seat0        2026-11-18 18:12 (:0)

=== Рабочий каталог ===
/home/shv3ps

=== Файлы в каталоге ===
lab3_artifacts
PASSPORT
script_passport_v2.sh
script_passport_v3.sh
scripts
Видео
Документы
Загрузки
Изображения
Музыка
Общедоступные
-р
Рабочий стол
Шаблоны

=== Имя ядра ===
Linux

=== Версия ядра ===
6.12.107+deb13-amd64

=== Архитектура ===
x86_64

=== Версия ОС ===
13

=== Модель CPU ===
12th Gen Intel(R) Core(TM) i7-12700H

=== Частота CPU (MHz) ===
2687.998

=== Логические ядра ===
2

=== Размер кэша ===
L1d cache:                               96 KiB (2 instances)
L1i cache:                               64 KiB (2 instances)
L2 cache:                                2,5 MiB (2 instances)
L3 cache:                                48 MiB (2 instances)

=== Оперативная память ===
967Mi

=== Материнская плата ===
Oracle Corporation
VirtualBox

=== BIOS ===
VirtualBox
12/01/2006

=== PCI-устройства ===
00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC [Natoma] (rev 02)
00:01.0 ISA bridge: Intel Corporation 82371SB PIIX3 ISA [Natoma/Triton II]
00:01.1 IDE interface: Intel Corporation 82371AB/EB/MB PIIX4 IDE (rev 01)
00:02.0 VGA compatible controller: VMware SVGA II Adapter
00:03.0 Ethernet controller: Intel Corporation 82540EM Gigabit Ethernet Controller (rev 02)
00:04.0 System peripheral: InnoTek Systemberatung GmbH VirtualBox Guest Service
00:05.0 Multimedia audio controller: Intel Corporation 82801AA AC'97 Audio Controller (rev 01)
00:06.0 USB controller: Apple Inc. KeyLargo/Intrepid USB
00:07.0 Bridge: Intel Corporation 82371AB/EB/MB PIIX4 ACPI (rev 08)
00:0b.0 USB controller: Intel Corporation 82801FB/FBM/FR/FW/FRW (ICH6 Family) USB2 EHCI Controller
00:0d.0 SATA controller: Intel Corporation 82801HM/HEM (ICH8M/ICH8M-E) SATA Controller [AHCI mode] (rev 02)

=== Пользователи ===
Пользователь: root (UID=0)
  Группы: root
  Последняя смена пароля: Nov 18, 2026
  Последний вход: pts/0 Wed Nov 18 21:45:03 +0300 2026

Пользователь: nobody (UID=65534)
  Группы: nogroup
  Последняя смена пароля: Sep 22, 2026
  Последний вход: **Never logged in**

Пользователь: shv3ps (UID=1000)
  Группы: shv3ps cdrom floppy sudo audio dip video plugdev users netdev scanner bluetooth lpadmin
  Последняя смена пароля: Nov 17, 2026
  Последний вход: ssh 10.0.2.2 Wed Nov 18 18:15:59 +0300 2026

Пользователь: prokofevmikhail (UID=1001)
  Группы: prokofevmikhail users
  Последняя смена пароля: Nov 17, 2026
  Последний вход: pts/2 10.0.2.2 Tue Nov 17 19:50:02 +0300 2026

Пользователь: pma (UID=1002)
  Группы: pma sudo users
  Последняя смена пароля: Nov 17, 2026
  Последний вход: pts/0 10.0.2.2 Wed Nov 18 12:43:19 +0300 2026

Пользователь: u1 (UID=1003)
  Группы: u1 project
  Последняя смена пароля: Nov 17, 2026
  Последний вход: **Never logged in**

Пользователь: u2 (UID=1004)
  Группы: u2 project
  Последняя смена пароля: Nov 18, 2026
  Последний вход: **Never logged in**

Пользователь: u3 (UID=1005)
  Группы: u3 project
  Последняя смена пароля: Nov 17, 2026
  Последний вход: **Never logged in**

Пользователь: u4 (UID=1006)
  Группы: u4 readers
  Последняя смена пароля: Nov 17, 2026
  Последний вход: **Never logged in**

Пользователь: u5 (UID=1007)
  Группы: u5 readers
  Последняя смена пароля: Nov 17, 2026
  Последний вход: **Never logged in**


=== Параметры sshd ===
Эффективные параметры (sshd -T):

  permitrootlogin = no [задан явно]
  port = 22 [по умолчанию]
  logingracetime = 30 [задан явно]
  maxauthtries = 2 [задан явно]
  passwordauthentication = no [задан явно]
  pubkeyauthentication = yes [задан явно]

=== Топ-5 процессов по памяти ===
    PID    PPID USER     %MEM CMD
   1810    1777 shv3ps   25.2 /home/shv3ps/.vscode-server/cli/servers/Stable-8a14f0cc1b08d531eb83255ea3764ae22aa932b5/server/node --dns-result-order=ipv4first /home/shv3ps/.vscode-server/cli/servers/Stable-8a14f0cc1b08d531eb83255ea3764ae22aa932b5/server/out/bootstrap-fork --type=extensionHost --transformURIs --useHostProxy=false
   1900    1810 shv3ps    8.4 /home/shv3ps/.gemini/bin/agy --hub --hub-port=38697 --app_data_dir=antigravity --add-dir=/home/shv3ps
   1259    1255 shv3ps    6.6 cinnamon --replace
   2838    1810 shv3ps    5.2 /home/shv3ps/.vscode-server/cli/servers/Stable-8a14f0cc1b08d531eb83255ea3764ae22aa932b5/server/node /home/shv3ps/.vscode-server/cli/servers/Stable-8a14f0cc1b08d531eb83255ea3764ae22aa932b5/server/extensions/json-language-features/server/dist/node/jsonServerMain --node-ipc --clientProcessId=1810
   1821    1777 shv3ps    5.1 /home/shv3ps/.vscode-server/cli/servers/Stable-8a14f0cc1b08d531eb83255ea3764ae22aa932b5/server/node /home/shv3ps/.vscode-server/cli/servers/Stable-8a14f0cc1b08d531eb83255ea3764ae22aa932b5/server/out/bootstrap-fork --type=agentHost --logsPath /home/shv3ps/.vscode-server/data/logs/20261118T181600 --user-data-dir /home/shv3ps/.vscode-server/data --telemetry-level all

=== Подозрительные учётные записи ===
Пользователи с пустым паролем в /etc/shadow:
  (не найдены)

Пользователи с UID=0 (кроме root):
  (не найдены)

=== Файлы с SUID ===
В /usr/bin:
   980653    164 -rwsr-xr-x   1 root     root       166848 июл 15 08:02 /usr/bin/ntfs-3g
   917734     72 -rwsr-xr-x   1 root     root        70888 апр 19  2025 /usr/bin/chfn
   919377     20 -rwsr-xr-x   1 root     root        18816 июл 31 18:34 /usr/bin/newgrp
   919882     84 -rwsr-xr-x   1 root     root        84360 июл 31 18:34 /usr/bin/su
   917740    116 -rwsr-xr-x   1 root     root       118168 апр 19  2025 /usr/bin/passwd
   966381     32 -rwsr-xr-x   1 root     root        30952 янв 17  2025 /usr/bin/pkexec
   920719     56 -rwsr-xr-x   1 root     root        55688 июл 31 18:34 /usr/bin/umount
   972101     40 -rwsr-xr-x   1 root     root        39224 июл 16  2025 /usr/bin/fusermount3
   917739     88 -rwsr-xr-x   1 root     root        88568 апр 19  2025 /usr/bin/gpasswd
   954413    300 -rwsr-xr-x   1 root     root       306456 апр 11  2026 /usr/bin/sudo
   917736     52 -rwsr-xr-x   1 root     root        52936 апр 19  2025 /usr/bin/chsh
   920717     72 -rwsr-xr-x   1 root     root        72072 июл 31 18:34 /usr/bin/mount

В /usr/sbin:
   981062    420 -rwsr-xr--   1 root     dip        428424 фев 18  2025 /usr/sbin/pppd

```

Содержимое лога (`PASSPORT/log/report.log`):
```text
Script was launched Вт 03 ноя 2026 20:29:56 MSK
Script was launched Вт 03 ноя 2026 20:30:25 MSK
2026-11-18 18:27:01 | format=v3 | user=shv3ps | report=PASSPORT/inventory.txt
2026-11-18 19:33:21 | format=v3 | user=shv3ps | report=PASSPORT/inventory.txt
2026-11-18 20:15:58 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 20:31:24 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 20:32:06 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 20:39:12 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 20:39:26 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 20:39:37 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 20:40:53 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 20:41:04 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 21:27:08 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 21:27:23 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 21:27:40 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 21:36:25 | format=v3 | user=root | report=PASSPORT/inventory.txt
2026-11-18 21:43:39 | format=v3 | user=shv3ps | report=PASSPORT/inventory.txt
2026-11-18 21:43:44 | format=v3 | user=shv3ps | report=PASSPORT/inventory.txt
2026-11-18 21:43:52 | format=v3 | user=shv3ps | report=PASSPORT/inventory.txt
2026-11-18 21:47:03 | format=v3 | user=root | report=PASSPORT/inventory.txt

```

---

## Вопросы и задания

**1. Зачем при создании SSH-ключа предлагается задать парольную фразу и от какой угрозы она защищает?**  

Парольная фраза шифрует закрытый ключ (`id_ed25519`) на локальном диске. Она защищает от угрозы кражи или утечки файла закрытого ключа: без знания парольной фразы злоумышленник, получивший файл ключа, не сможет им воспользоваться для входа на сервер.

**2. Зачем при первом подключении по SSH клиент показывает отпечаток ключа сервера и просит подтвердить его? Что произойдёт, если отпечаток изменится?**  

Отпечаток нужен для аутентификации самого сервера и защиты от атаки и подмены сервера; после подтверждения ключ сохраняется в `~/.ssh/known_hosts`. Если при следующем подключении отпечаток изменится, клиент выведет предупреждение (`WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!`) и заблокирует соединение или аутентификацию.

**3. Если у двух пользователей одинаковые пароли, можно ли понять это по `/etc/shadow`? Почему?**  

Нет, понять нельзя. При хешировании к паролю каждого пользователя добавляется уникальная случайная строка — «соль», которая хранится в записи хеша. Из-за разной соли одинаковые пароли дают совершенно разные хеши.

**4. Заполните таблицу (6 строк):**

| Атрибут | Сокращённое название | Значение для файла | Значение для каталога |
| :--- | :--- | :--- | :--- |
| `r` | Read | Чтение содержимого файла | Получение списка имён файлов в каталоге (`ls`) |
| `w` | Write | Изменение и перезапись содержимого | Создание, переименование и удаление записей в каталоге (вместе с `x`) |
| `x` | Execute | Запуск файла как программы или скрипта | «Прохождение» через каталог (`cd`) и обращение к файлам по имени |
| `suid` | Set User ID | Запуск программы с правами (`UID`) владельца файла | На каталогах в Linux не используется |
| `sgid` | Set Group ID | Запуск программы с правами (`GID`) группы-владельца | Новые файлы наследуют группу каталога, а не основную группу создателя |
| `sticky bit` | Sticky bit | На файлах в Linux игнорируется | Удалять и переименовывать файлы может только их владелец, владелец каталога или `root` |

**5. Почему для удаления файла нужны права на каталог, а не на файл? Какие изменения вносит установка `sticky bit` на каталог?**  

Каталог хранит таблицу соответствия «имя файла — inode». Удаление файла (`unlink`) — это удаление записи из этой таблицы, то есть изменение содержимого каталога, поэтому требуются права `w` и `x` на каталог. Установка `sticky bit` (`1000`) запрещает удаление и переименование файлов в каталоге всем, кроме владельца конкретного файла, владельца каталога и `root`.

**6. Приведите команду `setfacl`, которая даёт конкретному пользователю все права на файл, не делая его владельцем и не добавляя в группы. Как решить с помощью ACL задание 3 из Части 3?**  
Выдать пользователю все права (`rwx`) на файл:
```bash
setfacl -m u:username:rwx filename
```
Решение задания 3 из Части 3 через ACL:
```bash
sudo mkdir /DATA/sec2
sudo chown root:root /DATA/sec2
sudo chmod 700 /DATA/sec2
sudo setfacl -m u:u1:rwx /DATA/sec2
sudo setfacl -m u:u4:rx /DATA/sec2
sudo setfacl -m u:u5:rx /DATA/sec2
```

**7. Чем различаются `su`, `su -` и `sudo`? Почему в Debian для повседневной работы рекомендуют `sudo`, а не пароль `root`?**  
 - `su` переключает пользователя, запрашивает пароль целевого пользователя и сохраняет большую часть текущего окружения. 
 - `su -` выполняет полноценный вход (login shell) целевого пользователя с полной заменой окружения и переходом в его домашний каталог.
 - `sudo` выполняет одну команду от имени другого пользователя (по умолчанию `root`) и запрашивает пароль самого вызывающего пользователя.

В Debian рекомендуют `sudo`, так как пароль `root` не нужно раздавать, каждое действие логируется, права можно гранулированно ограничивать, а повышенные привилегии действуют только на время одной команды.

**8. Удалось ли вам обойти ограничение `sudo` из Части 5, Блок А? Почему правила с подстановочными знаками в `sudoers` считаются опасными?**  

Да, ограничение `!/usr/bin/passwd root` можно обойти, передав дополнительный флаг (например, `sudo passwd -d root`), так как правило проверяет точное совпадение аргументов, а общее разрешение `/usr/bin/passwd` пропускает любые другие комбинации. Правила с подстановочными знаками (`*`) и исключениями (`!`) опасны, потому что невозможно предусмотреть все комбинации флагов, путей и аргументов, позволяющие обойти запрет.

**9. Чем отличается `SIGTERM` от `SIGKILL`? Какой из них процесс может перехватить?**  

`SIGTERM` (15) — запрос на корректное завершение, который процесс **может перехватить** и обработать (сохранить данные, закрыть файлы). `SIGKILL` (9) — принудительное завершение процесса ядром, которое нельзя ни перехватить, ни проигнорировать.

**10. Что происходит с процессом, запущенным через `&`, при закрытии SSH-сессии, и почему `nohup` меняет это поведение? Почему у процесса с `nohup` `PPID` после этого стал другим?**  

При закрытии SSH-сессии управляющий терминал закрывается, и ядро отправляет всем процессам сессии сигнал `SIGHUP`, который по умолчанию завершает процесс (поэтому процесс с `&` умирает). Утилита `nohup` настраивает процесс на игнорирование `SIGHUP`, благодаря чему он выживает. После закрытия сессии родительский `bash` завершается, и оставшийся процесс-сироту усыновляет `systemd` (`PID 1`), поэтому его `PPID` становится равен `1`.

**11. Что такое зомби-процесс? Можно ли его убить командой `kill -9` и почему?**  

Зомби-процесс (состояние `Z`) — это уже завершившийся процесс, запись о котором остаётся в таблице процессов ядра до тех пор, пока родитель не считает его код возврата (`wait()`). Убить его через `kill -9` нельзя, так как процесс уже мёртв и не обрабатывает сигналы; чтобы он исчез, родитель должен прочитать код возврата либо сам завершиться.

**12. Чем отличается вывод `sshd -T` от строк, найденных в `sshd_config` через `grep`? Приведите пример параметра, у которого они различаются.**  

`grep` показывает только явные строки из `/etc/ssh/sshd_config` (включая закомментированные и без учёта `/etc/ssh/sshd_config.d/`), а `sshd -T` выводит реальные эффективные значения, с которыми работает служба (с учётом приоритетов, вложенных конфигов и значений по умолчанию). Пример: `#Port 22` в `sshd_config` закомментирован, а `sshd -T` выведет `port 22`.

**13. Какой риск возникает, если владельцем исполняемого файла будет `root` и на этот файл будет установлен `suid`?**  

Любой пользователь, запустивший такой файл, получает права `root` (`UID=0`) на время работы программы. При наличии уязвимости или возможности запускать внешние команды / редактировать системные файлы (как в текстовых редакторах вроде `nano`) злоумышленник получит полный контроль над системой.