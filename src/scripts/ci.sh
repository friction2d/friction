#!/bin/bash
#
# Friction - https://friction.graphics
#
# Copyright (c) Ole-André Rodlie and contributors
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, version 3.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#

# Friction CI (Ubuntu)

set -e -x

CI=${CI:-0}
APT=${APT:-0}
APT_FFMPEG=${APT_FFMPEG:-1}
PC=${PC:-""}

if [ "${APT}" = 1 ]; then
    FFMPEG_PKGS=""
    if [ "${APT_FFMPEG}" = 1 ]; then
        FFMPEG_PKGS="libavcodec-dev libavformat-dev libavutil-dev libswresample-dev libswscale-dev"
    fi

    sudo apt update -y
    sudo apt install -y \
        curl \
        git \
        clang \
        build-essential \
        cmake \
        python3 \
        ninja-build \
        pkg-config \
        nasm \
        libfontconfig1-dev \
        libfreetype-dev \
        ${FFMPEG_PKGS} \
        libqscintilla2-qt5-dev \
        libqt5opengl5-dev \
        libqt5svg5-dev \
        libunwind-dev \
        qtbase5-dev-tools \
        qtbase5-dev \
        qtdeclarative5-dev-tools \
        qtdeclarative5-dev \
        qtmultimedia5-dev \
        qttools5-dev-tools \
        libexpat1-dev \
        libjpeg-turbo8-dev \
        libpng-dev \
        libwebp-dev \
        zlib1g-dev \
        libicu-dev \
        libharfbuzz-dev \
        libgl1-mesa-dev \
        libegl1-mesa-dev \
        libgles2-mesa-dev
fi

if [ "${CI}" = 1 ]; then
    git submodule update --init --recursive
fi

CMAKE_EXTRA_ARGS=""
if [ "${PC}" != "" ]; then
    export PKG_CONFIG_PATH="${PC}:${PKG_CONFIG_PATH}"
    FFMPEG_PREFIX="$(dirname "$(dirname "${PC}")")"
    export LD_LIBRARY_PATH="${FFMPEG_PREFIX}/lib:${LD_LIBRARY_PATH}"
    CMAKE_EXTRA_ARGS="-DCMAKE_PREFIX_PATH=${FFMPEG_PREFIX}"
fi

CWD=$(pwd)
MKJOBS=${MKJOBS:-4}
COMMIT=$(git rev-parse --short=8 HEAD)
BRANCH=$(git rev-parse --abbrev-ref HEAD)

if [ "${BRANCH}" = "main" ]; then
    BRANCH=""
fi

cd "${CWD}"
rm -rf build-ci || true
mkdir build-ci
cd build-ci

cmake -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DCMAKE_CXX_COMPILER=clang++ \
    -DCMAKE_C_COMPILER=clang \
    -DGIT_COMMIT=${COMMIT} \
    -DGIT_BRANCH=${BRANCH} \
    ${CMAKE_EXTRA_ARGS} \
    ..
cmake --build . -j "${MKJOBS}"
#cpack -G DEB
