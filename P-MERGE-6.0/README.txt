P-MERGE ULTIMATE 6.0
====================

INSTALL OR UPDATE (one command)
  1. Unzip the whole folder.
  2. Open a terminal in that folder
     (in File Explorer: right-click inside the folder > "Open in Terminal").
  3. Type:
         .\install
     (in the old Command Prompt, cmd.exe:  install)

  Use the terminal command rather than double-clicking install.cmd: Windows shows a
  security warning when a file from a downloaded zip is double-clicked, never when
  it is started from a terminal.

WHAT THE COMMAND DOES
  - removes the "downloaded from the internet" mark from the unzipped files
    (the same as right-click > Properties > Unblock), so nothing asks for a confirmation;
  - installs P-MERGE in %LOCALAPPDATA%\Programs\P-MERGE and replaces the old
    version (kept as P-MERGE.backup-<version>.ps1);
  - keeps your settings, presets and window layout;
  - closes an open P-MERGE window (final documents being created keep going);
  - creates the "P-MERGE" icon on the desktop and in the Start menu;
  - opens P-MERGE.
  No administrator rights, no system change: only your own user folders are used,
  exactly like the previous self-installation of P-MERGE.

  Install without opening P-MERGE:   .\install -NoLaunch

GO BACK TO THE PREVIOUS VERSION
  In %LOCALAPPDATA%\Programs\P-MERGE, rename P-MERGE.backup-<version>.ps1 to
  P-MERGE.ps1 (replace the file).

CONTENTS
  install.cmd                 the install command
  P-MERGE.ps1                 the tool
  setup\Install-PMerge.ps1    the installer
  setup\P-MERGE.ico           the icon
