<div align="center">

Министерство науки и высшего образования Российской Федерации  
ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ  
УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ  
НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО  

Факультет Прикладной информатики  

Дисциплина:  
«Введение в ОС Linux»  

**ПРАКТИЧЕСКАЯ РАБОТА № 4**  
«Подсистема хранения Linux: диски, файловые системы, LVM»  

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

### 1. Часть 1: вывод `lsblk`, `blockdev` и `df -h`

Вывод `lsblk -o NAME,SIZE,TYPE,MOUNTPOINT,MODEL` после подключения нового диска `/dev/sdb` (2 ГБ):
```text
NAME    SIZE TYPE MOUNTPOINT MODEL
sda      20G disk            VBOX HARDDISK
├─sda1   19G part /          
├─sda2    1K part            
└─sda5 1022M part [SWAP]     
sdb       2G disk            VBOX HARDDISK
sr0    1024M rom             VBOX CD-ROM
```

Вывод `blockdev --getss /dev/sdb`, `blockdev --getsz /dev/sdb` и `lsblk -b`:
```text
=== Размер сектора (байт) ===
512
=== Количество секторов (по 512 Б) ===
4194304
=== Детально через lsblk ===
NAME       SIZE LOG-SEC PHY-SEC
sdb  2147483648     512     512
```

Проверка разметки GPT и раздела `/dev/sdb1` (`lsblk /dev/sdb`, `fdisk -l /dev/sdb`):
```text
NAME   MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdb      8:16   0   2G  0 disk 
└─sdb1   8:17   0   1G  0 part 
Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: BF9D6874-D994-4F6D-934E-FD22858E206C

Device     Start     End Sectors Size Type
/dev/sdb1   2048 2099199 2097152   1G Linux filesystem
```

Создание ФС ext4 (`mkfs.ext4`), определение UUID (`blkid`) и проверка монтирования (`findmnt`):
```text
Creating filesystem with 262144 4k blocks and 65536 inodes
Filesystem UUID: a97c6c8b-3cfc-48fc-ad12-f4d57e7dc099
Superblock backups stored on blocks: 
	32768, 98304, 163840, 229376

Allocating group tables: 0/8         done                            
Writing inode tables: 0/8         done                            
Creating journal (8192 blocks): done
Writing superblocks and filesystem accounting information: 0/8         done

/dev/sdb1: UUID="a97c6c8b-3cfc-48fc-ad12-f4d57e7dc099" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="1861c6f5-5dcb-48c0-be6e-69a1299e62b4"
TARGET     SOURCE    FSTYPE OPTIONS
/mnt/disk1 /dev/sdb1 ext4   rw,relatime
```

Вывод `df -h`:
```text
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
udev               448M            0  448M            0% /dev
tmpfs               97M         1,1M   96M            2% /run
/dev/sda1           19G          12G  5,7G           68% /
tmpfs              484M            0  484M            0% /dev/shm
tmpfs              5,0M            0  5,0M            0% /run/lock
tmpfs              1,0M            0  1,0M            0% /run/credentials/systemd-journald.service
tmpfs              484M         4,0K  484M            1% /tmp
tmpfs              1,0M            0  1,0M            0% /run/credentials/getty@tty1.service
tmpfs               97M         140K   97M            1% /run/user/1000
/dev/sdb1          974M         284K  906M            1% /mnt/disk1
```

---

### 2. Часть 2: вывод `tune2fs` (корневая ФС, значения до и после изменения резерва), вывод `df -i`

Параметры суперблока корневой ФС (`findmnt -no SOURCE /` и `tune2fs -l /dev/sda1`):
```text
Корневое устройство: /dev/sda1
Filesystem magic number:  0xEF53
Filesystem state:         clean
Inode count:              1245184
Block count:              4980480
Reserved block count:     249024
Free blocks:              1813639
Free inodes:              1057268
Block size:               4096
Last write time:          Mon Dec 14 17:05:14 2026
Mount count:              33
```

Вывод `df -h /` и `df -i /`:
```text
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/sda1           19G          12G  5,7G           68% /
Файловая система  Iнодов IИспользовано IСвободно IИспользовано% Cмонтировано в
/dev/sda1        1245184        187939   1057245            16% /
```

Изменение доли резервируемых блоков на `/dev/sdb1` (`tune2fs -m 1 /dev/sdb1`) — значения до и после:
```text
=== ДО изменения резерва ===
Block count:              262144
Reserved block count:     13107
Block size:               4096
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/sdb1          974M         284K  906M            1% /mnt/disk1
tune2fs 1.47.2 (1-Jan-2025)
Setting reserved blocks percentage to 1% (2621 blocks)
=== ПОСЛЕ изменения резерва ===
Block count:              262144
Reserved block count:     2621
Block size:               4096
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/sdb1          974M         284K  947M            1% /mnt/disk1
```

---

### 3. Часть 3: `fdisk -l` до и после, команды `resize2fs`

Состояние раздела и ФС до увеличения (`df -h /mnt/disk1`, `fdisk -l /dev/sdb`):
```text
=== ДО увеличения ===
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/sdb1          974M         284K  947M            1% /mnt/disk1
Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: BF9D6874-D994-4F6D-934E-FD22858E206C

Device     Start     End Sectors Size Type
/dev/sdb1   2048 2099199 2097152   1G Linux filesystem
```

Состояние раздела после переразметки в `fdisk` (`Start` сохранён = `2048`, сигнатура ext4 сохранена):
```text
=== ПОСЛЕ изменения раздела ===
Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: BF9D6874-D994-4F6D-934E-FD22858E206C

Device     Start     End Sectors Size Type
/dev/sdb1   2048 4192255 4190208   2G Linux filesystem
```

Команды проверки и расширения ФС:
```bash
sudo umount /mnt/disk1
sudo fdisk /dev/sdb          # d -> n (Start=2048, End=default) -> N (сохранить ext4) -> w
sudo e2fsck -f /dev/sdb1
sudo resize2fs /dev/sdb1
sudo mount /dev/sdb1 /mnt/disk1
```

Вывод `e2fsck -f`, `blockdev --getsize64`, `resize2fs`, проверка файла и `df -h` после монтирования:
```text
=== Проверка ФС (e2fsck) ===
/dev/sdb1: 13/131072 files (0.0% non-contiguous), 17261/523776 blocks
=== Размер раздела в байтах ===
2145386496
=== Увеличение ФС (resize2fs) ===
Resizing the filesystem on /dev/sdb1 to 523776 (4k) blocks.
The filesystem on /dev/sdb1 is now 523776 (4k) blocks long.

=== После монтирования ===
debian
Файловая система Размер Использовано  Дост Использовано% Cмонтировано в
/dev/sdb1          2,0G         284K  1,9G            1% /mnt/disk1
```

---

