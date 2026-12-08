=====================================================================
                            WinInit v0.1
=====================================================================

A lightweight, standalone console utility for Windows post-install 
setup powered by WinGet. Designed to quickly deploy essential 
runtimes, system libraries, and everyday software from official 
sources without bloatware, third-party wrappers, or extra files.

---------------------------------------------------------------------
FEATURES
---------------------------------------------------------------------
* Single-File Utility: Just download and run WinInit.bat — no extra 
  folders or config files needed on your PC.
* Cloud-Synced Lists: Automatically fetches the latest package lists 
  from GitHub on startup (with built-in offline fallback).
* Official Sources Only: Uses Microsoft's native winget package 
  manager to fetch original installers directly from vendors.
* Interactive Queue System: Browse categories, add multiple packages 
  to your queue, review or remove selected items anytime, and install 
  everything in one batch.
* Windows LTSC / Server Ready: Automatically checks if winget is 
  installed on startup and offers a one-click PowerShell installation 
  if it is missing.
* Auto-Elevation: Automatically requests Administrator privileges on 
  launch.

---------------------------------------------------------------------
INCLUDED PACKAGES (v0.1)
---------------------------------------------------------------------
[1] Distributives:
    - Visual C++ 2015-2022 Redistributable (x64)
    - Visual C++ 2015-2022 Redistributable (x86)
    - .NET 10 Desktop Runtime (x64)
    - DirectX End-User Runtime [EXPERIMENTAL]

[2] Essential Software:
    - 7-Zip
    - SumatraPDF
    - VLC Media Player

[3] Browsers:
    - Google Chrome
    - Mozilla Firefox
    - Brave Browser

---------------------------------------------------------------------
HOW TO USE
---------------------------------------------------------------------
1. Go to the Releases section and download WinInit.bat.
2. Run WinInit.bat (Administrator rights will be requested 
   automatically).
3. Select categories (1-3) to add programs to your queue.
4. Press [Q] to view or remove items from the queue, or press [I] to 
   start batch installation.

---------------------------------------------------------------------
REQUIREMENTS
---------------------------------------------------------------------
* Windows 10 (1809 or later) / Windows 11 / Windows LTSC
* Internet connection
=====================================================================