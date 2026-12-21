; GenerousMonitor installer (Inno Setup 6)
; -----------------------------------------------------------------------------
; Builds dist\GenerousMonitor.exe into a single Setup.exe that:
;   * installs to Program Files\GenerousMonitor (requires admin),
;   * optionally registers auto-start AFTER SYSTEM TURN ON via a Scheduled Task
;     (ONLOGON, "Run with highest privileges") so the elevated app launches
;     silently at logon with NO per-boot UAC prompt -- a Run-key / Startup-folder
;     entry would prompt for elevation on every boot (or be blocked), so a task
;     is the correct mechanism for a requireAdministrator background app,
;   * creates Start Menu (and optional desktop) shortcuts,
;   * cleans up on uninstall (removes the task, kills the running instance).
;
; Compile with:
;   "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" installer.iss
; -----------------------------------------------------------------------------

#define MyAppName "GenerousMonitor"
#define MyAppVersion "1.1.0"
#define MyAppExeName "GenerousMonitor.exe"
#define MyTaskName "GenerousMonitor Autostart"

[Setup]
AppId={{B3F2A7C1-9E4D-4A6B-8C2E-1F7A5D9E0C34}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppName} {#MyAppVersion}
AppPublisher={#MyAppName}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
DisableDirPage=auto
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppName} {#MyAppVersion}
OutputDir=installer_output
OutputBaseFilename=GenerousMonitor-Setup-{#MyAppVersion}
SetupIconFile=icon.ico
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
; The installer needs admin to write to Program Files AND to create a
; /RL HIGHEST scheduled task.
PrivilegesRequired=admin
ArchitecturesInstallIn64BitMode=x64compatible
ArchitecturesAllowed=x64compatible

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "autostart"; Description: "Start {#MyAppName} automatically when Windows starts (recommended)"; GroupDescription: "Startup:"
Name: "desktopicon"; Description: "Create a &desktop shortcut"; GroupDescription: "Shortcuts:"; Flags: unchecked

[Files]
Source: "dist\{#MyAppExeName}"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
; Register the auto-start scheduled task (only if the user kept the checkbox).
; /RL HIGHEST = run with highest privileges (silent elevation at logon).
; /SC ONLOGON = fire when the installing user logs on (needs an interactive
;               desktop, which this window-level tool requires).
Filename: "{sys}\schtasks.exe"; \
  Parameters: "/Create /TN ""{#MyTaskName}"" /TR ""\""{app}\{#MyAppExeName}\"""" /SC ONLOGON /RL HIGHEST /F"; \
  Flags: runhidden waituntilterminated; Tasks: autostart
; Launch now after install (installer is already elevated -> no extra UAC).
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName} now"; \
  Flags: nowait postinstall skipifsilent

[UninstallRun]
; Remove the auto-start task (harmless if it was never created).
Filename: "{sys}\schtasks.exe"; Parameters: "/Delete /TN ""{#MyTaskName}"" /F"; \
  Flags: runhidden; RunOnceId: "DelAutostartTask"
; Stop the running (elevated) instance so nothing is left behind.
Filename: "{sys}\taskkill.exe"; Parameters: "/F /IM {#MyAppExeName}"; \
  Flags: runhidden; RunOnceId: "KillRunning"

[Code]
procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
begin
  { Before copying files, kill any running (elevated) instance so the exe
    isn't locked. The installer runs elevated, so it can terminate it. }
  if CurStep = ssInstall then
    Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM {#MyAppExeName}', '',
         SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;
