---
layout: post
title: Homerow Mods with kanata
summary: "TODO: one-line summary (e.g. moving my MacBook homerow mods from KMonad to kanata)"
date: 2026-11-22 16:43
category: tools
tags: [osx, kanata, keyboard]
published: false
---

Three years ago I wrote about [setting up homerow mods with
KMonad][kmonad-post] for the integrated keyboard of my MacBook.  I did that for completeness, as my external keyboard had homerow mods natively.  Thanks to homerow mods I could successfully use many IDE shortcuts and a couple tiling window managers.  Although the age of the IDE is fading away, the other use cases keep strong and it's time to undust my setup as KMonad has fallen behind Karabiner.

[Kanata][kanata] is a cross-platform keyboard remapper with some interesting features for homerow mods and it also uses S-expressions for its configuration file.

## What changes compared with KMonad

- No build step: there is a Homebrew formula and prebuilt arm64 binaries
  instead of Stack and a patched fork.
- Same Karabiner virtual keyboard driver underneath, but kanata is picky about
  its version (see step 1).
- Config is similar in shape (`defsrc`, `deflayer`, `defalias`) but the
  tap-hold actions and some key names differ.
- TODO: how the typing feel compares (misfires, rolls, timeouts).

<details markdown="1">
<summary><strong>Coming from the KMonad setup of the previous post?</strong>
Expand for the migration steps.</summary>

Only one remapper can own the keyboard, and kanata needs a different driver
version than the one you probably have, so do this before the setup procedure:

1. Stop KMonad and keep it from starting at boot. I moved the launch config
   away rather than deleting it, in case I wanted to go back:
   ```shell
   sudo launchctl bootout system/local.kmonad
   sudo mv /Library/LaunchDaemons/local.kmonad.plist ~/.kmonad/local.kmonad.plist.disabled
   ```
2. Check which Karabiner driver you have:
   ```shell
   pkgutil --pkg-info org.pqrs.Karabiner-DriverKit-VirtualHIDDevice
   ```
   If it came bundled with Karabiner-Elements it will not be `6.2.0`: no
   Karabiner-Elements release ships exactly that version (15.7.0 bundles
   6.5.0 and 16.3.0 bundles 8.5.0). I had no Karabiner-Elements rules of my
   own, so I uninstalled it and continued with the standalone driver in
   step 1 below:
   ```shell
   brew uninstall --cask karabiner-elements
   ```
3. Port your `~/.kmonad.kbd`. The file in step 5 is the configuration of the
   previous post translated to kanata, and these were the changes needed:

   | KMonad | kanata |
   |---|---|
   | `input (iokit-name "...")` in `defcfg` | `macos-dev-names-include ("...")` |
   | `fallthrough true` | `process-unmapped-keys yes` |
   | `(tap-hold-next-release 200 a lmet)` | `(tap-hold-release 200 200 a lmet)` |
   | `(multi-tap 300 lctl caps)` | `(tap-dance 300 (lctl caps))` (valid, but I left Caps Lock unmapped in the end) |
   | `(around (layer-toggle function) fn)` | `(multi fn (layer-while-held function))` |
   | `lp` (Launchpad key) | `lpad` |

   `kanata --check --cfg <file>` validates the result without touching the
   keyboard.
4. Once you are happy with kanata, remove the leftovers: the `kmonad` binary
   (`~/.local/bin/kmonad` in my case), `~/.kmonad.kbd`, the disabled launch
   config, the KMonad entries under Settings > Privacy & Security > Input
   Monitoring, and Stack if you only installed it for this
   (`brew uninstall haskell-stack`).

</details>

## Setup procedure

1. Install the [Karabiner driver][driver]. Kanata relies on the same DriverKit
   virtual keyboard as KMonad but the versions must match: kanata 1.12.0
   supports driver `v6.2.0` (kanata 1.13.0 will move to `v8.0.0`, check the
   [release notes][kanata-releases] of the version you install). With the
   8.5.0 driver bundled with Karabiner-Elements 16.3.0, kanata printed
   `connect_failed asio.system:2` in a loop and never grabbed the keyboard.
   So I installed the standalone package, without Karabiner-Elements:
   ```shell
   cd ~/Downloads
   curl -LO https://github.com/pqrs-org/Karabiner-DriverKit-VirtualHIDDevice/releases/download/v6.2.0/Karabiner-DriverKit-VirtualHIDDevice-6.2.0.pkg
   sudo installer -pkg Karabiner-DriverKit-VirtualHIDDevice-6.2.0.pkg -target /
   ```
