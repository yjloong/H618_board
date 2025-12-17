#!/bin/bash -x
#install_gcc=./scripts/install-gcc.sh

#gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu
#gcc-linaro-7.4.1-2019.02-x86_64_arm-linux-gnueabi
#gcc-arm-9.2-2019.12-x86_64-aarch64-none-linux-gnu

export TOOLS_PATH=toolchain/

mkdir -p ${TOOLS_PATH}

cd ${TOOLS_PATH}
#https://developer.arm.com/-/media/files/downloads/gnu/11.2-2022.02/binrel/gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu.tar.xz?rev=33c6e30e5ac64e6dba8f0431f2c35f1b&revision=33c6e30e-5ac6-4e6d-ba8f-0431f2c35f1b&hash=632C6C0BD43C3E4B59CA8A09A7055D30

#https://developer.arm.com/-/media/Files/downloads/gnu/11.2-2022.02/binrel/gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu.tar.xz

{
    set -e
if [ ! -f gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu.tar.xz ]; then
    wget -O  gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu.tar.xz https://developer.arm.com/-/media/Files/downloads/gnu/11.2-2022.02/binrel/gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu.tar.xz
    tar -xf gcc-arm-11.2-2022.02-x86_64-aarch64-none-linux-gnu.tar.xz
fi
} &


#https://developer.arm.com/-/media/Files/downloads/gnu/11.2-2022.02/binrel/gcc-arm-9.2-2019.12-x86_64-aarch64-none-linux-gnu.tar.xz
{
    set -e
if [ ! -f gcc-arm-9.2-2019.12-x86_64-aarch64-none-linux-gnu.tar.xz ]; then
    wget -O  gcc-arm-9.2-2019.12-x86_64-aarch64-none-linux-gnu.tar.xz https://developer.arm.com/-/media/Files/downloads/gnu/11.2-2022.02/binrel/gcc-arm-9.2-2019.12-x86_64-aarch64-none-linux-gnu.tar.xz
    tar -xf gcc-arm-9.2-2019.12-x86_64-aarch64-none-linux-gnu.tar.xz
fi
} &

{
    set -e
if [ ! -f gcc-linaro-7.4-2019.02.tar.xz ]; then
    wget -O  gcc-linaro-7.4-2019.02.tar.xz https://releases.linaro.org/components/toolchain/binaries/7.4-2019.02/aarch64-linux-gnu/gcc-linaro-7.4.1-2019.0
    tar -xf gcc-linaro-7.4-2019.02.tar.xz
fi
} &

wait
