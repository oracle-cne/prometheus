#!/usr/bin/env bash

set -e

mkdir -p bin
version="3.13.6"

GIT_REVISION=$(git rev-parse HEAD)
BUILD_DATE=$(date -u +'%Y-%m-%dT%H:%M:%SZ')
ldflags="
        -X main.version=v${version}
        -X github.com/prometheus/common/version.Version=${version}
        -X github.com/prometheus/common/version.Revision=${GIT_REVISION}
        -X github.com/prometheus/common/version.Branch=HEAD
        -X github.com/prometheus/common/version.BuildUser=${USER}@${HOST}
        -X github.com/prometheus/common/version.BuildDate=${BUILD_DATE}"

yq -i '.build.flags = "-trimpath=false"' .promu.yml
yq -i '.build.ldflags += "-X main.version=v${version}"' .promu.yml

echo "npm version"
npm version
echo "node --version"
node --version
echo "pnpm --version"
pnpm --version
go version

echo "make assets-compress"
make assets-compress

echo "promtool build"
promtool build
