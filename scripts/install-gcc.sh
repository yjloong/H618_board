#!/usr/bin/env bash

# from https://gitlab.arm.com/infra-solutions/reference-design/scripts/container-scripts/-/blob/main/common/install-gcc.sh?ref_type=heads


# Copyright (c) 2023-2024, ARM Limited and Contributors. All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are met:
#
# Redistributions of source code must retain the above copyright notice, this
# list of conditions and the following disclaimer.
#
# Redistributions in binary form must reproduce the above copyright notice,
# this list of conditions and the following disclaimer in the documentation
# and/or other materials provided with the distribution.
#
# Neither the name of ARM nor the names of its contributors may be used
# to endorse or promote products derived from this software without specific
# prior written permission.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
# AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
# IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
# ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE
# LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
# CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
# SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
# INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
# CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
# ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
# POSSIBILITY OF SUCH DAMAGE.

set -e

function usage(){
    cat <<EOF
PATH : Absolute path of tools folder
VERSION : Specify GCC version to install
VARIANT : Variant of the toolchain

Examples:
${BASH_SOURCE[0]} /opt 13.2.rel1 arm-none-eabi
${BASH_SOURCE[0]} /opt 13.2.rel1 aarch64-none-elf

EOF
}

if [[ ! ${#} -eq 3 ]]; then
    usage
    exit 1
fi

TOOLS_PATH="${1}"
version="${2}"
variant="${3}"
hostarch=$(uname -m)

tmp_path="/tmp/gcc"

toolchain="arm-gnu-toolchain-${version}-${hostarch}-${variant}"
archive_url="https://developer.arm.com/-/media/Files/downloads/gnu/${version}/binrel/${toolchain}.tar.xz"
install_path=${TOOLS_PATH}/gcc/${toolchain}

# Clean if any residual working folder exists
[[ -d ${tmp_path} ]] && rm -rf ${tmp_path}
mkdir -p ${tmp_path}

# Create target folder
mkdir -p ${install_path}

# Download
echo "Downloading ${toolchain}"
pushd ${tmp_path} > /dev/null
wget -nv ${archive_url}
curl -sSL "${archive_url}.sha256asc" | sha256sum -c
popd > /dev/null

# Extract
echo "Extracting ${toolchain} to ${install_path}"
tar -xf ${tmp_path}/${toolchain}.tar.xz -C ${install_path} --strip-components=1

# Clean up
rm -rf ${tmp_path}
