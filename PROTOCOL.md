# Wi-Fi otoscope protocol

Reverse-engineered from the traffic between the AIR-Look app and a Xylla otoscope (`Enjoy-866`, SoC TX816).

The camera is an open Wi-Fi access point named `Enjoy-xxxxxx`. Its address is `192.168.0.10`, and it gives
`192.168.0.100` to the client. Everything goes through **UDP**: port **8032** for video and port **50000** for control.
No TCP port is open.

## Video (UDP 8032)

### Commands, from the client

Commands are 24 bytes long, padded with zeros.

| First bytes | Meaning |
|---|---|
| `99 99 01` | Start the stream, then keep it alive: repeated about every 0.6 s |
| `99 99 02` | Stop the stream |

### Frames, from the camera

Frames are 640×480 JPEG pictures, at 15 to 30 fps. Each one is split into datagrams of up to 1460 bytes:
a **24-byte header, then a fragment of the JPEG**. Integers are little-endian.

| Bytes | Meaning |
|---|---|
| 0 | Always `66` |
| 1 | `01` first fragment, `03` middle, `02` last |
| 2 | Always `01` |
| 3 | Frame number, on 8 bits |
| 4–5 | Size of the whole frame, padding included |
| 12–13 | Index of the fragment in the frame, from 0 |
| 14–15 | Length of the fragment, `9C 05` (1436) when full |
| 16–23 | Unknown, changes between frames |

To rebuild a frame, join its fragments in order, then remove the zeros that follow the end of the JPEG (`FF D9`).
Drop the frame if a fragment is missing.

## Control (UDP 50000)

Requests are 24 bytes long: `99 99`, the command, `10`, a 16-bit little-endian sequence number, then zeros.
Replies start with the same 6 bytes.

| Command | Reply |
|---|---|
| `17` | Status, 88 bytes, described below |
| `60` | JSON from byte 24: model, firmware, SSID, Wi-Fi channel, `rotate_angle`, MAC address… |

### Status

| Bytes | Meaning |
|---|---|
| 8–9 | Battery voltage in mV, little-endian: `5A 10` is 4186 mV |
| 16 | Battery level in percent: `64` is 100 % |
| 10–12, 18, 24, 27 | Unknown, maybe the charging state |

The status was only captured with a full battery (100 % at about 4.19 V), so the meaning of byte 16
remains to be confirmed at lower levels.
