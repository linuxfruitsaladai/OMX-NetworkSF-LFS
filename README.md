<p align="center"><img src="preview.png" alt="Network SF — a Wi-Fi pineapple trades packets with a wired watermelon" width="100%"></p>

<h1 align="center">🍍 Network SF for Omarchy</h1>
<p align="center"><b>Who ate the bandwidth?</b><br>
One bar widget for Wi-Fi, wired links, hotspots and the apps using them.<br>
<sub>Part of the <a href="https://github.com/linuxfruitsaladai/OMX-Base-theme">Linux Fruit Salad</a> family · Quattro · MIT · <code>lfs.network</code></sub></p>

## Follow the crumbs

Press **Super + Ctrl + N**. The five-minute graph shows traffic across all links. Below it you can check wired and hotspot status, inspect the current connection, change DNS and join Wi-Fi. The panel follows your Omarchy theme.

| Where to look | Shortcut | What you can do |
| --- | --- | --- |
| Overview | Alt + 1 from details | Return to the dashboard |
| Wired | Alt + 2 | Inspect Ethernet and Thunderbolt links, rename profiles and edit IP settings |
| Hotspot | Alt + 3 | Share a connection or configure a supported repeater |
| Traffic | Alt + 4 or right-click the widget | Find chatty apps, inspect destinations and explore the map |

The detail shortcuts start from the overview. For a slow connection, check packet loss before running a speed test. For a suspiciously busy one, start with Traffic.

## Install

Review the code first. Omarchy plugins run inside your shell with your user permissions. Disable standalone versions of the four upstream widgets first to avoid duplicate collectors, shared settings and IPC conflicts.

```sh
omarchy plugin add https://github.com/linuxfruitsaladai/OMX-NetworkSF-LFS --enable
```

This plugin declares itself a replacement for the stock network widget. If you need to position it manually, run `omarchy bar put lfs.network --section right`.

The IPv4 editor requires an active profile used by only one interface. Confirm its UUID and interface before applying changes. If another profile takes over, the helper avoids activating over it. Run `bash tests/ip-target.sh` to test targeting and rollback with simulated connections.

## Dependencies

- Omarchy with Quattro, Quickshell, Hyprland, Qt 6.12 and the standard Omarchy network, DNS and speed-test helpers.
- NetworkManager with nmcli, Bash, Python 3, jq, iproute2 (ip and ss), iw and iputils.
- Optional tools include curl for lookups, wl-clipboard, qrencode, tracepath, Trippy, Tailscale and python-maxminddb with local IP databases for map enrichment.
- Repeater mode needs compatible hardware and create_ap. Optional DNS and blocking helpers require administrative access and may use systemd-resolved and nftables. Review helper scripts before installing them.

## What leaves the fruit bowl?

The traffic service samples connection metadata every two seconds by default. It keeps local history under `~/.local/state/omarchy-netwatch`. It can read Omarchy weather settings to position the map. Fresh installs default to reverse DNS and new-app alerts off. Existing Netwatch and Network Plus preferences are reused, including previously enabled monitoring.

Opening the panel can send latency probes. Public IP lookup, speed tests, traceroute, database updates and vulnerability feeds contact external services. Optional AI analysis may send connection or package information to the backend you select. Review the report and provider before using it. Continuous quality monitoring is optional.

## Remove

Uninstall any privileged helpers you enabled from their settings first. Stop any active hotspot you no longer need.

```sh
omarchy plugin remove lfs.network
```

If the stock widget is missing, run `omarchy plugin enable omarchy.network`. Removal leaves saved connection profiles, DNS changes and shared history in place.

## Four ingredients, one salad

| Upstream | Contribution | License |
| --- | --- | --- |
| [Network Plus](https://github.com/fbnmtz/network-plus) | Connection manager, diagnostics and quality | [MIT](LICENSE) |
| [Netdeck](https://github.com/douglas/netdeck) | Wired links and IP editor | [MIT](wired/LICENSE) |
| [Omarchy Network](https://github.com/Guneshbari/omarchy-network) | Hotspot and repeater controls | [MIT](share/LICENSE) |
| [Netwatch](https://github.com/jvdp11/omarchy-netwatch) | Traffic collector, graphs and map | [MIT](traffic/LICENSE) |

Network SF adds the combined dashboard, shortcuts, routing and shared service. See [source revisions](SOURCES) and [embedded project credits](CREDITS.md). The pixel-art preview was generated for this project.
