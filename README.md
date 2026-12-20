# awdl-off

Keep the macOS `awdl0` interface down, from boot, with no app and no resident process.

macOS runs AWDL (Apple Wireless Direct Link) whenever Wi-Fi is up. AWDL is the
peer-to-peer radio behind AirDrop, AirPlay, Handoff and Universal Control, and it
keeps the Wi-Fi chip busy with periodic channel scans and time-slotted
transmissions even when you are not using any of those features. On congested or
latency-sensitive networks this shows up as periodic ping spikes and jitter.

`awdl-off` is a ~20 line shell script plus a launchd job. It flips the `IFF_UP`
flag off the `awdl0` interface and puts it back down every 30 seconds if macOS
brings it up again (Wi-Fi toggle, wake from sleep, network change). No privileged
helper, no menu bar app, no daemon sitting in memory.

## Install

```sh
git clone https://github.com/dev-nagisa/awdl-off.git
cd awdl-off
sudo ./install.sh
```

`install.sh` installs `/usr/local/sbin/awdl-off` and
`/Library/LaunchDaemons/io.github.dev-nagisa.awdl-off.plist`, then bootstraps the
job. The admin prompt comes from `sudo`; nothing else is downloaded.

Verify:

```sh
launchctl print system/io.github.dev-nagisa.awdl-off   # runs / last exit code = 0
/sbin/ifconfig awdl0 | head -1                         # no UP flag
tail /var/log/awdl-off.log                             # one line per state change
```

## Uninstall

```sh
sudo ./uninstall.sh
```

Removes both files, bootouts the job, and brings `awdl0` back up.

## Usage

```sh
sudo /usr/local/sbin/awdl-off           # ensure awdl0 is down (same as the timer)
sudo /usr/local/sbin/awdl-off up        # re-enable AWDL for the next 30 seconds
sudo /usr/local/sbin/awdl-off status    # print interface flags
```

## How it works

The daemon is `ifconfig awdl0 down`, driven by launchd:

- `RunAtLoad` puts the interface down at boot.
- `StartInterval 30` re-runs the script every 30 seconds, so an AWDL revival after
  sleep/wake or a Wi-Fi toggle is closed within half a minute.
- The script only issues the ioctl when the `UP` flag is actually set, so idle
  runs cost nothing and write nothing to the log.

`ifconfig awdl0 down` is equivalent to clearing `IFF_UP` via
`ioctl(SIOCSIFFLAGS)` on the interface, which is all the original 2014 menu bar
app did. There is no private API, no kext, and no system setting involved.

## Trade-offs

While `awdl0` is down, these do not work: AirDrop, AirPlay (sending and
receiving), Handoff/Continuity, Universal Control, and Sidecar. Everything else,
including ordinary Wi-Fi, is unaffected. Run `sudo ./uninstall.sh` when you need
them back and `sudo ./install.sh` afterwards.

## Notes

- Tested on macOS 15.8 and 26.x, Apple silicon. The `IFF_UP` trick is old and
  still works; the watchdog is what the original app lacked.
- `awdl0` may not exist on Macs without Wi-Fi hardware; the script exits quietly
  in that case.
- A macOS upgrade can drop `/Library/LaunchDaemons` entries managed outside
  `SMAppService`; re-run `install.sh` if the job disappears.

## License

MITNC-1.0. See [LICENSE](LICENSE).

Inspired by [WiFriedX](https://github.com/mariociabarra/wifriedx) (MIT,
Copyright (c) 2014 Mario Ciabarra), which solved the same problem with a menu bar
app and a privileged helper. This project shares no code with it and is not
affiliated with it, Apple, or Intelliborn Corporation.