2. Activate the driver:
   ```shell
   sudo /Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager forceActivate
   ```
   Then enable `org.pqrs.Karabiner-DriverKit-VirtualHIDDevice` under Settings >
   General > Login Items & Extensions > Driver Extensions.
   A reboot might be needed at this point.
3. Start the driver daemon. Karabiner-Elements used to do this for us; with
   the standalone package nothing does. For a first test, leave it running in
   a terminal tab (step 8 makes it permanent):
   ```shell
   sudo "/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon"
   ```
4. Install kanata. No compiler needed this time:
   ```shell
   brew install kanata
   ```
   Alternatively, download `macos-binaries-arm64.zip` from the
   [releases page][kanata-releases] or run `cargo install kanata`. The
   Homebrew build has the `cmd` action compiled out, which I do not use.
5. Create a configuration file at `~/.config/kanata/kanata.kbd`. This is my
   KMonad configuration ported to kanata. See the
   [configuration guide][kanata-config] for the details and validate yours
   with `kanata --check --cfg ~/.config/kanata/kanata.kbd`.
   ```
   ;; Homerow mods for the MacBook internal keyboard.
   ;; Ported from ~/.kmonad.kbd. Validate with: kanata --check --cfg <this file>

   (defcfg
     ;; Limit kanata to the integrated keyboard
     macos-dev-names-include ("Apple Internal Keyboard / Trackpad")

     ;; Let keys that are not in defsrc pass through
     process-unmapped-keys yes

     ;; While typing fast, homerow keys are plain letters: a tap-hold key pressed
     ;; less than this many ms after another key resolves as tap right away
     tap-hold-require-prior-idle 150
   )

   ;; lmet -> left cmd
   ;; lalt -> left option
   ;; fn   -> fn

   (defsrc
     esc  f1   f2   f3   f4   f5   f6   f7   f8   f9   f10  f11  f12
     grv  1    2    3    4    5    6    7    8    9    0    -    =    bspc
     tab  q    w    e    r    t    y    u    i    o    p    [    ]    \
     caps a    s    d    f    g    h    j    k    l    ;    '    ret
     lsft z    x    c    v    b    n    m    ,    .    /    rsft up
     fn   lctl lalt lmet           spc            rmet ralt left down rght
   )

   (defvar
     tap-time  200
     hold-time 200
   )

   (defalias
     met_a (tap-hold-release $tap-time $hold-time a lmet)
     alt_s (tap-hold-release $tap-time $hold-time s lalt)
     sft_d (tap-hold-release $tap-time $hold-time d lsft)
     ctl_f (tap-hold-release $tap-time $hold-time f lctl)

     ctl_j (tap-hold-release $tap-time $hold-time j rctl)
     sft_k (tap-hold-release $tap-time $hold-time k rsft)
     alt_l (tap-hold-release $tap-time $hold-time l lalt)
     met_; (tap-hold-release $tap-time $hold-time ; rmet)

     fn (multi fn (layer-while-held function))
   )

   (deflayer default
     _       f1      f2      f3      f4      f5      f6      f7      f8      f9      f10     f11     f12
     _       _       _       _       _       _       _       _       _       _       _       _       _    _
     _       _       _       _       _       _       _       _       _       _       _       _       _    _
     _       @met_a  @alt_s  @sft_d  @ctl_f  _       _       @ctl_j  @sft_k  @alt_l  @met_;  _       _
     _       _       _       _       _       _       _       _       _       _       _       _       _
     @fn     _       _       _                       _                       _       _       _       _    _
   )

   ;; Media keys on the function row and vim-like cursor while fn is held
   (deflayer function
     _       brdn    brup    lpad    mctl    bldn    blup    prev    pp      next    mute    vold    volu
     _       _       _       _       _       _       _       _       _       _       _       _       _    _
     _       _       _       _       _       _       _       _       _       _       _       _       _    _
     _       _       _       _       _       _       left    down    up      rght    _       _       _
     _       _       _       _       _       _       _       _       _       _       _       _       _
     _       _       _       _                       _                       _       _       _       _    _
   )
   ```
   Similar config as in the previous post except for `tap-hold-require-prior-idle`
   which prevents the keys from being interpreted as modifiers when typing fast.
6. Test the configuration. Kanata does not start a background process, so
   keep the terminal open:
   ```shell
   sudo kanata --cfg ~/.config/kanata/kanata.kbd
   ```
   The log should reach `Starting kanata proper` without `connect_failed`
   lines. If the keyboard misbehaves, pressing the physical
   `lctl`+`spc`+`esc` keys forces kanata to exit.
