# neonize-android

[neonize](https://github.com/krypton-byte/neonize)'s Go library (goneonize) with an
**Android client mode** added, so a whatsmeow-based bridge can link as an Android phone,
the way [watgbridge](https://github.com/akshettrj/watgbridge)'s `client_mode: android`
does. WhatsApp keeps **view-once** media from web and desktop linked devices; it sends it to
this one.

The change is small: [`android.go`](android.go), plus three lines in `goneonize/main.go`
that call it when the Python side asks for `DeviceProps.ANDROID_PHONE`. Nothing else
differs from neonize. See [NOTICE](NOTICE).

## Use

Builds are attached to the [releases](../../releases). Each one is for one neonize version
(`0.12.4-android1` → `neonize==0.12.4`).

1. Download `neonize-<os>-amd64.<so|dll>.gz` for your machine and unpack it.
2. Check it against [`SHA256SUMS`](SHA256SUMS).
3. Put it in neonize's package folder under that name (it replaces neonize's own copy),
   **before** neonize is imported.
4. Ask for an Android device:

```python
from neonize.proto.waCompanionReg.WAWebProtobufsCompanionReg_pb2 import DeviceProps

props = DeviceProps(os="Android", platformType=DeviceProps.ANDROID_PHONE,
                    requireFullSync=False,
                    version=DeviceProps.AppVersion(primary=2, secondary=23, tertiary=9))
client = NewAClient("whatsapp.sqlite3", props=props)
```

Link again after switching an existing session between web and Android.

## Build

```sh
sh build.sh   # needs Docker: builds Linux and Windows amd64 into dist/, prints SHA-256s
```

The Linux build needs glibc 2.34 or newer (Debian 12+, Ubuntu 22.04+, Heroku-22/24).

## Notes

- Not affiliated with WhatsApp, neonize or watgbridge. Linking a client this way is
  unofficial; WhatsApp may restrict accounts that do.
- Licensed under Apache-2.0, like neonize.
