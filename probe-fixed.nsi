; mohr-installer-probe (v2: log append fixed with FileSeek)
; A dummy-payload NSIS installer that mirrors the shape of the per-user
; Payroll HR installer: same install root (%LOCALAPPDATA%\Programs\...),
; four payload paths, two shortcuts, one HKCU uninstall entry.
; It contains no product code and installs nothing but placeholder files.

!include "LogicLib.nsh"

!define APPNAME "Payroll HR Probe"
!define APPVER "1.0.0"
!define PUBLISHER "Probe"
!define REGKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\PayrollHRProbe"
!define LOGFILE "$TEMP\mohr-probe2-install.log"
!define UNLOGFILE "$TEMP\mohr-probe2-uninstall.log"

Name "${APPNAME}"
OutFile "probe2-setup.exe"
InstallDir "$LOCALAPPDATA\Programs\Payroll HR Probe"
RequestExecutionLevel user
SilentInstall silent
SilentUninstall silent
ShowInstDetails show
ShowUninstDetails show
SetCompressor /SOLID lzma

Var FAILS

!macro LOGI line
  FileOpen $0 "${LOGFILE}" a
  FileSeek $0 0 END
  FileWrite $0 "${line}$\r$\n"
  FileClose $0
  DetailPrint "${line}"
!macroend

!macro LOGU line
  FileOpen $0 "${UNLOGFILE}" a
  FileSeek $0 0 END
  FileWrite $0 "${line}$\r$\n"
  FileClose $0
  DetailPrint "${line}"
!macroend

Function .onInit
  Delete "${LOGFILE}"
  Delete "${UNLOGFILE}"
FunctionEnd

