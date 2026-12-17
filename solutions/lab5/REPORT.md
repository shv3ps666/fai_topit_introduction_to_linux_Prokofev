<div align="center">

Министерство науки и высшего образования Российской Федерации  
ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ  
УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ  
НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО  

Факультет Прикладной информатики  

Дисциплина:  
«Введение в ОС Linux»  

**ПРАКТИЧЕСКАЯ РАБОТА № 5**  
«Основы контейнеризации в Linux: Docker»  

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

### 1. Часть 1: вывод `docker version`, фрагмент `docker system info`, вывод `hello-world`

Проверка службы (`systemctl status docker`):
```text
● docker.service - Docker Application Container Engine
     Loaded: loaded (/usr/lib/systemd/system/docker.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-12-16 19:55:04 MSK; 1min 45s ago
 Invocation: 512a05adbd96450fa7f102b7fed2e93e
TriggeredBy: ● docker.socket
       Docs: https://docs.docker.com
   Main PID: 980 (dockerd)
      Tasks: 9
     Memory: 125.4M (peak: 125.9M)
        CPU: 1.268s
     CGroup: /system.slice/docker.service
             └─980 /usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock
```

Вывод `docker run hello-world`:
```text
Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.
```

Вывод `docker version`:
```text
Client: Docker Engine - Community
 Version:           29.10.2
 API version:       1.57
 Go version:        go1.27.5
 Git commit:        57d3ebd
 Built:             Thu Dec 10 20:26:19 2026
 OS/Arch:           linux/amd64
 Context:           default

Server: Docker Engine - Community
 Engine:
  Version:          29.10.2
  API version:      1.57 (minimum version 1.40)
  Go version:       go1.27.5
  Git commit:       d47b472
  Built:            Thu Dec 10 20:26:11 2026
  OS/Arch:          linux/amd64
  Experimental:     false
 containerd:
  Version:          v2.4.3
  GitCommit:        4c315d1b6e22360ebab31214e9e4302f503988df
 runc:
  Version:          1.5.3
  GitCommit:        v1.5.3-0-g46365c62
 docker-init:
  Version:          0.19.0
  GitCommit:        de40ad0
```

Фрагмент `docker system info` (версия Docker Engine, драйвер хранения, число контейнеров и образов):
```text
Server:
 Containers: 1
  Running: 0
  Paused: 0
  Stopped: 1
 Images: 1
 Server Version: 29.10.2
 Storage Driver: overlayfs
  driver-type: io.containerd.snapshotter.v1
 Logging Driver: json-file
 Cgroup Driver: systemd
 Cgroup Version: 2
 Kernel Version: 6.12.107+deb13-amd64
 Operating System: Debian GNU/Linux 13 (trixie)
 Architecture: x86_64
 CPUs: 2
 Total Memory: 3.83GiB
 Docker Root Dir: /var/lib/docker
```

---

### 2. Часть 2: `docker ps` / `docker ps -a`, `docker top` и `ps`, `docker stats`, `docker inspect` и однострочник

Список образов (`docker images`):
```text
IMAGE                ID             DISK USAGE   CONTENT SIZE   EXTRA
hello-world:latest   8c1bdbe92e92       25.9kB         9.49kB   U    
nginx:latest         de707b1306d4        255MB         69.8MB        
ubuntu:latest        a8417def3fc3        163MB         45.9MB        
```