### 4. Часть 4: выводы `lsblk`, `vgs`/`vgdisplay`, `lvs`/`lvdisplay`, `df -hT`; расширение `lv_linear`

Физические тома после `pvcreate` (`pvs`):
```text
  PV         VG Fmt  Attr PSize  PFree 
  /dev/sdc1     lvm2 ---  <2,00g <2,00g
  /dev/sdd1     lvm2 ---  <2,00g <2,00g
  /dev/sde1     lvm2 ---  <2,00g <2,00g
  /dev/sdf1     lvm2 ---  <2,00g <2,00g
  /dev/sdg1     lvm2 ---  <2,00g <2,00g
  /dev/sdh1     lvm2 ---  <2,00g <2,00g
  /dev/sdi1     lvm2 ---  <2,00g <2,00g
```

Вывод `lsblk` после создания `gr01/lv_linear`, `gr02/lv_stripe` и `gr03/lv_mirror`:
```text
NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda                           8:0    0   20G  0 disk 
├─sda1                        8:1    0   19G  0 part /
├─sda2                        8:2    0    1K  0 part 
└─sda5                        8:5    0 1022M  0 part [SWAP]
sdb                           8:16   0    2G  0 disk 
└─sdb1                        8:17   0    2G  0 part 
sdc                           8:32   0    2G  0 disk 
└─sdc1                        8:33   0    2G  0 part 
  └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
sdd                           8:48   0    2G  0 disk 
└─sdd1                        8:49   0    2G  0 part 
  └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
sde                           8:64   0    2G  0 disk 
└─sde1                        8:65   0    2G  0 part 
  └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
sdf                           8:80   0    2G  0 disk 
└─sdf1                        8:81   0    2G  0 part 
  └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
sdg                           8:96   0    2G  0 disk 
└─sdg1                        8:97   0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdh                           8:112  0    2G  0 disk 
└─sdh1                        8:113  0    2G  0 part 
  ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm  
  │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
  └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm  
    └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
sdi                           8:128  0    2G  0 disk 
└─sdi1                        8:129  0    2G  0 part 
sr0                          11:0    1 1024M  1 rom  
```

Выводы `vgs` и `vgdisplay`:
```text
  VG   #PV #LV #SN Attr   VSize VFree   
  gr01   2   1   0 wz--n- 3,99g 1016,00m
  gr02   2   1   0 wz--n- 3,99g       0 
  gr03   2   1   0 wz--n- 3,99g    1,98g
  --- Volume group ---
  VG Name               gr02
  System ID             
  Format                lvm2
  Metadata Areas        2
  Metadata Sequence No  2
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                1
  Open LV               1
  Max PV                0
  Cur PV                2
  Act PV                2
  VG Size               3,99 GiB
  PE Size               4,00 MiB
  Total PE              1022
  Alloc PE / Size       1022 / 3,99 GiB
  Free  PE / Size       0 / 0   
  VG UUID               fM2Rrl-18aH-qAXq-K2KE-ZTAB-DEBs-UyNJ6v
   
  --- Volume group ---
  VG Name               gr01
  System ID             
  Format                lvm2
  Metadata Areas        2
  Metadata Sequence No  2
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                1
  Open LV               1
  Max PV                0
  Cur PV                2
  Act PV                2
  VG Size               3,99 GiB
  PE Size               4,00 MiB
  Total PE              1022
  Alloc PE / Size       768 / 3,00 GiB
  Free  PE / Size       254 / 1016,00 MiB
  VG UUID               aYBN9q-rvDs-kryr-6ahG-TDtK-CFn3-0mWDml
   
  --- Volume group ---
  VG Name               gr03
  System ID             
  Format                lvm2
  Metadata Areas        2
  Metadata Sequence No  3
  VG Access             read/write
  VG Status             resizable
  MAX LV                0
  Cur LV                1
  Open LV               1
  Max PV                0
  Cur PV                2
  Act PV                2
  VG Size               3,99 GiB
  PE Size               4,00 MiB
  Total PE              1022
  Alloc PE / Size       514 / <2,01 GiB
  Free  PE / Size       508 / 1,98 GiB
  VG UUID               I1FPZI-fW5x-LHRG-KC4q-5Oy6-6VqE-sfLKeF
```

Выводы `lvs -a -o name,vg_name,attr,size,segtype,copy_percent,devices`, `lvdisplay` и `df -hT`:
```text
  LV                   VG   Attr       LSize Type    Cpy%Sync Devices                                    
  lv_linear            gr01 -wi-ao---- 3,00g linear           /dev/sdc1(0)                               
  lv_linear            gr01 -wi-ao---- 3,00g linear           /dev/sdd1(0)                               
  lv_stripe            gr02 -wi-ao---- 3,99g striped          /dev/sde1(0),/dev/sdf1(0)                  
  lv_mirror            gr03 rwi-aor--- 1,00g raid1   100,00   lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
  [lv_mirror_rimage_0] gr03 iwi-aor--- 1,00g linear           /dev/sdg1(1)                               
  [lv_mirror_rimage_1] gr03 iwi-aor--- 1,00g linear           /dev/sdh1(1)                               
  [lv_mirror_rmeta_0]  gr03 ewi-aor--- 4,00m linear           /dev/sdg1(0)                               
  [lv_mirror_rmeta_1]  gr03 ewi-aor--- 4,00m linear           /dev/sdh1(0)                               
  --- Logical volume ---
  LV Path                /dev/gr02/lv_stripe
  LV Name                lv_stripe
  VG Name                gr02
  LV UUID                V1jyFv-s3D0-WZwb-nk4F-e3SA-8QNx-PVlJBT
  LV Write Access        read/write
  LV Creation host, time debian, 2026-12-14 18:47:15 +0300
  LV Status              available
  # open                 1
  LV Size                3,99 GiB
  Current LE             1022
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     512
  Block device           254:1
   
  --- Logical volume ---
  LV Path                /dev/gr01/lv_linear
  LV Name                lv_linear
  VG Name                gr01
  LV UUID                HUTqTq-rb73-1OaP-xLMt-rZtw-1PYz-1qxd0A
  LV Write Access        read/write
  LV Creation host, time debian, 2026-12-14 18:43:10 +0300
  LV Status              available
  # open                 1
  LV Size                3,00 GiB
  Current LE             768
  Segments               2
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           254:0
   
  --- Logical volume ---
  LV Path                /dev/gr03/lv_mirror
  LV Name                lv_mirror
  VG Name                gr03
  LV UUID                jrpeQN-RfaS-rBNO-GhmX-JDIe-nD7U-ydvgcu
  LV Write Access        read/write
  LV Creation host, time debian, 2026-12-14 18:49:01 +0300
  LV Status              available
  # open                 1
  LV Size                1,00 GiB
  Current LE             256
  Mirrored volumes       2
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           254:6

=== DF -hT ===
Файловая система           Тип  Размер Использовано  Дост Использовано% Cмонтировано в
/dev/mapper/gr01-lv_linear ext4   2,9G         792K  2,8G            1% /mnt/vol1
/dev/mapper/gr02-lv_stripe ext4   3,9G         1,1M  3,7G            1% /mnt/vol2
/dev/mapper/gr03-lv_mirror ext4   974M         280K  906M            1% /mnt/vol3
```