7. If everything works as expected, stop both terminal copies and install two
   services. The first one, at
   `/Library/LaunchDaemons/org.pqrs.Karabiner-VirtualHIDDevice-Daemon.plist`,
   keeps the driver daemon of step 3 running (it is the sample shipped in the
   kanata repository):
   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0">
     <dict>
       <key>Label</key>
       <string>org.pqrs.Karabiner-VirtualHIDDevice-Daemon</string>
       <key>ProgramArguments</key>
       <array>
         <string>/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon</string>
       </array>
       <key>UserName</key>
       <string>root</string>
       <key>RunAtLoad</key>
       <true />
       <key>KeepAlive</key>
       <true />
       <key>StandardOutPath</key>
       <string>/var/log/karabiner-vhid-daemon.log</string>
       <key>StandardErrorPath</key>
       <string>/var/log/karabiner-vhid-daemon.log</string>
     </dict>
   </plist>
   ```
   The second one, at `/Library/LaunchDaemons/local.kanata.plist`, runs kanata
   itself (adjust the paths to your username and to wherever kanata was
   installed):
   ```xml
   <?xml version="1.0" encoding="UTF-8"?>
   <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
   <plist version="1.0">
     <dict>
       <key>Label</key>
       <string>local.kanata</string>
       <key>ProgramArguments</key>
       <array>
         <string>/opt/homebrew/opt/kanata/bin/kanata</string>
         <string>--cfg</string>
         <string>/Users/your_username/.config/kanata/kanata.kbd</string>
       </array>
       <key>UserName</key>
       <string>root</string>
       <key>RunAtLoad</key>
       <true />
       <key>KeepAlive</key>
       <dict>
         <key>SuccessfulExit</key>
         <false />
       </dict>
       <key>StandardOutPath</key>
       <string>/var/log/kanata.log</string>
       <key>StandardErrorPath</key>
       <string>/var/log/kanata.log</string>
     </dict>
   </plist>
   ```
   Both files must belong to `root:wheel` with mode `644`. Load them with:
   ```shell
   sudo launchctl bootstrap system /Library/LaunchDaemons/org.pqrs.Karabiner-VirtualHIDDevice-Daemon.plist
   sudo launchctl bootstrap system /Library/LaunchDaemons/local.kanata.plist
   ```
8. Grant kanata two permissions under Settings > Privacy & Security. Running
   it from a terminal in step 6 did not need them (the terminal already had
   them) but the service does, and it asks for them one at a time. Until both
   were granted `/var/log/kanata.log` kept repeating
   `kanata needs macOS Input Monitoring permission` first and
   `kanata needs macOS Accessibility permission` afterwards:
   - Input Monitoring: enable `kanata`.
   - Accessibility: enable `kanata`. In macOS 27 this section is called
     "Device Control and Data Access". If you cannot find it, this opens it
     directly:
     ```shell
     open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
     ```

   The service retries every 10 seconds, so there is no need to restart it:
   once the second permission is granted the log shows
   `Starting kanata proper`. macOS ties these permissions to the path of the
   binary, which for Homebrew includes the version number
   (`/opt/homebrew/Cellar/kanata/1.12.0/bin/kanata`).
   The downside is that both have to be granted again after a
   `brew upgrade kanata`.
9. Restart kanata after editing the configuration, or stop the services, with
   these commands:
   ```shell
   sudo launchctl kickstart -k system/local.kanata
   sudo launchctl bootout system/local.kanata
   sudo launchctl bootout system/org.pqrs.Karabiner-VirtualHIDDevice-Daemon
   ```
   Both services come back on their own after a reboot.

## Verdict

TODO: after a few weeks of use. Keep kanata or go back to KMonad? What I miss,
what got better, gotchas.

## References
- [Kanata README][kanata] and [configuration guide][kanata-config]
- [Kanata releases][kanata-releases], with the macOS instructions and the
  supported driver version
- [macOS setup walkthrough](https://github.com/jtroo/kanata/issues/1264#issuecomment-2763085239)
  and [discussion](https://github.com/jtroo/kanata/discussions/1537) linked
  from the release notes
- [Precondition post on homerow mods](https://precondition.github.io/home-row-mods)
- [My previous post using KMonad][kmonad-post]

[driver]: https://github.com/pqrs-org/Karabiner-DriverKit-VirtualHIDDevice
[kanata]: https://github.com/jtroo/kanata
[kanata-config]: https://github.com/jtroo/kanata/blob/main/docs/config.adoc
[kanata-releases]: https://github.com/jtroo/kanata/releases
[karabiner]: https://karabiner-elements.pqrs.org/
[kmonad-post]: {% post_url 2023-12-03-homerow-mods %}
