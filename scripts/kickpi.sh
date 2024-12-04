#!/bin/sh

# 定义标志文件路径
FLAG_FILE="/var/kickpi_flag"

# 检查标志文件是否存在
if [ ! -f "$FLAG_FILE" ]; then
    # 执行命令
    echo "kickpi" | sudo -S systemctl enable kickpi.service
    echo "kickpi" | sudo -S sudo touch "$FLAG_FILE"
    echo "kickpi" | sudo -S sudo systemctl start kickpi.service
fi


