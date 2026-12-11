#!/bin/sh
# Builds neonize's Go library (goneonize) with Android client mode added, for Linux and
# Windows (amd64). Needs Docker.   sh build.sh
# Output: dist/<library>.gz and the SHA-256 of each unpacked library.
set -eu
NEONIZE_VERSION=0.12.4
# whatsmeow (WhatsApp's protocol, the part that ages) at a newer commit than the one
# neonize was released with; empty keeps neonize's own. A full commit hash of
# github.com/tulir/whatsmeow.
WHATSMEOW=c9d56b97bb4c442a549805dc8421e097ad3f72f5
GO_IMAGE=golang:1.26-bookworm
here=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$here/dist"
MSYS_NO_PATHCONV=1 docker run --rm -v "$here:/out" "$GO_IMAGE" sh -euc "
  apt-get update -qq && apt-get install -y -qq gcc-mingw-w64-x86-64 >/dev/null
  git clone -q --depth 1 --branch $NEONIZE_VERSION https://github.com/krypton-byte/neonize.git /n
  cd /n/goneonize
  cp /out/android.go .
  # after the device props are merged in, switch the login payload to Android
  line='	proto.Merge(store.DeviceProps, &deviceProps)'
  test \"\$(grep -cxF \"\$line\" main.go)\" = 1
  sed -i 's|^\tproto.Merge(store.DeviceProps, &deviceProps)\$|&\n\tif deviceProps.GetPlatformType() == waCompanionReg.DeviceProps_ANDROID_PHONE {\n\t\tapplyAndroidPayload()\n\t}|' main.go
  grep -n -A3 'proto.Merge(store.DeviceProps' main.go
  if [ -n '$WHATSMEOW' ]; then
    go get go.mau.fi/whatsmeow@$WHATSMEOW
    go mod tidy
  fi
  go list -m go.mau.fi/whatsmeow
  export CGO_ENABLED=1 GOFLAGS=-trimpath
  GOOS=linux GOARCH=amd64 go build -buildmode=c-shared -ldflags='-s -w' -o /tmp/neonize-linux-amd64.so
  GOOS=windows GOARCH=amd64 CC=x86_64-w64-mingw32-gcc go build -buildmode=c-shared -ldflags='-s -w' -o /tmp/neonize-windows-amd64.dll
  cd /tmp
  for f in neonize-linux-amd64.so neonize-windows-amd64.dll; do
    sha256sum \$f
    gzip -9n -c \$f > /out/dist/\$f.gz
  done
  objdump -T neonize-linux-amd64.so | grep -o 'GLIBC_[0-9.]*' | sort -uV | tail -1
"
ls -l "$here"/dist/*.gz