Расширение `lv_linear` на +1 ГБ без размонтирования (`vgextend gr01 /dev/sdi1` и `lvextend -r -L +1G /dev/gr01/lv_linear`) — до и после:
```text
=== ДО расширения lv_linear ===
NAME               MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdc                  8:32   0   2G  0 disk 
└─sdc1               8:33   0   2G  0 part 
  └─gr01-lv_linear 254:0    0   3G  0 lvm  /mnt/vol1
sdd                  8:48   0   2G  0 disk 
└─sdd1               8:49   0   2G  0 part 
  └─gr01-lv_linear 254:0    0   3G  0 lvm  /mnt/vol1
sdi                  8:128  0   2G  0 disk 
└─sdi1               8:129  0   2G  0 part 
  VG   #PV #LV #SN Attr   VSize VFree   
  gr01   2   1   0 wz--n- 3,99g 1016,00m
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 3,00g                                                    
Файловая система           Размер Использовано  Дост Использовано% Cмонтировано в
/dev/mapper/gr01-lv_linear   2,9G         792K  2,8G            1% /mnt/vol1

=== ПОСЛЕ расширения lv_linear ===
NAME               MAJ:MIN RM SIZE RO TYPE MOUNTPOINTS
sdc                  8:32   0   2G  0 disk 
└─sdc1               8:33   0   2G  0 part 
  └─gr01-lv_linear 254:0    0   4G  0 lvm  /mnt/vol1
sdd                  8:48   0   2G  0 disk 
└─sdd1               8:49   0   2G  0 part 
  └─gr01-lv_linear 254:0    0   4G  0 lvm  /mnt/vol1
sdi                  8:128  0   2G  0 disk 
└─sdi1               8:129  0   2G  0 part 
  └─gr01-lv_linear 254:0    0   4G  0 lvm  /mnt/vol1
  VG   #PV #LV #SN Attr   VSize  VFree 
  gr01   3   1   0 wz--n- <5,99g <1,99g
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 4,00g                                                    
Файловая система           Размер Использовано  Дост Использовано% Cмонтировано в
/dev/mapper/gr01-lv_linear   3,9G         792K  3,7G            1% /mnt/vol1
```

---

### 5. Часть 5: текст `/etc/fstab`, вывод `findmnt` после перезагрузки

Содержимое `/etc/fstab`:
```text
# /etc/fstab: static file system information.
#
# Use 'blkid' to print the universally unique identifier for a
# device; this may be used with UUID= as a more robust way to name devices
# that works even if disks are added and removed. See fstab(5).
#
# systemd generates mount units based on this file, see systemd.mount(5).
# Please run 'systemctl daemon-reload' after making changes here.
#
# <file system> <mount point>   <type>  <options>       <dump>  <pass>
# / was on /dev/sda1 during installation
UUID=2e0a8168-418d-4abb-97c4-616b859afb38 /               ext4    errors=remount-ro 0       1
# swap was on /dev/sda5 during installation
UUID=7e317427-4188-4f2c-8b3c-30536cd6eb39 none            swap    sw              0       0
/dev/sr0        /media/cdrom0   udf,iso9660 user,noauto     0       0

# LVM тома (ПР №4)
/dev/mapper/gr01-lv_linear  /mnt/vol1  ext4  defaults,nofail,x-systemd.device-timeout=5s  0  2
/dev/mapper/gr02-lv_stripe  /mnt/vol2  ext4  defaults,nofail,x-systemd.device-timeout=5s  0  2
/dev/mapper/gr03-lv_mirror  /mnt/vol3  ext4  defaults,nofail,x-systemd.device-timeout=5s  0  2
```

Выводы `findmnt` и `df -h` после перезагрузки:
```text
=== findmnt после перезагрузки ===
TARGET      SOURCE                     FSTYPE OPTIONS
/           /dev/sda1                  ext4   rw,relatime,errors=remount-ro
├─/mnt/vol3 /dev/mapper/gr03-lv_mirror ext4   rw,relatime
├─/mnt/vol1 /dev/mapper/gr01-lv_linear ext4   rw,relatime
└─/mnt/vol2 /dev/mapper/gr02-lv_stripe ext4   rw,relatime,stripe=32

=== df -h ===
Файловая система           Размер Использовано  Дост Использовано% Cмонтировано в
/dev/mapper/gr01-lv_linear   3,9G         796K  3,7G            1% /mnt/vol1
/dev/mapper/gr02-lv_stripe   3,9G         1,1M  3,7G            1% /mnt/vol2
/dev/mapper/gr03-lv_mirror   974M         280K  906M            1% /mnt/vol3
```

---

### 6. Часть 6: сценарий А (авария диска в зеркале) и сценарий Б (снапшот)

#### Сценарий А. Последовательность команд и диагностика

Последовательность выполненных команд:
```bash
# 1. Создание контрольного файла до аварии
echo "Важные данные на зеркале RAID1: $(date)" | sudo tee /mnt/vol3/important.txt
sync
# (Снимок ВМ, выключение, удаление диска d6 и добавление нового диска d8 в VirtualBox)

# 2. Диагностика после загрузки (новый диск d8 определился как /dev/sdg)
findmnt /mnt/vol3
sudo journalctl -b | grep -iE 'gr03|lv_mirror|vol3|lvm'
sudo dmesg | grep -iE 'dm-|raid|lvm'
sudo pvs
sudo vgs
sudo lvs -a -o+devices

# 3. Аварийная активация, монтирование и проверка сохранности файла
sudo vgchange -ay --activationmode degraded gr03
sudo mount /dev/gr03/lv_mirror /mnt/vol3
cat /mnt/vol3/important.txt

# 4. Разметка нового диска d8 (/dev/sdg), восстановление зеркала и удаление пропавшего PV
printf "label: gpt\ntype=E6D6D379-B507-44C2-A23C-238F2A3DF928\n" | sudo sfdisk /dev/sdg
sudo pvcreate /dev/sdg1
sudo vgextend gr03 /dev/sdg1
sudo lvconvert --repair -y gr03/lv_mirror
sudo vgreduce --removemissing gr03

# 5. Проверка синхронизации
sudo lvs -a -o name,vg_name,attr,copy_percent,devices gr03
sudo pvs
sudo vgs gr03
```

