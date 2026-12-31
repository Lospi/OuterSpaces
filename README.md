
<div align="center">
  <img
    src="OS-Logo.webp"
    alt="Outer Spaces"
  >
  <h1>
    Outer Spaces
  </h1>
  <p>
   A macOS menu bar app to change your current space according to your focus change.
  </p>
  <p>
    <a href="#features">Features</a> •
    <a href="#installation">Installation</a> •
    <a href="#permission-request">Permission Request</a> •
    <a href="#contributing">Contributing</a> •
    <a href="#languages">Languages</a> •
    <a href="#acknowledgement">Acknowledgement</a>
  </p>
</div>

Outer Spaces is a macOS application for switching your spaces according to your selected focus!

## Features

* Create presets for your focus
* Change your spaces automatically
* Toggle Stage Manager per preset settings
* Set a default preset when leaving focus

<div>
<img
    src="Example.webp"
    alt="Example animated image"
 >
 </div>

## Installation

Download the latest release from [this Github repository Releases page](https://github.com/Lospi/Outer-Spaces/releases).
Just drag the .app to the Application folder using the .dmg file.

## Permission Request

Allow Outer Spaces to control **System Events** under **Automation** and to send desktop shortcuts in **System Settings → Privacy & Security**. On macOS 27.3, the latter setting is **System & App Protection Override**. On macOS 15, it is **Accessibility**. See the [permission setup steps](#building-and-validating-focus-switching) below.

<div>
<img
    src="Settings.webp"
    alt="Settings image"
 >
 </div>

## Contributing

Feel free to share, open issues and contribute to this project! ❤️

## Languages

🇺🇸 English • 🇧🇷 Brazilian Portuguese

1.  Add a new Localization with Outer Spaces project Info settings
2.  Edit the **Localizable**  file with the proper translations

## Acknowledgement

This README file was heavily inspired by [Reminders MenuBar repository](https://github.com/DamascenoRafael/reminders-menubar) description.

## Building and validating Focus switching

The Xcode Debug configuration builds **Outer Spaces Dev** (`dev.lospi.Outer-Spaces.Development`). It has its own macOS permissions, preferences, presets and Focus filter. Sparkle updates are disabled in Debug. Release keeps the original **Outer Spaces** identity, existing presets and update feed. If you previously ran Debug under the release identity, recreate your test presets and select the Dev filter. Your original presets stay with the release app.

1. Quit other copies. In Xcode, choose your team and use a stable **Apple Development** identity and build path. Launch the exact app you want to authorize. A permission granted to a Developer ID build may be rejected for a development build sharing its bundle ID. If the identity changes, remove only the stale entry for the affected copy and add it again.
2. In **System Settings → Privacy & Security**, select the app you just launched.
   - On **macOS 27.3**, open **System & App Protection Override** and use **+** to select the app. Desktop shortcuts need Mac-wide control. Review the privacy implications before granting this broad permission. In testing, access limited to System Events passed the basic Accessibility check but macOS blocked the shortcut to the Dock.
   - On older systems such as **macOS 15**, enable the app in **Accessibility**.
   - Allow the same app to control **System Events** under **Automation** when prompted. There is no need to reset the privacy database or disable SIP.
3. Enable the Mission Control shortcuts for the desktops in the preset. The app
   uses Control+1…9 for Desktop 1…9, Control+Option+0 for Desktop 10, and
   Control+Option+1…9 for Desktop 11…19. Configure these exact combinations for
   desktops beyond 9; remapped or disabled shortcuts cannot be inferred automatically.
4. Refresh Spaces, create a preset, and select it in System Settings → Focus →
   Focus Filters → **Outer Spaces Dev** (Debug) or **Outer Spaces** (Release). If the app identity changed, reselect its filter.
5. Check a manual desktop switch, then toggle the configured Focus. Test permission
   denial and recovery separately for Accessibility and Automation. An accepted
   keyboard event now counts as success only after the target desktop is observed.
6. Check Focus deactivation with a saved default preset, then deny Focus Status
   access: unknown status must not repeatedly apply the default preset. An active
   mapped filter takes precedence over the shared notification-availability status.

PR verification uses the `Outer Spaces Tests` Swift Testing target. Its injected
switching and Focus dependencies do not send keystrokes or change real Focus modes.
Signed runtime checks are still required for permission recovery, shortcut mappings,
fullscreen desktops, and multiple displays. Issue #8's original signing/TCC cause
must not be considered reproduced solely because an unsigned build or unit test passes.


### Automatic return to Focus Spaces

Edit a preset in the menu and enable **Automatically return to Focus Spaces**. Choose a whole-minute delay from 1–60 (default: five). Existing presets stay disabled until opted in. Assign the preset to a macOS Focus filter to activate automatic return; selecting it in the editor alone does not activate it.

Leaving any configured display starts one deadline, visible beside the menu-bar icon and in the menu. Further departures do not extend it. Returning all displays manually cancels it. **Return Now** switches only displays still away. **Pause for This Focus** survives duplicate filter callbacks and preset edits; **Resume** starts a full new delay if still away. A different mapped preset or filter deactivation clears the pause. Two Focus modes using the same preset are indistinguishable through the available filter configuration.

Missing targets/displays suspend return. Deleting or disabling the preset cancels it. Target/delay edits start a fresh deadline when eligible. Sleep cancels pending work; wake and launch reload the filter and Spaces before starting a fresh delay. Countdown and temporary pause are never persisted. A failed return surfaces an error and pauses retries until Resume.

For signed acceptance, use a valid disposable preset with a one-minute delay. Verify departures, additional switches without extending the deadline, manual return cancellation, Return Now, pause/resume, target edits/deletion, filter changes, sleep/wake, and actual return after expiry. Repeat with fullscreen and multiple displays. Confirm a denied permission or disabled shortcut produces an error and no retry loop. Restore any test configuration afterward. Automated virtual-time tests validate controller behavior; they do not establish macOS permission or shortcut acceptance.

### Recovery from missed Focus callbacks

While running, Outer Spaces reconciles its mapped preset once per second using Apple's [`SetFocusFilterIntent.current`](https://developer.apple.com/documentation/appintents/setfocusfilterintent/current) API. This also runs at startup. Overlapping polls are coalesced, and a newer filter callback invalidates an older read. An unchanged mapping does not reapply the preset or reset its automatic-return deadline/pause. Failed applications are not retried by polling until the observed mapping changes or deactivates.

During signed acceptance on macOS 27.2 (26B5091g), the Focus daemon found the correct app but rejected its App Intents ApplicationService connection with POSIX error 1 (`Operation not permitted`). Reading the current filter remained functional. Reconciliation recovers this missed delivery without changing system permissions; it does not repair the OS connection itself. A failed configuration read remains unknown and never activates the default preset.
