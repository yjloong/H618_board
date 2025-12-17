#!/bin/bash
export CCACHE_BASEDIR=/home/ub22ss/aw-image-build/source/u-boot/v2018.07-h618
export DEBIAN_FRONTEND=noninteractive
export LC_ALL=en_US.UTF-8
export initialize_extension_manager_counter=1
export BOARDDTS=kickpi-k2b
export CCACHE_DIR=/home/ub22ss/aw-image-build/build/ccache
export PATH=/usr/lib/ccache:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/snap/bin
export DEBUG_EXTENSION_CALLS=no
export LOG_ENABLE_EXTENSION=yes
export TOP_DIR=/home/ub22ss/aw-image-build

UBOOT=v2018.07
UBOOT_BRANCH=branch:v2018.07
UBOOT_DIR=/home/ub22ss/aw-image-build/source/u-boot/v2018.07-h618
UBOOT_COMPILER=/home/ub22ss/aw-image-build/toolchains/gcc-linaro-7.4.1-2019.02-x86_64_arm-linux-gnueabi/bin/arm-linux-gnueabi-
UBOOT_MAKE_ARGS=
UBOOT_TARGET_FILES='boot0_sdcard.fex boot_package.fex'
LOADER_SIZE=20
INITRD_ARCH=arm
install_chromium=yes
QEMU_BINARY=qemu-aarch64-static
KERNEL_IMAGE_TYPE=Image

#make -j15 lubancat_a1_defconfig
#intercept-build-14 
make -j15 'CROSS_COMPILE=ccache /home/ub22ss/aw-image-build/toolchains/gcc-linaro-7.4.1-2019.02-x86_64_arm-linux-gnueabi/bin/arm-linux-gnueabi-' $@