Выводы диагностики при отказе диска (`journalctl`, `dmesg`, `pvs`, `vgs`, `lvs`) и состояние после восстановления:
```text
=== journalctl ===
дек 14 22:27:32 debian systemd[1]: Expecting device dev-mapper-gr03\x2dlv_mirror.device - /dev/mapper/gr03-lv_mirror...
дек 14 22:27:32 debian systemd[1]: Listening on lvm2-lvmpolld.socket - LVM2 poll daemon socket.
дек 14 22:27:32 debian systemd[1]: Starting lvm2-monitor.service - Monitoring of LVM2 mirrors, snapshots etc. using dmeventd or progress polling...
дек 14 22:27:32 debian lvm[337]:   WARNING: Couldn't find device with uuid 7RB5r1-wQqt-gpsL-Xgg8-jp5J-eiZh-fsQkUV.
дек 14 22:27:32 debian lvm[337]:   WARNING: VG gr03 is missing PV 7RB5r1-wQqt-gpsL-Xgg8-jp5J-eiZh-fsQkUV (last written to /dev/sdh1).
дек 14 22:27:32 debian lvm[337]:   1 logical volume(s) in volume group "gr02" monitored
дек 14 22:27:32 debian lvm[337]:   1 logical volume(s) in volume group "gr01" monitored
дек 14 22:27:32 debian systemd[1]: Finished lvm2-monitor.service - Monitoring of LVM2 mirrors, snapshots etc. using dmeventd or progress polling.
дек 14 22:27:33 debian lvm[453]: PV /dev/sdi1 online, VG gr02 is complete.
дек 14 22:27:33 debian lvm[453]: VG gr02 finished
дек 14 22:27:33 debian lvm[454]: PV /dev/sde1 online, VG gr02 is complete.
дек 14 22:27:33 debian lvm[454]: VG gr02 finished
дек 14 22:27:33 debian lvm[464]: PV /dev/sdd1 online, VG gr01 is complete.
дек 14 22:27:33 debian lvm[464]: VG gr01 finished
дек 14 22:27:33 debian lvm[463]: PV /dev/sdf1 online, VG gr03 incomplete (need 1).
дек 14 22:27:33 debian lvm[458]: PV /dev/sdh1 online, VG gr01 is complete.
дек 14 22:27:33 debian lvm[458]: VG gr01 finished
дек 14 22:27:33 debian lvm[462]: PV /dev/sdc1 online, VG gr01 is complete.
дек 14 22:27:33 debian lvm[462]: VG gr01 finished
дек 14 22:27:37 debian systemd[1]: dev-mapper-gr03\x2dlv_mirror.device: Job dev-mapper-gr03\x2dlv_mirror.device/start timed out.
дек 14 22:27:37 debian systemd[1]: Timed out waiting for device dev-mapper-gr03\x2dlv_mirror.device - /dev/mapper/gr03-lv_mirror.
дек 14 22:27:37 debian systemd[1]: Dependency failed for mnt-vol3.mount - /mnt/vol3.
дек 14 22:27:37 debian systemd[1]: mnt-vol3.mount: Job mnt-vol3.mount/start failed with result 'dependency'.
дек 14 22:27:37 debian systemd[1]: Dependency failed for systemd-fsck@dev-mapper-gr03\x2dlv_mirror.service - File System Check on /dev/mapper/gr03-lv_mirror.
дек 14 22:27:37 debian systemd[1]: systemd-fsck@dev-mapper-gr03\x2dlv_mirror.service: Job systemd-fsck@dev-mapper-gr03\x2dlv_mirror.service/start failed with result 'dependency'.
дек 14 22:27:37 debian systemd[1]: dev-mapper-gr03\x2dlv_mirror.device: Job dev-mapper-gr03\x2dlv_mirror.device/start failed with result 'timeout'.

=== dmesg ===
[    6.926958] device-mapper: ioctl: 4.48.0-ioctl (2023-03-01) initialised: dm-devel@lists.linux.dev
[    8.419022] systemd[1]: Listening on dm-event.socket - Device-mapper event daemon FIFOs.
[    8.419048] systemd[1]: Listening on lvm2-lvmpolld.socket - LVM2 poll daemon socket.
[    8.449827] systemd[1]: Starting lvm2-monitor.service - Monitoring of LVM2 mirrors, snapshots etc. using dmeventd or progress polling...
[    9.721202] EXT4-fs (dm-0): mounted filesystem 23ceaced-ee0f-4bc6-9033-c1a3fbe87366 r/w with ordered data mode. Quota mode: none.
[    9.738438] EXT4-fs (dm-1): mounted filesystem 08b325fd-2042-4e58-8a7b-78a727bb1591 r/w with ordered data mode. Quota mode: none.

=== LVM диагностика (поломка) ===
  PV         VG   Fmt  Attr PSize  PFree   
  /dev/sdc1  gr01 lvm2 a--  <2,00g       0 
  /dev/sdd1  gr01 lvm2 a--  <2,00g       0 
  /dev/sde1  gr02 lvm2 a--  <2,00g       0 
  /dev/sdf1  gr03 lvm2 a--  <2,00g 1016,00m
  /dev/sdh1  gr01 lvm2 a--  <2,00g   <1,99g
  /dev/sdi1  gr02 lvm2 a--  <2,00g       0 
  [unknown]  gr03 lvm2 a-m  <2,00g 1016,00m
  VG   #PV #LV #SN Attr   VSize  VFree 
  gr01   3   1   0 wz--n- <5,99g <1,99g
  gr02   2   1   0 wz--n-  3,99g     0 
  gr03   2   1   0 wz-pn-  3,99g  1,98g
  LV                   VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert Devices                                    
  lv_linear            gr01 -wi-ao---- 4,00g                                                     /dev/sdc1(0)                               
  lv_linear            gr01 -wi-ao---- 4,00g                                                     /dev/sdd1(0)                               
  lv_linear            gr01 -wi-ao---- 4,00g                                                     /dev/sdh1(0)                               
  lv_stripe            gr02 -wi-ao---- 3,99g                                                     /dev/sdi1(0),/dev/sde1(0)                  
  lv_mirror            gr03 rwi---r-p- 1,00g                                                     lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
  [lv_mirror_rimage_0] gr03 Iwi---r--- 1,00g                                                     /dev/sdf1(1)                               
  [lv_mirror_rimage_1] gr03 Iwi---r-p- 1,00g                                                     [unknown](1)                               
  [lv_mirror_rmeta_0]  gr03 ewi---r--- 4,00m                                                     /dev/sdf1(0)                               
  [lv_mirror_rmeta_1]  gr03 ewi---r-p- 4,00m                                                     [unknown](0)                               
Важные данные на зеркале RAID1: Пн 14 дек 2026 22:16:46 MSK

=== После восстановления зеркала ===
  LV                   VG   Attr       Cpy%Sync Devices                                    
  lv_mirror            gr03 rwi-aor--- 100,00   lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
  [lv_mirror_rimage_0] gr03 iwi-aor---          /dev/sdf1(1)                               
  [lv_mirror_rimage_1] gr03 iwi-aor---          /dev/sdg1(1)                               
  [lv_mirror_rmeta_0]  gr03 ewi-aor---          /dev/sdf1(0)                               
  [lv_mirror_rmeta_1]  gr03 ewi-aor---          /dev/sdg1(0)                               
  PV         VG   Fmt  Attr PSize  PFree   
  /dev/sdc1  gr01 lvm2 a--  <2,00g       0 
  /dev/sdd1  gr01 lvm2 a--  <2,00g       0 
  /dev/sde1  gr02 lvm2 a--  <2,00g       0 
  /dev/sdf1  gr03 lvm2 a--  <2,00g 1016,00m
  /dev/sdg1  gr03 lvm2 a--  <2,00g 1016,00m
  /dev/sdh1  gr01 lvm2 a--  <2,00g   <1,99g
  /dev/sdi1  gr02 lvm2 a--  <2,00g       0 
  VG   #PV #LV #SN Attr   VSize VFree
  gr03   2   1   0 wz--n- 3,99g 1,98g
```

