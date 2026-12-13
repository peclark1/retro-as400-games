# Install, upgrade, or repair AS/400 Arcade

The supported v0.9 cartridge is [as400-games-v09.tap.gz](media/as400-games-v09.tap.gz).
Extract it with `gzip -dk as400-games-v09.tap.gz` and verify the resulting
7,740,616-byte tape against [SHA256SUMS.txt](SHA256SUMS.txt).
It is a standard-labeled SIMH image with volume **GM09IN**. Use the tape
device configured for your system. TAP02 was used on the B10 V1R1 guest
and TAP01 on the D02 V2R1 guest. Mount the cartridge read-only.

Sign on as an installation operator with authority to restore objects and
libraries. Close Arcade, the games, and any extended menu in other jobs
before restoring application objects. Open Command Entry and run the two
commands below with your device name in both places. Restore sequence 1
from GM09IN even if you already have the v0.8 installer.

```cl
RSTLIB SAVLIB(ARCADINST) DEV(TAP02) VOL(GM09IN) SEQNBR(1) ENDOPT(*REWIND) MBROPT(*ALL)
CALL PGM(ARCADINST/INSTALL) PARM('TAP02')
```

## Installation selections

- **1 Fresh installation** is offered when the six application libraries
  are absent.
- **2 Upgrade** and **3 Repair** are offered when any application library
  is present. Both restore the release objects. Repair can restore a
  missing object or library and can resume after a partial installation.
- **4 Configure player settings** opens the signed-on user's settings.
- **5 Configure system menu** enables or removes the extended AS/400 menu.
- **6 Display release information** and **7 Exit** are always available.

The installer checks the labels of all application sequences before
restoring them. The confirmation panel shows the selected operation,
device and cartridge volume. The progress panel identifies the library
being restored, and the job log records each library that completes.
After restoration, the installer offers player setup, the extended menu,
and immediate launch. Santa/400 is restored with the other applications.
Enter 15 in Arcade to play it, or enter 15 and press F1 for help.

![Installer welcome](screenshots/installer-welcome.png)
![Installation selections](screenshots/installer-selection.png)
![Installation progress](screenshots/installer-progress.png)
![Extended system menu prompt](screenshots/installer-integration.png)
![Installation completion](screenshots/installer-completion.png)

## Terminal display: turquoise and yellow column separators

On em34xx with the IBM 3487-HC color terminal profile, the installer
and Arcade may show vertical lines through turquoise and yellow fields,
including trailing blanks. These colors use basic 5250 attributes
associated with column separators (0x30 and 0x32). This is not an
indication of damaged game data or a failed installation.

To suppress the separators in em34xx:

1. Start or restart the emulated terminal while holding **Spacebar** to
   enter the initial customization menu.
2. Navigate to **Additional Customization**.
3. Move the cursor to **Disable** on the **Column Separator** row and
   press Spacebar to select it.
4. Press **F3 (Save and Exit)**. Save the terminal profile if prompted.
5. Return to Arcade and check the display.

This setting is in the initial customization menu, not the ordinary
Setup Display pages. Leave the color mapping unchanged and set
Extended display to Off for normal use; PS is a diagnostic display.

Owner testing confirmed that disabling Column Separator removes the lines. TTerm's IBM 3179-2 profile showed dotted separators instead;
changing its Dot Attribute setting to Spaces and reconnecting did not
remove them. Do not assume that setting is equivalent to em34xx's
Column Separator control.

No Arcade or Solstice changes are required to try this terminal-side
setting.

## Saves, repairs, and reruns

- The restore list excludes existing `ADVENT/ASAVE`, `WANDER/WSAVE`, and
  `GAMECFG/PLAYERS`. If one of those files is absent, the installer can
  restore its empty template. Keep a separate copy of those files when
  you need protection against disk loss.
- Rochester and Zork save libraries remain where the player created them.
  Enter the existing names in F6 after upgrading from v0.7.
- Installer maintenance refreshes distribution programs, display files,
  built-in data and matching source members. Extra objects outside the
  restore list are kept. Keep custom edits to shipped source members or
  world data in your own files.
- On a restore error, inspect the job log, correct the issue, and run
  Repair. A failed multi-library restore can leave some objects updated
  already. The saved-game exclusions apply on subsequent attempts.
- Use the native restore messages to diagnose an incorrectly mounted
  volume, device or unavailable object. A repair cannot reconstruct
  player records from a missing or damaged save file.

For unattended restoration, run the same `RSTLIB`, then invoke the
restore program. The second argument disables the display and the call
returns an escape message if restoration stops.

```cl
CALL PGM(ARCADINST/APPLY) PARM('TAP02' 'N')
```

## Extended system menu

The setup prompt defaults to **Y**. Enabling it creates
`GAMES/ARCADMAIN`, which opens with:

```cl
GO GAMES/ARCADMAIN
```

Option 12 opens Arcade. F3 or option 90 in Arcade returns to the
calling menu. Option 91 opens IBM's original `QSYS/MAIN`. The extended menu
shows the native function-key legends above its selection and command
entry area. Some V1R1 systems show task options 10 and 11 on the extended
menu even though IBM MAIN omits them. F4 prompts a command, F9 retrieves
it, and F23
(Shift+F11) sets the current user's initial menu.

To switch back, run `GO QSYS/MAIN` and press F23, or have an authorized
operator change the profile's `INLMNU`. Close the extended menu in all
jobs before upgrade or repair so the installer can refresh its display
files. Move affected profiles to a working initial menu before removing
the extension.

In selection 5 choose **N** to delete the extended menu or **Y** to enable
it again. Declining during installation leaves the existing menu choice
in place.

![Extended system menu](screenshots/system-menu-v09.png)

## Validation

See the [native test record](docs/VALIDATION.md) for the tested installation and playback paths.