Section "Install"
  StrCpy $FAILS 0

  !insertmacro LOGI "[install] begin"
  !insertmacro LOGI "[install] target=$INSTDIR"
  !insertmacro LOGI "[install] user=$USERNAME profile=$PROFILE"

  CreateDirectory "$INSTDIR"
  ${If} ${FileExists} "$INSTDIR"
    !insertmacro LOGI "[install] PASS create install root"
  ${Else}
    !insertmacro LOGI "[install] FAIL create install root"
    IntOp $FAILS $FAILS + 1
    Goto done
  ${EndIf}

  SetOutPath "$INSTDIR\ui"
  File "payload\ui\PayrollHR.exe"

  SetOutPath "$INSTDIR\server"
  File "payload\server\run.cmd"

  SetOutPath "$INSTDIR\server\python"
  File "payload\server\python\python.exe"

  SetOutPath "$INSTDIR"
  File "payload\VERSION.txt"

  ${If} ${FileExists} "$INSTDIR\ui\PayrollHR.exe"
    !insertmacro LOGI "[install] PASS payload ui\PayrollHR.exe"
  ${Else}
    !insertmacro LOGI "[install] FAIL payload ui\PayrollHR.exe"
    IntOp $FAILS $FAILS + 1
  ${EndIf}
  ${If} ${FileExists} "$INSTDIR\server\run.cmd"
    !insertmacro LOGI "[install] PASS payload server\run.cmd"
  ${Else}
    !insertmacro LOGI "[install] FAIL payload server\run.cmd"
    IntOp $FAILS $FAILS + 1
  ${EndIf}
  ${If} ${FileExists} "$INSTDIR\server\python\python.exe"
    !insertmacro LOGI "[install] PASS payload server\python\python.exe"
  ${Else}
    !insertmacro LOGI "[install] FAIL payload server\python\python.exe"
    IntOp $FAILS $FAILS + 1
  ${EndIf}
  ${If} ${FileExists} "$INSTDIR\VERSION.txt"
    !insertmacro LOGI "[install] PASS payload VERSION.txt"
  ${Else}
    !insertmacro LOGI "[install] FAIL payload VERSION.txt"
    IntOp $FAILS $FAILS + 1
  ${EndIf}

  CreateDirectory "$SMPROGRAMS"
  CreateShortCut "$SMPROGRAMS\${APPNAME}.lnk" "$INSTDIR\ui\PayrollHR.exe" "" "$INSTDIR\ui\PayrollHR.exe" 0 SW_SHOWNORMAL "" "${APPNAME}"
  CreateShortCut "$DESKTOP\${APPNAME}.lnk" "$INSTDIR\ui\PayrollHR.exe" "" "$INSTDIR\ui\PayrollHR.exe" 0 SW_SHOWNORMAL "" "${APPNAME}"

  ${If} ${FileExists} "$SMPROGRAMS\${APPNAME}.lnk"
    !insertmacro LOGI "[install] PASS start menu shortcut"
  ${Else}
    !insertmacro LOGI "[install] FAIL start menu shortcut"
    IntOp $FAILS $FAILS + 1
  ${EndIf}
  ${If} ${FileExists} "$DESKTOP\${APPNAME}.lnk"
    !insertmacro LOGI "[install] PASS desktop shortcut"
  ${Else}
    !insertmacro LOGI "[install] FAIL desktop shortcut"
    IntOp $FAILS $FAILS + 1
  ${EndIf}

  WriteRegStr HKCU "${REGKEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKCU "${REGKEY}" "DisplayVersion" "${APPVER}"
  WriteRegStr HKCU "${REGKEY}" "Publisher" "${PUBLISHER}"
  WriteRegStr HKCU "${REGKEY}" "DisplayIcon" "$INSTDIR\ui\PayrollHR.exe"
  WriteRegStr HKCU "${REGKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${REGKEY}" "UninstallString" '"$INSTDIR\PayrollHRProbeUninstall.exe"'
  WriteRegStr HKCU "${REGKEY}" "QuietUninstallString" '"$INSTDIR\PayrollHRProbeUninstall.exe" /S'
  WriteRegDWORD HKCU "${REGKEY}" "NoModify" 1
  WriteRegDWORD HKCU "${REGKEY}" "NoRepair" 1

  ReadRegStr $1 HKCU "${REGKEY}" "DisplayName"
  ${If} $1 == "${APPNAME}"
    !insertmacro LOGI "[install] PASS registry uninstall entry"
  ${Else}
    !insertmacro LOGI "[install] FAIL registry uninstall entry"
    IntOp $FAILS $FAILS + 1
  ${EndIf}

  WriteUninstaller "$INSTDIR\PayrollHRProbeUninstall.exe"
  ${If} ${FileExists} "$INSTDIR\PayrollHRProbeUninstall.exe"
    !insertmacro LOGI "[install] PASS write uninstaller"
  ${Else}
    !insertmacro LOGI "[install] FAIL write uninstaller"
    IntOp $FAILS $FAILS + 1
  ${EndIf}

  done:
  ${If} $FAILS == 0
    !insertmacro LOGI "[install] RESULT=PASS failures=0"
  ${Else}
    !insertmacro LOGI "[install] RESULT=FAIL failures=$FAILS"
  ${EndIf}
SectionEnd

Section "Uninstall"
  !insertmacro LOGU "[uninstall] begin"
  Delete "$SMPROGRAMS\${APPNAME}.lnk"
  Delete "$DESKTOP\${APPNAME}.lnk"
  ${If} ${FileExists} "$DESKTOP\${APPNAME}.lnk"
    !insertmacro LOGU "[uninstall] FAIL desktop shortcut still there"
  ${Else}
    !insertmacro LOGU "[uninstall] PASS desktop shortcut removed"
  ${EndIf}
  DeleteRegKey HKCU "${REGKEY}"
  ReadRegStr $1 HKCU "${REGKEY}" "DisplayName"
  ${If} $1 == ""
    !insertmacro LOGU "[uninstall] PASS registry entry removed"
  ${Else}
    !insertmacro LOGU "[uninstall] FAIL registry entry still there"
  ${EndIf}
  RMDir /r "$INSTDIR"
  !insertmacro LOGU "[uninstall] done"
    SectionEnd
