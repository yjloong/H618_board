#!/bin/bash
#cp -v arch/arm64/configs/linux_h618_defconfig .config
export CCACHE_BASEDIR=/home/ub22ss/aw-image-build/source/kernel/linux-5.4-h618
#make -j15 ARCH=arm64 'CROSS_COMPILE=ccache /home/ub22ss/aw-image-build/toolchains/gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu/bin/aarch64-none-linux-gnu-' Image modules dtbs
make -j15 ARCH=arm64 'CROSS_COMPILE=ccache /home/ub22ss/aw-image-build/toolchains/gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu/bin/aarch64-none-linux-gnu-' $@