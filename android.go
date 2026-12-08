package main

// Added by neonize-android (build.sh); not part of upstream neonize.

import (
	"go.mau.fi/whatsmeow/proto/waWa6"
	"go.mau.fi/whatsmeow/store"
	"google.golang.org/protobuf/proto"
)

// applyAndroidPayload makes the client log in as an Android phone, the same way
// watgbridge's `client_mode: android` does, so WhatsApp delivers view-once media
// to it. Used when the Python side asks for DeviceProps.ANDROID_PHONE.
func applyAndroidPayload() {
	ua := store.BaseClientPayload.UserAgent
	ua.Platform = waWa6.ClientPayload_UserAgent_ANDROID.Enum()
	ua.Device = proto.String("SM-G900F")
	ua.Manufacturer = proto.String("Samsung")
	ua.OsVersion = proto.String("14")
	v := store.GetWAVersion()
	ua.AppVersion = &waWa6.ClientPayload_UserAgent_AppVersion{
		Primary:   proto.Uint32(uint32(v[0])),
		Secondary: proto.Uint32(uint32(v[1])),
		Tertiary:  proto.Uint32(uint32(v[2])),
	}
	store.BaseClientPayload.WebInfo = nil // only for web clients
}
