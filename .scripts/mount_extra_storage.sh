#!/bin/bash


sudo cryptsetup luksOpen /dev/mmcblk0p1 extra_storage --key-file ~/.local/etc/.luks_keys/.extra_storage.key

sudo vgchange -ay vg_storage

sudo mount /dev/vg_storage/lv_data /mnt/data
sudo mount /dev/vg_storage/lv_bkup /mnt/backup

sudo chown -R $USER:$USER /mnt/data
sudo chown -R $USER:$USER /mnt/backup
sudo chmod -R u+rwX /mnt/data
sudo chmod -R u+rwX /mnt/backup

echo "External storage was mounted"