#### Сценарий Б. Снапшот активно изменяемых данных

Команды сценария Б:
```bash
# Во второй консоли — непрерывная запись времени раз в 3 секунды:
sudo bash -c 'while true; do date >> /mnt/vol1/live.txt; sleep 3; done'

# В первой консоли — создание и монтирование снапшота, сравнение и удаление:
sudo lvcreate -s -n snap1 -L 1G /dev/gr01/lv_linear
sudo mkdir -p /mnt/snap
sudo mount -o ro /dev/gr01/snap1 /mnt/snap
# (остановка цикла записи Ctrl+C во второй консоли)
wc -l /mnt/snap/live.txt /mnt/vol1/live.txt
diff -u /mnt/snap/live.txt /mnt/vol1/live.txt
sudo lvs -o lv_name,vg_name,origin,data_percent,lv_size gr01
sudo umount /mnt/snap
sudo lvremove -y /dev/gr01/snap1
sudo lvs gr01
```

Результат сравнения файлов и состояние снапшота:
```text
=== Количество строк ===
  13 /mnt/snap/live.txt
  29 /mnt/vol1/live.txt
  42 итого
=== Различия (diff) ===
--- /mnt/snap/live.txt	2026-12-14 22:54:46.580919998 +0300
+++ /mnt/vol1/live.txt	2026-12-14 22:55:34.690091901 +0300
@@ -11,3 +11,19 @@
 Пн 14 дек 2026 22:54:40 MSK
 Пн 14 дек 2026 22:54:43 MSK
 Пн 14 дек 2026 22:54:46 MSK
+Пн 14 дек 2026 22:54:49 MSK
+Пн 14 дек 2026 22:54:52 MSK
+Пн 14 дек 2026 22:54:55 MSK
+Пн 14 дек 2026 22:54:58 MSK
+Пн 14 дек 2026 22:55:01 MSK
+Пн 14 дек 2026 22:55:04 MSK
+Пн 14 дек 2026 22:55:07 MSK
+Пн 14 дек 2026 22:55:10 MSK
+Пн 14 дек 2026 22:55:13 MSK
+Пн 14 дек 2026 22:55:16 MSK
+Пн 14 дек 2026 22:55:19 MSK
+Пн 14 дек 2026 22:55:22 MSK
+Пн 14 дек 2026 22:55:25 MSK
+Пн 14 дек 2026 22:55:28 MSK
+Пн 14 дек 2026 22:55:31 MSK
+Пн 14 дек 2026 22:55:34 MSK
=== Статус снапшота (Data%) ===
  LV        VG   Origin    Data%  LSize
  lv_linear gr01                  4,00g
  snap1     gr01 lv_linear 0,01   1,00g
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 4,00g                                                    
```

---

### 7. Часть 7: `script_passport_v4.sh`, отчёты (с LVM и без LVM) и лог

Листинг кода (`script_passport_v4.sh`):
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
Формат отчёта: v4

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
    echo "$(date '+%Y-%m-%d %H:%M:%S') | format=v4 | user=$(whoami) | report=${OUTPUT_FILE}"  >> "$LOG_FILE"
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


echo "[INFO] Этап 2: формирование отчёта..."


