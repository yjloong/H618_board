#!/bin/bash

# 等待系统完全启动
sleep 10

# 启动计数脚本
BOOT_COUNT_FILE="/var/lib/boot_count"
ENABLED_FILE="/etc/default/boot_counter"

# 检查是否启用统计
if [ ! -f "$ENABLED_FILE" ] || [ "$(cat $ENABLED_FILE | grep -o 'ENABLED=1')" != "ENABLED=1" ]; then
    exit 0
fi

# 读取当前启动次数
if [ -f "$BOOT_COUNT_FILE" ]; then
    BOOT_COUNT=$(cat $BOOT_COUNT_FILE)
else
    BOOT_COUNT=0
fi

# 增加计数
BOOT_COUNT=$((BOOT_COUNT + 1))

# 保存新的计数
echo $BOOT_COUNT > $BOOT_COUNT_FILE
sync

# 打印到串口终端
SERIAL_DEVICE="/dev/ttyAS0"

# 创建醒目的输出
echo -e "\n\n\n" > $SERIAL_DEVICE
echo "========================================" > $SERIAL_DEVICE
echo "        UBUNTU BOOT COUNT NOTICE         " > $SERIAL_DEVICE
echo "========================================" > $SERIAL_DEVICE
echo "                                        " > $SERIAL_DEVICE
echo "            BOOT COUNT: $BOOT_COUNT        " > $SERIAL_DEVICE
echo "                                        " > $SERIAL_DEVICE
echo "        $(date)        " > $SERIAL_DEVICE
echo "========================================" > $SERIAL_DEVICE
echo -e "\n\n" > $SERIAL_DEVICE

# 同时记录到系统日志
logger "Boot count updated: $BOOT_COUNT"

exit 0
