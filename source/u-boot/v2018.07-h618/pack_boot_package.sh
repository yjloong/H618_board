#!/bin/bash -ex

rm -rf fes1.fex monitor.fex optee.fex sunxi.fex boot_package.cfg 'u-boot-*-merged.bin' sys_config.bin p1.dtbo boot_package.fex sys_config.fex fes1.fex
cp -v /home/ub22ss/aw-image-build/external/packages/pack-uboot/sun50iw9/bin/boot0_sdcard.fex ./boot0_sdcard.fex

cp -v u-boot.bin u-boot.fex
cp -v /home/ub22ss/aw-image-build/external/packages/pack-uboot/sun50iw9/bin/bl31.bin ./monitor.fex
cp -v /home/ub22ss/aw-image-build/external/packages/pack-uboot/sun50iw9/bin/p1.dtbo ./p1.dtbo
cp -v /home/ub22ss/aw-image-build/external/packages/pack-uboot/sun50iw9/bin/optee_sun50iw9p1.bin ./optee.fex
#cp -v /home/ub22ss/aw-image-build/source/kernel/linux-5.4-h618/arch/arm64/boot/dts/sunxi/sun50iw9-kickpi-k2b.dtb sunxi.fex
dtc -I dts -O dtb -o sunxi.fex lubancat.dts

cp -v /home/ub22ss/aw-image-build/external/packages/pack-uboot/sun50iw9/bin/boot_package.cfg ./boot_package.cfg
cp -v /home/ub22ss/aw-image-build/external/packages/pack-uboot/sun50iw9/bin/sys_config/sys_config_lubancat-a1.fex ./sys_config.fex

cp -v /home/ub22ss/aw-image-build/external/packages/pack-uboot/sun50iw9/bin/fes1_sun50iw9p1.bin ./fes1.fex

/home/ub22ss/aw-image-build/external/packages/pack-uboot/sun50iw9/tools/dragonsecboot -pack boot_package.cfg