Состояния контейнеров (`Created` → `Up` → `Exited`) и запуск разными способами:
```text
=== После docker create web1 ===
--- docker ps ---
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
--- docker ps -a ---
CONTAINER ID   IMAGE         COMMAND                  CREATED                  STATUS                      PORTS     NAMES
a02a8fea04a2   nginx         "/docker-entrypoint.…"   Less than a second ago   Created                               web1
f2dfeaf35841   hello-world   "/hello"                 23 minutes ago           Exited (0) 23 minutes ago             strange_moser

=== После docker start web1 ===
CONTAINER ID   IMAGE     COMMAND                  CREATED        STATUS                  PORTS     NAMES
a02a8fea04a2   nginx     "/docker-entrypoint.…"   1 second ago   Up Less than a second   80/tcp    web1

=== После docker stop web1 ===
CONTAINER ID   IMAGE         COMMAND                  CREATED          STATUS                              PORTS     NAMES
a02a8fea04a2   nginx         "/docker-entrypoint.…"   1 second ago     Exited (0) Less than a second ago             web1
f2dfeaf35841   hello-world   "/hello"                 23 minutes ago   Exited (0) 23 minutes ago                     strange_moser

=== Все контейнеры после запуска разными способами ===
CONTAINER ID   IMAGE         COMMAND                  CREATED          STATUS                      PORTS     NAMES
09e5199df5f8   nginx         "/docker-entrypoint.…"   1 second ago     Up Less than a second       80/tcp    web3
fc8e8012d0ea   ubuntu        "bash"                   6 minutes ago    Exited (130) 1 second ago             u1
e38d1d447c52   nginx         "/docker-entrypoint.…"   6 minutes ago    Up 6 minutes                80/tcp    web2
a02a8fea04a2   nginx         "/docker-entrypoint.…"   7 minutes ago    Exited (0) 7 minutes ago              web1
f2dfeaf35841   hello-world   "/hello"                 31 minutes ago   Exited (0) 31 minutes ago             strange_moser
```

Логи `web2`, сравнение `docker top` и `ps -ef`, два PID в `NSpid` и дерево `pstree`:
```text
=== docker logs web2 ===
/docker-entrypoint.sh: /docker-entrypoint.d/ is not empty, will attempt to perform configuration
/docker-entrypoint.sh: Looking for shell scripts in /docker-entrypoint.d/
/docker-entrypoint.sh: Launching /docker-entrypoint.d/10-listen-on-ipv6-by-default.sh
10-listen-on-ipv6-by-default.sh: info: Getting the checksum of /etc/nginx/conf.d/default.conf
10-listen-on-ipv6-by-default.sh: info: Enabled listen on IPv6 in /etc/nginx/conf.d/default.conf
/docker-entrypoint.sh: Sourcing /docker-entrypoint.d/15-local-resolvers.envsh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/20-envsubst-on-templates.sh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/30-tune-worker-processes.sh
/docker-entrypoint.sh: Configuration complete; ready for start up

=== docker top web2 ===
UID                 PID                 PPID                C                   STIME               TTY                 TIME                CMD
root                6596                6572                0                   20:22               ?                   00:00:00            nginx: master process nginx -g daemon off;
tss                 6650                6596                0                   20:22               ?                   00:00:00            nginx: worker process
tss                 6651                6596                0                   20:22               ?                   00:00:00            nginx: worker process

=== ps -ef | grep '[n]ginx' ===
root        6596    6572  0 20:22 ?        00:00:00 nginx: master process nginx -g daemon off;
tss         6650    6596  0 20:22 ?        00:00:00 nginx: worker process
tss         6651    6596  0 20:22 ?        00:00:00 nginx: worker process
root        7410    7381  0 20:28 ?        00:00:00 nginx: master process nginx -g daemon off;
tss         7464    7410  0 20:28 ?        00:00:00 nginx: worker process
tss         7465    7410  0 20:28 ?        00:00:00 nginx: worker process

=== PID web2 через docker inspect ===
WEB2_PID=6596

=== NSpid в /proc/PID/status ===
NSpid:	6596	1

=== Цепочка родителей pstree ===
systemd(1)---containerd-shim(6572)---nginx(6596)-+-nginx(6650)
                                                 `-nginx(6651)
```
(Главный процесс `nginx` контейнера `web2` имеет PID `6596` на хосте и PID `1` внутри своего PID-namespace — это видно в `NSpid: 6596 1`.)

Статистика `docker stats --no-stream` и ограничения `web3` из `docker inspect`:
```text
=== docker stats --no-stream ===
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT    MEM %     NET I/O         BLOCK I/O     PIDS
09e5199df5f8   web3      0.00%     3.355MiB / 256MiB    1.31%     3.42kB / 126B   0B / 12.3kB   3
e38d1d447c52   web2      0.00%     3.379MiB / 3.83GiB   0.09%     4.26kB / 126B   0B / 16.4kB   3

