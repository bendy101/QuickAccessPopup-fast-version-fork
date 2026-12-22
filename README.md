# Quick Access Popup (fast version fork)

> **Notice:** This is an **unofficial, altered version** of [Quick Access Popup](https://github.com/JnLlnd/QuickAccessPopup) ([quickaccesspopup.com](http://www.quickaccesspopup.com)), originally created by **Jean Lalonde**. It is **not** the original software and is **not** affiliated with or supported by Jean Lalonde. All credit for Quick Access Popup goes to Jean Lalonde as the original author.

## What this fork adds (not in the original)

- **Instant popup, no delay.** Dynamic menus (such as recent folders, recent files and other dynamic favourites) used to be rebuilt every time the popup opened, which held it up. Now the popup opens straight away from a snapshot kept in memory, and any updated info is loaded in the background and filled in afterwards, without holding up the popup.
- **Works in folder tree dialogs** (the classic Windows "Browse For Folder" window that has only a folder tree and no path box). Picking a favourite jumps the tree straight to that folder. The original showed a "not supported" message instead.
- **Works in Java dialog windows** (Java Swing/AWT file choosers, for example in JDownloader). Picking a favourite takes the dialog straight to that folder. The original could not navigate these.

This repository contains the combined changes from two upstream proposals:

### Faster popup
Also proposed upstream in [PR #50](https://github.com/JnLlnd/QuickAccessPopup/pull/50).

- Keeps dynamic menus cached in memory and refreshes them in the background so the popup opens almost immediately, and refreshes dynamic submenus in place while the popup stays open.
- Removes pre-show activation waits and cursor-restore sleeps, skips unchanged adaptive menu rebuilds, suppresses the wait cursor on popup paths, and launches Directory Opus `/info` queries without the `AppStarting` cursor.
- Adds optional `[Global]` INI settings (missing keys use their defaults):
  - `DynamicMenusRefreshIntervalSec` (default `10`): seconds between background refreshes. Set to `0` to turn the new cached popup behaviour off and refresh dynamic menus when the popup opens.
  - `ShowWaitCursor` (default `1`): set to `0` to never replace the system cursors. When `1`, the wait cursor still stays off on the popup, the background refresh, and the in-menu refresh.
  - `PopupTimingLog` (default `0`): set to `1` to append click-path timings to `QAP-timing.log` in the working folder.

### Support for folder-tree and Java dialogs
Also proposed upstream as a separate pull request.

QAP's popup (middle click or hotkey) now works in two kinds of folder dialogs where it previously did nothing or showed an error. In both cases, QAP **never presses OK or Save**, so you stay in control.

- **Folder tree dialogs** (the classic Windows "Browse For Folder" window with a folder tree, used by many older and installer-style apps): picking a favourite expands the tree and selects that folder directly, including special folders such as the user profile. If the dialog refuses the direct jump, QAP walks down the tree one folder at a time instead.
- **Java dialogs** (Swing/AWT file choosers, e.g. JDownloader's "Choose path!" window): picking a favourite puts its path into the dialog's file/directory name box, and the dialog jumps to that folder immediately. Your clipboard is restored afterwards.

Standard Windows Open/Save dialogs keep working as before.

### Build note
Compiled with **AutoHotkey 1.1.37.02 (Unicode 64-bit)** via `Ahk2Exe` (the private `###_D` / `###_O` debug helper calls in `CopyClassStructure` are commented out in this branch so the public source compiles directly).

---

# Quick Access Popup - Read me

## Freeware launcher for Windows.

Written using AHKScript (http://www.autohotkey.com)  
By JnLlnd on [AHKScript forum](https://www.autohotkey.com/boards/memberlist.php?mode=viewprofile&u=66)

Quick Access Popup requires AHK runtime AutoHotkey v1.1.28+.

## Links

* [Application home](http://www.quickaccesspopup.com)


## History

See [QuickAccessPopup.ahk header](https://github.com/JnLlnd/QuickAccessPopup/blob/QuickAccessPopup.ahk)


## <a name="copyright"></a>Copyright

This software is provided 'as-is', without any express or implied warranty.  In no event will the authors be held liable for any damages arising from the use of this software.  
  
Permission is granted to anyone to use this software for any purpose, including commercial applications, and to alter it and redistribute it freely, subject to the following restrictions:  
  
1. The origin of this software must not be misrepresented; you must not claim that you wrote the original software. If you use this software in a product, an acknowledgment in the product documentation would be appreciated but is not required.  
2. Altered source versions must be plainly marked as such, and must not be misrepresented as being the original software.  
3. This notice may not be removed or altered from any source distribution.  
  
Jean Lalonde, <A HREF="mailto:ahk@jeanlalonde.ca">ahk@jeanlalonde.ca</A>