{
    echo "============================================"
    echo " ПАСПОРТ СИСТЕМЫ  (формат v4)"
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


log_run

echo "[INFO] Отчёт сохранён: $OUTPUT_FILE"
echo "[INFO] Запись добавлена в лог: $LOG_FILE"
```

Сгенерированный отчёт для ВМ **с LVM** (`PASSPORT/inventory_with_lvm.txt`):
```text
============================================
 ПАСПОРТ СИСТЕМЫ  (формат v4)
 Дата: Вт 15 дек 2026 00:00:03 MSK
 Запустил: shv3ps
============================================

=== Дата ===
Вт 15 дек 2026 00:00:01 MSK

=== Имя хоста ===
debian

=== Информация о пользователе ===
shv3ps
---
shv3ps   sshd         2026-12-14 23:46 (10.0.2.2)
shv3ps   seat0        2026-12-14 22:27 (:0)

=== Рабочий каталог ===
/home/shv3ps

=== Файлы в каталоге ===
lab3_artifacts
lab4_artifacts
PASSPORT
script_passport_v2.sh
script_passport_v3.sh
script_passport_v4.sh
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
  Последний вход: ssh 10.0.2.2 Mon Dec 14 23:46:47 +0300 2026

Пользователь: prokofevmikhail (UID=1001)
  Группы: prokofevmikhail users
  Последняя смена пароля: Nov 17, 2026
  Последний вход: pts/2 10.0.2.2 Tue Nov 17 19:50:02 +0300 2026

Пользователь: pma (UID=1002)
  Группы: pma sudo users
  Последняя смена пароля: Nov 17, 2026
  Последний вход: ssh 10.0.2.2 Wed Nov 18 22:39:02 +0300 2026

Пользователь: u1 (UID=1003)
  Группы: u1 project
  Последняя смена пароля: Nov 17, 2026
  Последний вход: pts/0 Wed Nov 18 22:45:38 +0300 2026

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
  Последний вход: pts/0 Wed Nov 18 21:47:56 +0300 2026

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
   6889    1762 shv3ps   32.0 /home/shv3ps/.vscode-server/cli/servers/Stable-c1c08d4bc39acf595a956a93846b9cd257d466af/server/node --dns-result-order=ipv4first /home/shv3ps/.vscode-server/cli/servers/Stable-c1c08d4bc39acf595a956a93846b9cd257d466af/server/out/bootstrap-fork --type=extensionHost --transformURIs --useHostProxy=false
   1762    1757 shv3ps    9.0 /home/shv3ps/.vscode-server/cli/servers/Stable-c1c08d4bc39acf595a956a93846b9cd257d466af/server/node /home/shv3ps/.vscode-server/cli/servers/Stable-c1c08d4bc39acf595a956a93846b9cd257d466af/server/out/server-main.js --connection-token=remotessh --accept-server-license-terms --start-server --enable-remote-auto-shutdown --socket-path=/tmp/code-faea591a-9fd4-4ac3-a08d-16f391a80adb
   1346    1336 shv3ps    5.1 cinnamon --replace
   1823    1762 shv3ps    5.1 /home/shv3ps/.vscode-server/cli/servers/Stable-c1c08d4bc39acf595a956a93846b9cd257d466af/server/node /home/shv3ps/.vscode-server/cli/servers/Stable-c1c08d4bc39acf595a956a93846b9cd257d466af/server/out/bootstrap-fork --type=agentHost --logsPath /home/shv3ps/.vscode-server/data/logs/20261214T222755 --user-data-dir /home/shv3ps/.vscode-server/data --telemetry-level all
   1837    1762 shv3ps    3.8 /home/shv3ps/.vscode-server/cli/servers/Stable-c1c08d4bc39acf595a956a93846b9cd257d466af/server/node /home/shv3ps/.vscode-server/cli/servers/Stable-c1c08d4bc39acf595a956a93846b9cd257d466af/server/out/bootstrap-fork --type=ptyHost --logsPath /home/shv3ps/.vscode-server/data/logs/20261214T222755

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

=== Диски ===
Устройство | Объём | Сектор (Б) | Секторов | Модель
/dev/sda | 20G | 512 | 41943040 | VBOX HARDDISK
/dev/sdb | 2G | 512 | 4194304 | VBOX HARDDISK
/dev/sdc | 2G | 512 | 4194304 | VBOX HARDDISK
/dev/sdd | 2G | 512 | 4194304 | VBOX HARDDISK
/dev/sde | 2G | 512 | 4194304 | VBOX HARDDISK
/dev/sdf | 2G | 512 | 4194304 | VBOX HARDDISK
/dev/sdg | 2G | 512 | 4194304 | VBOX HARDDISK
/dev/sdh | 2G | 512 | 4194304 | VBOX HARDDISK
/dev/sdi | 2G | 512 | 4194304 | VBOX HARDDISK

=== Разделы ===
Раздел | Диск | Размер | Таблица разделов | PARTUUID
/dev/sda1 | /dev/sda | 19G | dos | c7f8f2fa-01
/dev/sda2 | /dev/sda | 1K | dos | c7f8f2fa-02
/dev/sda5 | /dev/sda | 1022M | dos | c7f8f2fa-05
/dev/sdb1 | /dev/sdb | 2G | gpt | c925b9bc-8e20-4d1d-aeee-ce8b89f40a08
/dev/sdc1 | /dev/sdc | 2G | gpt | 9f20802a-d729-4085-bc5d-a1baefbfc6af
/dev/sdd1 | /dev/sdd | 2G | gpt | 4e662236-ba0e-49d5-a0d0-67a38024f089
/dev/sde1 | /dev/sde | 2G | gpt | ab491a2d-ee6f-458d-8fff-146c8483d03f
/dev/sdf1 | /dev/sdf | 2G | gpt | 733e3025-93b0-46a1-8069-4c8c6f2af7c3
/dev/sdg1 | /dev/sdg | 2G | gpt | c9266d3e-990b-4216-8af9-e407d70c6b71
/dev/sdh1 | /dev/sdh | 2G | gpt | 2093c5dc-17a3-4db0-ab51-0462d4f98c65
/dev/sdi1 | /dev/sdi | 2G | gpt | d48bd8fe-f3fe-43f4-9489-4bac08b08ce6

=== Файловые системы ===
Устройство | Тип | UUID | Метка | Размер | Занято | Исп.%
/dev/sda1 | ext4 | 2e0a8168-418d-4abb-97c4-616b859afb38 | — | 19G | 12G | 66%
/dev/sda2 | — | — | — | 1K | — | —
/dev/sda5 | swap | 7e317427-4188-4f2c-8b3c-30536cd6eb39 | — | 1022M | — | —
/dev/sdb1 | ext4 | a97c6c8b-3cfc-48fc-ad12-f4d57e7dc099 | — | 2G | — | —
/dev/sdc1 | LVM2_member | mQaOLe-f8R7-U6Cl-cWbZ-d5QT-vmhf-uJy4cW | — | 2G | — | —
/dev/mapper/gr01-lv_linear | ext4 | 23ceaced-ee0f-4bc6-9033-c1a3fbe87366 | — | 3.9G | 800K | 1%
/dev/sdd1 | LVM2_member | xbSbUa-Rxv1-Pazy-J6SZ-TROF-wui7-AI4fUd | — | 2G | — | —
/dev/sde1 | LVM2_member | pARHEB-XmVJ-QzQZ-ycJ5-xcCl-CprZ-qqbDnw | — | 2G | — | —
/dev/mapper/gr02-lv_stripe | ext4 | 08b325fd-2042-4e58-8a7b-78a727bb1591 | — | 3.9G | 1.1M | 1%
/dev/sdf1 | LVM2_member | Ukv5xt-KHvj-uIG4-sIxy-wkMa-rzT5-HimSQJ | — | 2G | — | —
/dev/mapper/gr03-lv_mirror | ext4 | 2f1c1956-1e58-4493-b106-094e189a0353 | — | 974M | 284K | 1%
/dev/sdg1 | LVM2_member | C8dw39-fW8T-0rSV-Bt6q-dxWd-jMMH-Dc0dzn | — | 2G | — | —
/dev/sdh1 | LVM2_member | 1ukLX1-2OmN-xSQ8-gI42-1mjA-jSEN-3Z5L8c | — | 2G | — | —
/dev/sdi1 | LVM2_member | BC2GkL-lO0s-m8zL-1CCH-fXh7-iRWe-OFhqBq | — | 2G | — | —

=== Точки монтирования ===
Смонтированные дисковые ФС:
Источник | Точка монтирования | Тип | Опции
/dev/sda1 | / | ext4 | rw,relatime,errors=remount-ro
/dev/mapper/gr01-lv_linear | /mnt/vol1 | ext4 | rw,relatime
/dev/mapper/gr02-lv_stripe | /mnt/vol2 | ext4 | rw,relatime,stripe=32
/dev/mapper/gr03-lv_mirror | /mnt/vol3 | ext4 | rw,relatime

Сверка с /etc/fstab:
  [смонтировано]    / (ext4) <- UUID=2e0a8168-418d-4abb-97c4-616b859afb38
  [НЕ СМОНТИРОВАНО] /media/cdrom0 (udf,iso9660) <- /dev/sr0
  [смонтировано]    /mnt/vol1 (ext4) <- /dev/mapper/gr01-lv_linear
  [смонтировано]    /mnt/vol2 (ext4) <- /dev/mapper/gr02-lv_stripe
  [смонтировано]    /mnt/vol3 (ext4) <- /dev/mapper/gr03-lv_mirror
Несмонтированных записей в /etc/fstab: 1

=== LVM ===
Физические тома (PV):
  PV | VG | Fmt | Attr | PSize | PFree
  /dev/sdc1 | gr01 | lvm2 | a-- | <2.00g | 0 
  /dev/sdd1 | gr01 | lvm2 | a-- | <2.00g | 0 
  /dev/sde1 | gr02 | lvm2 | a-- | <2.00g | 0 
  /dev/sdf1 | gr03 | lvm2 | a-- | <2.00g | 1016.00m
  /dev/sdg1 | gr03 | lvm2 | a-- | <2.00g | 1016.00m
  /dev/sdh1 | gr01 | lvm2 | a-- | <2.00g | <1.99g
  /dev/sdi1 | gr02 | lvm2 | a-- | <2.00g | 0 

Группы томов (VG):
  VG | #PV | #LV | Attr | VSize | VFree | Ext
  gr01 | 3 | 1 | wz--n- | <5.99g | <1.99g | 4.00m
  gr02 | 2 | 1 | wz--n- | 3.99g | 0  | 4.00m
  gr03 | 2 | 1 | wz--n- | 3.99g | 1.98g | 4.00m

Логические тома (LV):
  LV | VG | Attr | LSize | Type | Cpy%Sync | Origin
  lv_linear | gr01 | -wi-ao---- | 4.00g | linear |  | 
  lv_linear | gr01 | -wi-ao---- | 4.00g | linear |  | 
  lv_linear | gr01 | -wi-ao---- | 4.00g | linear |  | 
  lv_stripe | gr02 | -wi-ao---- | 3.99g | striped |  | 
  lv_mirror | gr03 | rwi-aor--- | 1.00g | raid1 | 100.00 | 

Отображение и устройства LV:
  LV | VG | Attr | LSize | Type | Cpy%Sync | Devices
  lv_linear | gr01 | -wi-ao---- | 4.00g | linear |  | /dev/sdc1(0)
  lv_linear | gr01 | -wi-ao---- | 4.00g | linear |  | /dev/sdd1(0)
  lv_linear | gr01 | -wi-ao---- | 4.00g | linear |  | /dev/sdh1(0)
  lv_stripe | gr02 | -wi-ao---- | 3.99g | striped |  | /dev/sdi1(0),/dev/sde1(0)
  lv_mirror | gr03 | rwi-aor--- | 1.00g | raid1 | 100.00 | lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
  [lv_mirror_rimage_0] | gr03 | iwi-aor--- | 1.00g | linear |  | /dev/sdf1(1)
  [lv_mirror_rimage_1] | gr03 | iwi-aor--- | 1.00g | linear |  | /dev/sdg1(1)
  [lv_mirror_rmeta_0] | gr03 | ewi-aor--- | 4.00m | linear |  | /dev/sdf1(0)
  [lv_mirror_rmeta_1] | gr03 | ewi-aor--- | 4.00m | linear |  | /dev/sdg1(0)
```

Сгенерированный отчёт для ВМ **без LVM** (`PASSPORT/inventory_no_lvm.txt`, фрагмент с дисковыми разделами и LVM):
```text
============================================
 ПАСПОРТ СИСТЕМЫ  (формат v4)
 Дата: Вт 15 дек 2026 00:16:01 MSK
 Запустил: shv3ps
============================================
...
=== Диски ===
Устройство | Объём | Сектор (Б) | Секторов | Модель
/dev/sda | 20G | 512 | 41943040 | VBOX HARDDISK

=== Разделы ===
Раздел | Диск | Размер | Таблица разделов | PARTUUID
/dev/sda1 | /dev/sda | 19G | dos | c7f8f2fa-01
/dev/sda2 | /dev/sda | 1K | dos | c7f8f2fa-02
/dev/sda5 | /dev/sda | 1022M | dos | c7f8f2fa-05

=== Файловые системы ===
Устройство | Тип | UUID | Метка | Размер | Занято | Исп.%
/dev/sda1 | ext4 | 2e0a8168-418d-4abb-97c4-616b859afb38 | — | 19G | 12G | 67%
/dev/sda2 | — | — | — | 1K | — | —
/dev/sda5 | swap | 7e317427-4188-4f2c-8b3c-30536cd6eb39 | — | 1022M | — | —

=== Точки монтирования ===
Смонтированные дисковые ФС:
Источник | Точка монтирования | Тип | Опции
/dev/sda1 | / | ext4 | rw,relatime,errors=remount-ro

Сверка с /etc/fstab:
  [смонтировано]    / (ext4) <- UUID=2e0a8168-418d-4abb-97c4-616b859afb38
  [НЕ СМОНТИРОВАНО] /media/cdrom0 (udf,iso9660) <- /dev/sr0
Несмонтированных записей в /etc/fstab: 1

=== LVM ===
LVM не используется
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
```

---

## Вопросы и задания

**1. Что такое inode? Какие поля он содержит в ext4?**  

`inode` (индексный дескриптор) — это структура в файловой системе, в которой хранится вся служебная информация о файле (кроме его имени — имя хранится в каталоге и ссылается на номер `inode`).  
В `ext4` в `inode` хранятся: тип файла и права доступа, владелец (UID) и группа (GID), размер файла, количество жёстких ссылок, число занятых блоков, временные метки (время последнего доступа `atime`, изменения данных `mtime`, изменения метаданных `ctime` и создания `crtime`), флаги, расширенные атрибуты (ACL/xattr) и дерево экстентов — адреса блоков диска, где лежат сами данные файла.

**2. В Части 2 вы определили число блоков. Что такое блок в этом случае и чем он отличается от сектора диска?**  

Сектор — это минимальный кусок данных, с которым работает сам диск на низком уровне (в нашей ВМ это `512` байт). Блок — это минимальный кусок места, которым распоряжается уже файловая система (`ext4` использует блоки по `4096` байт, то есть 1 блок равен 8 секторам). Даже совсем маленький файл займёт на диске минимум один блок, зато работать с блоками по 4 КБ файловой системе быстрее и проще, чем отслеживать каждый отдельный сектор.

**3. Как вы увеличили раздел в Части 3? Какие команды использовали? В чём состояла суть выполненных действий и почему порядок действий важен?**  

Сначала размонтировали ФС (`umount /mnt/disk1`), затем в `fdisk /dev/sdb` удалили старую запись о разделе (`d`) и сразу создали новую (`n`) с тем же начальным сектором `2048`, но уже до конца диска (`4192255`), отказавшись от удаления сигнатуры `ext4` (`N`), и сохранили таблицу (`w`). После этого проверили ФС командой `e2fsck -f /dev/sdb1`, расширили её на весь новый размер командой `resize2fs /dev/sdb1` и смонтировали обратно (`mount /dev/sdb1 /mnt/disk1`).  
Суть в том, что `fdisk` не трогает сами файлы на диске — он просто меняет границы раздела в таблице GPT, оставляя начало ФС на том же месте. Порядок действий важен: пока не увеличен сам раздел, `resize2fs` просто не увидит свободного места; проверка `e2fsck -f` нужна, чтобы не сломать ФС при расширении; а если указать другой начальный сектор, система не найдёт суперблок и данные пропадут.

**4. Почему лучше указывать в `fstab` UUID или имя LVM-тома, а не `/dev/sdX`? Для чего нужна опция `nofail`?**  

Имена вроде `/dev/sdb` или `/dev/sdc` ядро раздаёт по порядку при загрузке. Если добавить, убрать или переставить диск (как у нас случилось в Части 6 после удаления `d6`), буквы дисков сдвигаются, и система может смонтировать не тот диск или вообще не загрузиться. `UUID` записан внутри самой ФС, а имена томов LVM (`/dev/mapper/...`) собираются по метаданным на дисках, поэтому они не меняются при перестановке дисков.  
Опция `nofail` нужна для того, чтобы при отсутствии или поломке диска система всё равно спокойно загрузилась, а не зависла в аварийном режиме.

**5. Чем различаются линейный, чередующийся и зеркальный тома? Для каждого укажите, что произойдёт при отказе одного диска.**  

- **Линейный (`linear`):** диски как бы склеиваются друг за другом — сначала заполняется первый, потом второй. Объём складывается. Если сломается один диск, часть данных пропадёт, и вся файловая система выйдет из строя.
- **Чередующийся (`striped`, аналог RAID 0):** данные режутся на небольшие полосы и пишутся по очереди на оба диска. Объём складывается, а скорость работы выше. Если сломается один диск — пропадут вообще все данные, потому что файлы «размазаны» по обоим дискам.
- **Зеркальный (`raid1`):** данные записываются одновременно в двух копиях на разные диски. Доступный объём равен одному диску. Если сломается один диск — данные не пострадают, том можно поднять в аварийном режиме (`degraded`) и потом восстановить зеркало на новом диске.

**6. Предположим, вы хотите расширить том `lv_stripe` из Части 4 ещё одним диском с единственным разделом. Получится ли это? Почему нет и что для этого нужно?**  

Нет, не получится. При создании `lv_stripe` мы указали 2 полосы (`-i 2`), поэтому LVM должен раскладывать каждую новую порцию данных одновременно на два разных диска. Одного нового диска для этого недостаточно. Чтобы штатно расширить такой том, нужно добавить в группу `gr02` сразу **два** новых диска (по числу полос), сделать из них PV, добавить их через `vgextend` и только потом выполнить `lvextend -r`.

**7. Почему при расширении тома в Части 4 не потребовалось размонтировать ФС, а при изменении раздела в Части 3 потребовалось (для безопасной работы)?**  

В Части 3 мы меняли таблицу разделов GPT через `fdisk` — пока раздел смонтирован и используется, ядро не даёт безопасно перечитать его новые границы. В Части 4 этим занимается слой LVM (через Device Mapper в ядре): он увеличивает размер виртуального тома прямо «на лету» без правки GPT, а `ext4` умеет расширяться прямо во время работы (ключ `-r` в `lvextend` сам вызывает `resize2fs`).

**8. Вы создали снапшот в 1 ГБ для тома большего объёма, и его хватило. Почему? Что произойдёт, если снапшот заполнится?**  

Снапшот не копирует весь том целиком — он работает по принципу *copy-on-write* (копирование при записи). Пока на основном томе ничего не меняется, снапшот почти пустой (у нас `Data%` был всего `0,01%`). Место в нём тратится только тогда, когда на оригинале меняются или перезаписываются старые блоки — перед этим их прежняя версия сохраняется в снапшот.  
Если снапшот заполнится на 100%, он станет недействительным (`Invalid`) и отключится — сделать резервную копию с него уже не получится, но сам исходный том продолжит нормально работать, данные на нём не пострадают.

**9. Отличались ли файлы в снапшоте и в оригинале в Части 6? Почему?**  

Да, отличались: в снапшоте `/mnt/snap/live.txt` было 13 строк, а в оригинале `/mnt/vol1/live.txt` — 29 строк (добавилось ещё 16). Снапшот «заморозил» файл ровно в тот момент, когда мы выполнили `lvcreate -s`, а цикл во второй консоли продолжал дописывать новые строки в оригинал, не затрагивая сохранённую версию в снапшоте.

**10. Почему зеркало (`raid1`) не заменяет резервное копирование?**  

Зеркало спасает только от физической поломки одного диска. Если случайно удалить нужные файлы (`rm -rf`), испортить их программой или поймать шифровальщик, эти изменения тут же скопируются и на второй диск зеркала. Для защиты от таких случаев нужны именно отдельные резервные копии.

**11. Как ваш скрипт определяет, что в системе нет LVM? Как он поведёт себя без прав `root`?**  

Сначала скрипт через `command -v` проверяет, установлены ли утилиты `pvs`, `vgs` и `lvs`. Если их нет — сразу пишет `LVM не используется`. Если утилиты есть, он проверяет, возвращают ли они хоть какие-то данные (`--noheadings`); если везде пусто — тоже пишет `LVM не используется` без ошибок.  
Без прав `root` (и если пользователь не состоит в группе `sudo`) функция `check_privileges` вызывает `die`, печатает сообщение об ошибке в `stderr` и сразу завершает скрипт с кодом `1`, ничего не создавая.

**12. Чем LVM отличается от программного RAID `mdadm`? В каких случаях вы выберете каждый из них?**  

- `mdadm` — это чисто программный RAID на уровне дисков/разделов: он хорошо собирает массивы (RAID 0/1/5/6/10), умеет работать с загрузочным `/boot` и удобно мониторится, но не умеет гибко делить место на логические тома и делать снапшоты.
- `LVM` — это менеджер логических томов: его главный плюс в гибкости (общие пулы места VG, расширение томов на лету, снапшоты, разные типы томов внутри одной группы).  
Если нужен просто надёжный массив (особенно под загрузку системы `/boot`), лучше выбрать `mdadm`; если нужна удобная нарезка томов и снапшоты — `LVM`. А чаще всего на серверах их используют вместе: снизу собирают RAID через `mdadm`, а сверху разворачивают `LVM`.