=== docker inspect web3 (IP и ограничения) ===
IP=172.17.0.3 Memory=268435456 NanoCpus=500000000
```

Однострочник из задания 8 (удаление всех контейнеров только после ввода `I AM SURE`, без ошибки на пустом списке):
```bash
read -rp "Введите I AM SURE для удаления всех контейнеров: " ans && if [ "$ans" = "I AM SURE" ]; then sudo docker ps -aq | xargs -r sudo docker rm -f; else echo "CANCELED"; fi
```

---

### 3. Часть 3: `docker diff`, проверка `nano`, `Dockerfile`, `docker images` и `docker image history`

Первые 20 строк `docker diff base` и проверка наличия `/usr/bin/nano`:
```text
=== docker diff base (первые 20 строк) ===
C /etc
A /etc/nanorc
C /etc/alternatives
A /etc/alternatives/editor
A /etc/alternatives/pico
C /root
A /root/.bash_history
C /usr
C /usr/share
C /usr/share/lintian
C /usr/share/lintian/overrides
A /usr/share/lintian/overrides/nano
C /usr/share/doc-base
A /usr/share/doc-base/nano.nano-faq
A /usr/share/doc-base/nano.nano
C /usr/share/doc
A /usr/share/doc/nano
A /usr/share/doc/nano/changelog.Debian.gz
A /usr/share/doc/nano/copyright
A /usr/share/doc/nano/examples

=== Фрагмент поиска nano в diff ===
A /etc/nanorc
A /usr/bin/nano
A /usr/bin/rnano
```
(Буквы означают: `A` — добавлено, `C` — изменено, `D` — удалено.)

Проверка `nano` в исходном `ubuntu` и в образе `my_ubuntu_nano` (до и после удаления контейнера `base`):
```text
=== Проверка nano в исходном образе ubuntu ===
nano не найден в образе ubuntu (код 1)

=== Проверка nano в my_ubuntu_nano (до удаления base) ===
/usr/bin/nano

=== Проверка nano в my_ubuntu_nano (после удаления base) ===
/usr/bin/nano
```

`Dockerfile` для сборки `my-ubuntu:1.0`:
```dockerfile
FROM ubuntu:24.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends nano iputils-ping && \
    rm -rf /var/lib/apt/lists/*

CMD ["/bin/bash"]
```

Сравнение размеров (`docker images`) и истории слоёв (`docker image history`) для обоих образов:
```text
=== docker images (сравнение размеров) ===
my-ubuntu:1.0           f5021be38494        119MB         30.1MB        
my_ubuntu_nano:latest   7910ffeba431        240MB         75.7MB        
ubuntu:latest           a8417def3fc3        163MB         45.9MB        

=== docker image history my_ubuntu_nano ===
IMAGE          CREATED          CREATED BY                                      SIZE      COMMENT
7910ffeba431   16 minutes ago   /bin/bash                                       47.8MB    
a8417def3fc3   3 weeks ago      umoci raw add-layer --image /home/buildd/roc…   12.3kB    Add rock control metadata
<missing>      3 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set annotations
<missing>      3 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set labels
<missing>      3 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set default PATH for bare-based rock
<missing>      3 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set default commands
<missing>      3 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set entrypoint
<missing>      3 weeks ago      umoci raw add-layer --image /home/buildd/roc…   117MB     

=== docker image history my-ubuntu:1.0 ===
IMAGE          CREATED              CREATED BY                                      SIZE      COMMENT
f5021be38494   About a minute ago   CMD ["/bin/bash"]                               0B        buildkit.dockerfile.v0
<missing>      About a minute ago   RUN /bin/sh -c apt-get update &&     apt-get…   1.33MB    buildkit.dockerfile.v0
<missing>      45 hours ago         /bin/sh -c #(nop)  CMD ["/bin/bash"]            0B        
<missing>      45 hours ago         /bin/sh -c #(nop) ADD file:386e8095830c34a79…   87.7MB    
<missing>      45 hours ago         /bin/sh -c #(nop)  LABEL org.opencontainers.…   0B        
<missing>      45 hours ago         /bin/sh -c #(nop)  ARG LAUNCHPAD_BUILD_ARCH     0B        
<missing>      45 hours ago         /bin/sh -c #(nop)  ARG RELEASE                  0B        
```
(Образ из `Dockerfile` весит `119MB`, а его новый слой — всего `1.33MB`, и в истории чётко видна команда сборки. Образ `my_ubuntu_nano` из `commit` весит `240MB`, его верхний слой — `47.8MB`, а в `CREATED BY` указано лишь `/bin/bash`.)

---

### 4. Часть 4: данные (bind mount, том, `docker cp`), публикация порта и сеть

```text
=== 1. Bind mount (/tmp/realdir -> /app) ===
total 8
drwxrwxr-x 2 ubuntu ubuntu   60 Dec 16 18:47 .
drwxr-xr-x 1 root   root   4096 Dec 16 18:47 ..
-rw-rw-r-- 1 ubuntu ubuntu   38 Dec 16 18:47 host_file.txt
итого 8
drwxrwxr-x  2 shv3ps shv3ps  80 дек 16 21:47 .
drwxrwxrwt 16 root   root   360 дек 16 21:47 ..
-rw-r--r--  1 root   root    46 дек 16 21:47 container_file.txt
-rw-rw-r--  1 shv3ps shv3ps  38 дек 16 21:47 host_file.txt
Файл создан в контейнере

=== 2. Именованный том my_data после удаления d2 ===
Данные в именованном томе
DRIVER    VOLUME NAME
local     my_data
[
    {
        "CreatedAt": "2026-12-16T21:47:21+03:00",
        "Driver": "local",
        "Labels": null,
        "Mountpoint": "/var/lib/docker/volumes/my_data/_data",
        "Name": "my_data",
        "Options": null,
        "Scope": "local"
    }
]

=== 3. docker cp ===
Тест копирования docker cp

=== 4. Публикация порта 8080 ===
HTTP/1.1 200 OK
Server: nginx/1.31.11
Date: Wed, 16 Dec 2026 18:47:28 GMT
Content-Type: text/html
Content-Length: 896
Last-Modified: Wed, 02 Dec 2026 17:52:24 GMT
Connection: keep-alive
ETag: "6b105ad8-380"
Accept-Ranges: bytes

LISTEN 0      4096         0.0.0.0:8080       0.0.0.0:*    users:(("docker-proxy",pid=13800,fd=8))  
LISTEN 0      4096            [::]:8080          [::]:*    users:(("docker-proxy",pid=13808,fd=8))  

=== 5. Сеть my_network и ping по имени (u1 -> u2) ===
PING u2 (172.18.0.3) 56(84) bytes of data.
64 bytes from u2.my_network (172.18.0.3): icmp_seq=1 ttl=64 time=0.947 ms
64 bytes from u2.my_network (172.18.0.3): icmp_seq=2 ttl=64 time=0.086 ms

--- u2 ping statistics ---
2 packets transmitted, 2 received, 0% packet loss, time 1004ms
rtt min/avg/max/mdev = 0.086/0.516/0.947/0.430 ms
NETWORK ID     NAME         DRIVER    SCOPE
8f394063ca22   bridge       bridge    local
efca9d06480a   host         host      local
85a88352febe   my_network   bridge    local
f71a5c688180   none         null      local
```

---

### 5. Часть 5: WordPress + MySQL

#### Команды запуска в Блоке А (переменные через `-e`)
```bash
sudo docker network create wp_net
sudo mkdir -p /wp/db_data /wp/wp_data

sudo docker run -d \
  --name wp_db \
  --network wp_net \
  -v /wp/db_data:/var/lib/mysql \
  -e MYSQL_ROOT_PASSWORD=rootpass_lab5 \
  -e MYSQL_DATABASE=wpdb \
  -e MYSQL_USER=wpuser \
  -e MYSQL_PASSWORD=wppass_lab5 \
  mysql:8.0

sudo docker run -d \
  --name wp_web \
  --network wp_net \
  -p 8080:80 \
  -v /wp/wp_data:/var/www/html/wp-content \
  -e WORDPRESS_DB_HOST=wp_db \
  -e WORDPRESS_DB_NAME=wpdb \
  -e WORDPRESS_DB_USER=wpuser \
  -e WORDPRESS_DB_PASSWORD=wppass_lab5 \
  wordpress:6.8-php8.3-apache
```

#### Команды пересоздания в Блоке Б (`--env-file`, лимиты ресурсов и автозапуск)
```bash
sudo docker rm -f wp_db wp_web

sudo docker run -d \
  --name wp_db \
  --network wp_net \
  --restart unless-stopped \
  --memory=512m \
  --cpus=0.5 \
  -v /wp/db_data:/var/lib/mysql \
  --env-file /wp/db.env \
  mysql:8.0

sudo docker run -d \
  --name wp_web \
  --network wp_net \
  --restart unless-stopped \
  --memory=512m \
  --cpus=0.5 \
  -p 8080:80 \
  -v /wp/wp_data:/var/www/html/wp-content \
  --env-file /wp/wp.env \
  wordpress:6.8-php8.3-apache
```

**Пояснение ключей запуска:**
- `-d` — запуск контейнера в фоновом режиме (detached).
- `--name` — имя контейнера (`wp_db` / `wp_web`), используется также для DNS-доступа внутри сети `wp_net`.
- `--network wp_net` — подключение к пользовательской сети с автоматическим разрешением имён.
- `-p 8080:80` — публикация порта `80` контейнера на порт `8080` хоста (только для `wp_web`).
- `-v <хост>:<контейнер>` — bind mount каталога хоста для сохранения БД (`/wp/db_data`) и контента сайта (`/wp/wp_data`).
- `-e` / `--env-file` — передача переменных окружения (в Блоке Б через файлы с правами `600`).
- `--memory=512m`, `--cpus=0.5` — ограничения RAM (512 МиБ) и CPU (0.5 ядра) через cgroups.
- `--restart unless-stopped` — автозапуск контейнера при старте Docker и при сбоях, если он не был остановлен вручную.

Выводы проверок Блока А и Блока Б (`ls -l`, env-файлы, `docker ps`, `docker stats`, `docker inspect`, `curl`):
```text
=== Блок А: docker ps ===
CONTAINER ID   IMAGE                         COMMAND                  CREATED          STATUS          PORTS                                     NAMES
a41ba9b3a31c   wordpress:6.8-php8.3-apache   "docker-entrypoint.s…"   18 seconds ago   Up 16 seconds   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   wp_web
0d380c31bb47   mysql:8.0                     "docker-entrypoint.s…"   4 minutes ago    Up 4 minutes    3306/tcp, 33060/tcp                       wp_db

=== Блок А: curl -I http://localhost:8080 ===
HTTP/1.1 302 Found
Server: Apache/2.4.65 (Debian)
X-Powered-By: PHP/8.3.28
X-Redirect-By: WordPress
Location: http://localhost:8080/wp-admin/install.php
Content-Type: text/html; charset=UTF-8

=== Блок Б: ls -l env-файлов ===
-rw------- 1 root root  99 дек 16 22:37 /wp/db.env
-rw------- 1 root root 106 дек 16 22:37 /wp/wp.env

=== Содержимое /wp/db.env ===
MYSQL_ROOT_PASSWORD=rootpass_lab5
MYSQL_DATABASE=wpdb
MYSQL_USER=wpuser
MYSQL_PASSWORD=wppass_lab5

=== Содержимое /wp/wp.env ===
WORDPRESS_DB_HOST=wp_db
WORDPRESS_DB_NAME=wpdb
WORDPRESS_DB_USER=wpuser
WORDPRESS_DB_PASSWORD=wppass_lab5

=== Блок Б: docker ps ===
CONTAINER ID   IMAGE                         COMMAND                  CREATED         STATUS         PORTS                                     NAMES
99ece7939b67   wordpress:6.8-php8.3-apache   "docker-entrypoint.s…"   2 minutes ago   Up 2 minutes   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   wp_web
f879b34de473   mysql:8.0                     "docker-entrypoint.s…"   2 minutes ago   Up 2 minutes   3306/tcp, 33060/tcp                       wp_db

=== Блок Б: docker stats ===
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O          BLOCK I/O         PIDS
99ece7939b67   wp_web    0.00%     128.4MiB / 512MiB   25.09%    500kB / 113kB    125MB / 67.5MB    11
f879b34de473   wp_db     1.95%     423.5MiB / 512MiB   82.71%    44.4kB / 480kB   90.1MB / 17.3MB   38

=== Блок Б: ограничения из docker inspect ===
/wp_db: Memory=536870912 NanoCpus=500000000 OOMKilled=false Restart=unless-stopped
/wp_web: Memory=536870912 NanoCpus=500000000 OOMKilled=false Restart=unless-stopped

=== Блок Б: curl -I http://localhost:8080 ===
HTTP/1.1 200 OK
Date: Wed, 16 Dec 2026 19:40:10 GMT
Server: Apache/2.4.65 (Debian)
X-Powered-By: PHP/8.3.28
Link: <http://127.0.0.1:8080/index.php?rest_route=/>; rel="https://api.w.org/"
Content-Type: text/html; charset=UTF-8
```

---

### 6. Часть 6: `script_passport_v5.sh`, отчёты для трёх состояний Docker и лог

Листинг кода (`script_passport_v5.sh`):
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
```

#### Отчёты для трёх состояний Docker

**1) Docker установлен и запущен с контейнерами** (`inventory_docker_running.txt`):
```text
=== Docker ===
Версия клиента: 29.10.2
Версия сервера: 29.10.2

Образы:
Репозиторий | Тег | ID | Размер
my-ubuntu | 1.0 | f5021be38494 | 119MB
nginx | latest | de707b1306d4 | 255MB
mysql | 8.0 | 7dcddc01f13b | 1.1GB
hello-world | latest | 8c1bdbe92e92 | 25.9kB
wordpress | 6.8-php8.3-apache | 30bff39330d1 | 1.06GB
ubuntu | latest | a8417def3fc3 | 163MB

Запущенные контейнеры:
ID | Имя | Образ | Статус | Порты
99ece7939b67 | wp_web | wordpress:6.8-php8.3-apache | Up 8 minutes | 0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
f879b34de473 | wp_db | mysql:8.0 | Up 8 minutes | 3306/tcp, 33060/tcp
```

**2) Docker установлен, но служба остановлена** (`inventory_docker_stopped.txt`):
```text
=== Docker ===
Docker установлен, служба не запущена
```

**3) Docker не установлен** (`inventory_no_docker.txt`):
```text
=== Docker ===
Docker не установлен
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
2026-11-19 10:51:12 | format=v3 | user=shv3ps | report=PASSPORT/inventory.txt
2026-12-14 23:42:18 | format=v4 | user=shv3ps | report=PASSPORT/inventory.txt
2026-12-14 23:42:20 | format=v4 | user=shv3ps | report=PASSPORT/inventory_with_lvm.txt
2026-12-14 23:44:20 | format=v4 | user=shv3ps | report=PASSPORT/inventory.txt
2026-12-14 23:44:22 | format=v4 | user=shv3ps | report=PASSPORT/inventory_with_lvm.txt
2026-12-16 22:46:13 | format=v5 | user=shv3ps | report=PASSPORT/inventory.txt
2026-12-16 22:46:22 | format=v5 | user=shv3ps | report=PASSPORT/inventory_docker_running.txt
2026-12-16 22:47:12 | format=v5 | user=shv3ps | report=PASSPORT/inventory_docker_stopped.txt
```

---

## Вопросы и задания

## Вопросы и задания

**1. Чем контейнер отличается от виртуальной машины? Какие механизмы ядра Linux обеспечивают изоляцию контейнера?**  

Виртуальная машина запускает целую отдельную ОС со своим ядром, поэтому долго грузится и тратит много ресурсов. Контейнер использует ядро хоста и по сути является обычным изолированным процессом, поэтому стартует за секунды и почти ничего не весит. Изоляцию обеспечивают механизмы ядра Linux: `namespaces` (изолируют процессы, сеть, файловую систему), `cgroups` (ограничивают CPU и память) и слоистая ФС (`OverlayFS`).

**2. Чем образ отличается от контейнера? Что происходит с данными в контейнере при его удалении? Почему `nano` не появился в исходном образе `ubuntu`, когда вы установили его в контейнере?**  

Образ — это неизменяемый шаблон (только для чтения), а контейнер — его запущенная копия с тонким верхним слоем для записи. При удалении контейнера этот слой уничтожается, и все записанные внутри данные пропадают. Когда мы поставили `nano` в контейнере `base`, он попал только в слой этого контейнера, а сам образ `ubuntu` не изменился.

**3. Что делает `docker commit` и что показывает `docker diff`? Какой слой контейнера попадает в новый образ, а что в образ не попадает?**  

`docker diff` показывает, какие файлы в контейнере добавлены (`A`), изменены (`C`) или удалены (`D`) по сравнению с образом. `docker commit` сохраняет верхний изменяемый слой контейнера как новый слой нового образа. При этом в образ не попадают данные из смонтированных томов (`volume`) и папок хоста (`bind mount`).

**4. Чем образ, созданный через `commit`, хуже образа из `Dockerfile`? Назовите не менее трёх причин и скажите, в каких случаях `commit` всё же уместен.**  

- **Непонятно, как собран:** нельзя повторить сборку с нуля и хранить рецепт в Git.
- **Большой размер и мусор:** в образ попадают кеши `apt` и история команд (`my_ubuntu_nano` весил 240 МБ, а `my-ubuntu:1.0` из `Dockerfile` — 119 МБ).
- **Небезопасно:** в историю оболочки или временные файлы могут случайно попасть пароли.  

`commit` уместен только для быстрой отладки — например, сохранить состояние сломавшегося контейнера, чтобы разобраться в ошибке.

**5. Был ли контейнер MySQL доступен из внешней сети? Почему?**  

Нет, не был. Мы не публиковали его порт флагом `-p`, поэтому MySQL (порт `3306`) доступен только внутри сети `wp_net` для контейнера WordPress.

**6. Почему сайт после пересоздания контейнеров в Блоке Б остался доступным и с теми же данными?**  

Потому что база данных и файлы сайта хранились на хосте через `bind mount` (`/wp/db_data` и `/wp/wp_data`). Удаление контейнеров эти папки не тронуло, и новые контейнеры просто подключили те же данные.

**7. Как в Docker автоматически запускать контейнеры при старте системы без `docker-compose`?**  

Добавить при запуске `docker run` флаг политики перезапуска, например `--restart unless-stopped` (или `--restart always`). Тогда демон Docker сам поднимет контейнеры после перезагрузки.

**8. Как поставить конкретную версию образа и почему тег `latest` нежелателен в учебных и производственных конфигурациях?**  

Версию указывают через двоеточие (тегом), например `mysql:8.0` или `wordpress:6.8-php8.3-apache`. Тег `latest` со временем начинает указывать на более новые версии, из-за чего при повторном запуске на другой машине проект может неожиданно сломаться.

**9. Как в Linux посмотреть строку запуска процесса (команду и её ключи), в том числе процесса контейнера?**  

Через `ps -ef` / `ps aux` или прочитав файл `/proc/<PID>/cmdline`. Поскольку процесс контейнера работает на общем ядре, он точно так же виден на хосте.

**10. В чём преимущество передачи параметров через файл (`--env-file`) по сравнению с ключами `-e` в командной строке?**  

Пароли не сохраняются в истории команд (`~/.bash_history`) и не светятся в списке процессов (`ps -ef`). Плюс отдельный файл удобно редактировать и закрыть правами `chmod 600`.

**11. Чем опасна команда `docker rm -f $(docker ps -aq)`? Зачем в однострочнике нужен запрос подтверждения и что происходит с данными в bind mount после такой очистки?**  

Она без предупреждения и принудительно (`SIGKILL`) удаляет вообще все контейнеры на машине, включая нужные или чужие сервисы. Запрос подтверждения защищает от случайного запуска по ошибке. Данные в `bind mount` на хосте при этом не удаляются — пропадают только сами контейнеры и их внутренний слой.

**12. Как ваш скрипт определяет, что Docker установлен и работает? Что покажет скрипт, если служба остановлена?**  

Наличие Docker проверяется через внутреннюю функцию `check_tool docker docker-ce` (внутри которой используется `command -v`), а работа службы — через `systemctl is-active --quiet docker`. Если служба остановлена, скрипт выведет «Docker установлен, служба не запущена» и спокойно продолжит работу без ошибки.
