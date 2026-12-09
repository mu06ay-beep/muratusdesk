; Set search path
!addincludedir "${__FILEDIR__}"
!addplugindir /x86-unicode "${__FILEDIR__}"
!define /ifndef TARGET_ARCH x64
!define /ifndef APP_BUILD_DIR "..\..\..\..\build\windows\${TARGET_ARCH}\release"
!ifndef SERVICE_BUILD_ID
    !error "Package the installer with pkg.ps1 to supply the expected service build."
!endif

; Installer initial constants
!define PRODUCT_NAME "MuratusDesk"
!define PRODUCT_VERSION "${VERSION}"
!define PRODUCT_VERSION_NUMERIC "${VERSION_NUMERIC}"
!define PRODUCT_PUBLISHER "MuratusDesk"
!define PRODUCT_WEB_SITE "https://github.com/kunkundi/crossdesk"
!define APP_NAME "MuratusDesk"
!define UNINSTALL_REG_KEY "MuratusDesk"
!define UNLOCK_CLSID "{570AB9F6-A82E-45AA-9939-A11EC2FC1CAE}"
!define UNLOCK_PROVIDER "Software\Microsoft\Windows\CurrentVersion\Authentication\Credential Providers\${UNLOCK_CLSID}"
!define UNLOCK_COM "Software\Classes\CLSID\${UNLOCK_CLSID}"
!define PRODUCT_SERVICE_NAME "MuratusDeskService"
!define REPAIR_FILENAME "Repair-MuratusDesk-Service.cmd"
!define REPAIR_SHORTCUT "MuratusDesk Service Repair.lnk"

; Installer icon path
!define MUI_ICON "${__FILEDIR__}\..\..\resources\windows\crossdesk.ico"

; Compression settings
SetCompressor /FINAL lzma

; Request admin privileges (needed to write HKLM)
RequestExecutionLevel admin

; ------ MUI Modern UI Definition ------
!include "MUI.nsh"
!include "nsDialogs.nsh"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TEXT "Bu sihirbaz MuratusDesk programini kuracak. Ses ve sanal monitor surucusu KURULMAZ.$\r$\n$\r$\nMuratusDesk, JUNKUN DI tarafindan GPL-3.0 lisansiyla yayimlanan CrossDesk projesini temel alir."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES

; Add run-after-install option
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "Run ${PRODUCT_NAME}"
!define MUI_FINISHPAGE_RUN_FUNCTION LaunchApp
!define MUI_FINISHPAGE_NOREBOOTSUPPORT

!insertmacro MUI_PAGE_FINISH
UninstPage custom un.DataPage un.LeaveDataPage
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Turkish"
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_RESERVEFILE_INSTALLOPTIONS
; ------ End of MUI Definition ------

; Include LogicLib for process handling
!include "LogicLib.nsh"
!include "WinVer.nsh"
!include "x64.nsh"
!include "FileFunc.nsh"
Var UpdateMode
Var UnattendedBeforeInstall
Var InstallFailureCode
Var PurgeCheckbox
Var PurgeLocalData

Function .onInit
    StrCpy $InstallFailureCode 1
    ${IfNot} ${AtLeastWin10}
        MessageBox MB_ICONSTOP|MB_OK "MuratusDesk icin Windows 10 veya uzeri gerekir. / MuratusDesk needs Windows 10 or newer." /SD IDOK
        SetErrorLevel 1
        Abort
    ${EndIf}
    !if "${TARGET_ARCH}" == "x64"
        ${IfNot} ${RunningX64}
            MessageBox MB_ICONSTOP|MB_OK "For 32-bit Windows, use the MuratusDesk x86 installer." /SD IDOK
            SetErrorLevel 1
            Abort
        ${EndIf}
    !endif
    ${GetParameters} $0
    ClearErrors
    ${GetOptions} $0 "/CROSSDESK_UPDATE" $1
    StrCpy $UpdateMode 0
    ${IfNot} ${Errors}
        StrCpy $UpdateMode 1
    ${EndIf}
FunctionEnd

Name "${PRODUCT_NAME} ${PRODUCT_VERSION}"
OutFile "muratusdesk-win-${TARGET_ARCH}-${PRODUCT_VERSION}.exe"
VIProductVersion "${PRODUCT_VERSION_NUMERIC}"
VIAddVersionKey /LANG=${LANG_TURKISH} "CompanyName" "MuratusDesk"
VIAddVersionKey /LANG=${LANG_TURKISH} "FileDescription" "MuratusDesk Installer"
VIAddVersionKey /LANG=${LANG_TURKISH} "FileVersion" "${PRODUCT_VERSION}"
VIAddVersionKey /LANG=${LANG_TURKISH} "LegalCopyright" "MuratusDesk, based on CrossDesk (c) 2026 JUNKUN DI, GPL-3.0"
VIAddVersionKey /LANG=${LANG_TURKISH} "OriginalFilename" "muratusdesk-win-${TARGET_ARCH}-${PRODUCT_VERSION}.exe"
VIAddVersionKey /LANG=${LANG_TURKISH} "ProductName" "${PRODUCT_NAME}"
VIAddVersionKey /LANG=${LANG_TURKISH} "ProductVersion" "${PRODUCT_VERSION}"
!if "${TARGET_ARCH}" == "x64"
    InstallDir "$PROGRAMFILES64\MuratusDesk"
!else
    InstallDir "$PROGRAMFILES\MuratusDesk"
!endif
InstallDirRegKey HKCU "Software\${PRODUCT_NAME}" "InstallDir"
ShowInstDetails show

Section "MainSection"
    ; The updater has already coordinated shutdown. Never kill unrelated
    ; instances by name during an unattended upgrade.
    ${If} $UpdateMode = 1
        Goto installApp
    ${EndIf}
    ; Check if MuratusDesk is running
    StrCpy $1 "MuratusDesk.exe"
    
    nsProcess::_FindProcess "$1"
    Pop $R0
    ${If} $R0 = 0  ;
        MessageBox MB_ICONQUESTION|MB_YESNO "MuratusDesk is running. Do you want to close it and continue the installation?" IDYES closeApp IDNO cancelInstall
    ${Else}
        Goto installApp
    ${EndIf}

closeApp:
    nsProcess::_KillProcess "$1"
    Pop $R0
    Sleep 500
    Goto installApp

cancelInstall:
    SetDetailsPrint both
    MessageBox MB_ICONEXCLAMATION|MB_OK "Installation has been aborted."
    Abort

installApp:
    ${If} ${RunningX64}
        SetRegView 64
    ${EndIf}
    ReadRegDWORD $UnattendedBeforeInstall HKLM "Software\MuratusDesk\Unattended" "Enabled"
    SetRegView 32
    Call StopInstalledService

    SetOutPath "$INSTDIR"
    ; The signed release determines file versions, not filesystem timestamps.
    SetOverwrite on

    ; Main application executable path
    File /oname=MuratusDesk.exe "${APP_BUILD_DIR}\crossdesk.exe"
    File "${APP_BUILD_DIR}\crossdesk_updater.exe"
    ; Bundle service-side binaries required by the Windows service flow
    File "${APP_BUILD_DIR}\crossdesk_service.exe"
    File "${APP_BUILD_DIR}\crossdesk_session_helper.exe"
    ; Publish the repair entry before service registration or verification can fail.
    File "/oname=${REPAIR_FILENAME}" "${REPAIR_SCRIPT}"
    SetShellVarContext all
    CreateShortCut "$SMPROGRAMS\${REPAIR_SHORTCUT}" "$INSTDIR\${REPAIR_FILENAME}" "" "$INSTDIR\MuratusDesk.exe"
    SetShellVarContext current
    File "${APP_BUILD_DIR}\crossdesk_privacy_cursor_helper.exe"
    File "${APP_BUILD_DIR}\crossdesk_privacy_window.dll"
    ; Require the Slint runtime so an incomplete build cannot be packaged.
    File "${APP_BUILD_DIR}\slint_cpp.dll"
    ; Bundle the remaining runtime DLLs from the release output directory
    File /x crossdesk_unlock.dll /x crossdesk_privacy_window.dll /x slint_cpp.dll "${APP_BUILD_DIR}\*.dll"
    ; MuratusDesk: the Amyuni virtual display driver and VB-CABLE are NOT bundled.


    ; LogonUI loads this DLL as SYSTEM. Always use the native, protected
    ; system directory even when the user chooses a custom application folder.
    !if "${TARGET_ARCH}" == "x64"
        SetRegView 64
        ${DisableX64FSRedirection}
    !else
        ${IfNot} ${RunningX64}
    !endif
        SetOutPath "$SYSDIR"
        File /oname=muratusdesk_unlock.dll "${APP_BUILD_DIR}\crossdesk_unlock.dll"
        WriteRegStr HKLM "${UNLOCK_COM}\InprocServer32" "" "$SYSDIR\muratusdesk_unlock.dll"
        WriteRegStr HKLM "${UNLOCK_COM}\InprocServer32" "ThreadingModel" "Apartment"
        WriteRegStr HKLM "${UNLOCK_PROVIDER}" "" "MuratusDesk"
        SetOutPath "$INSTDIR"
    !if "${TARGET_ARCH}" == "x64"
        ${EnableX64FSRedirection}
        SetRegView 32
    !else
        ${EndIf}
    !endif

    Call RegisterInstalledService

    ; Import the previous user's startup preference after installing service
    ; binaries. The migration CLI also runs during a silent updater install.
    ClearErrors
    ExecWait '"$INSTDIR\MuratusDesk.exe" --autostart-migrate' $0
    ${If} ${Errors}
    ${OrIf} $0 != 0
        DetailPrint "MuratusDesk will retry auto-start migration on the next launch."
        IfSilent +2
        MessageBox MB_ICONEXCLAMATION|MB_OK "MuratusDesk will retry auto-start migration when you next open it."
    ${EndIf}

    ; Write uninstall information
    WriteUninstaller "$INSTDIR\uninstall.exe"

    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "DisplayName" "${PRODUCT_NAME}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "UninstallString" "$INSTDIR\uninstall.exe"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "DisplayVersion" "${PRODUCT_VERSION}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "InstallLocation" "$INSTDIR"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "Publisher" "${PRODUCT_PUBLISHER}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "URLInfoAbout" "${PRODUCT_WEB_SITE}"
    WriteRegStr HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "DisplayIcon" "$INSTDIR\MuratusDesk.exe"
    WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "NoModify" 1
    WriteRegDWORD HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}" "NoRepair" 1
    WriteRegStr HKCU "Software\${PRODUCT_NAME}" "InstallDir" "$INSTDIR"
    Call VerifyUnattendedUpgrade
SectionEnd

Section -AdditionalIcons
    ; Desktop shortcut
    CreateShortCut "$DESKTOP\${PRODUCT_NAME}.lnk" "$INSTDIR\MuratusDesk.exe" "" "$INSTDIR\MuratusDesk.exe"

    ; Start menu shortcut
    CreateShortCut "$SMPROGRAMS\${PRODUCT_NAME}.lnk" "$INSTDIR\MuratusDesk.exe" "" "$INSTDIR\MuratusDesk.exe"
SectionEnd

Section "Uninstall"
    ; Check if MuratusDesk is running
    StrCpy $1 "MuratusDesk.exe"
    
    nsProcess::_FindProcess "$1"
    Pop $R0
    ${If} $R0 = 0
        MessageBox MB_ICONQUESTION|MB_YESNO "MuratusDesk is running. Do you want to close it and uninstall?" IDYES closeApp IDNO cancelUninstall
    ${Else}
        Goto uninstallApp
    ${EndIf}

closeApp:
    nsProcess::_KillProcess "$1"
    Pop $R0
    Sleep 500
    Goto uninstallApp

cancelUninstall:
    SetDetailsPrint both
    MessageBox MB_ICONEXCLAMATION|MB_OK "Uninstallation has been aborted."
    Abort

uninstallApp:
    ClearErrors
    ExecWait '"$INSTDIR\MuratusDesk.exe" --autostart-uninstall' $0
    ${If} ${Errors}
    ${OrIf} $0 != 0
        MessageBox MB_ICONEXCLAMATION|MB_OK "Could not remove MuratusDesk auto-start. Remove any remaining MuratusDesk Autostart tasks in Task Scheduler."
    ${EndIf}

    ; LogonUI loads this DLL as SYSTEM. Always use the native, protected
    ; system directory even when the user chooses a custom application folder.
    !if "${TARGET_ARCH}" == "x64"
        SetRegView 64
        ${DisableX64FSRedirection}
    !else
        ${IfNot} ${RunningX64}
    !endif
        DeleteRegKey HKLM "${UNLOCK_PROVIDER}"
        DeleteRegKey HKLM "${UNLOCK_COM}"
        Delete /REBOOTOK "$SYSDIR\muratusdesk_unlock.dll"
    !if "${TARGET_ARCH}" == "x64"
        ${EnableX64FSRedirection}
        SetRegView 32
    !else
        ${EndIf}
    !endif

    Call un.UnregisterInstalledService
    ${If} $PurgeLocalData == ${BST_CHECKED}
        ClearErrors
        ExecWait '"$INSTDIR\MuratusDesk.exe" --purge-local-data' $0
        ${If} ${Errors}
        ${OrIf} $0 != 0
            MessageBox MB_ICONSTOP|MB_OK "MuratusDesk verilerinin tamami silinemedi. Dosyalari kullanan programlari kapatip kaldirmayi yeniden calistirin." /SD IDOK
            SetErrorLevel 1
            Quit
        ${EndIf}
    ${EndIf}

    ; Delete main executable and uninstaller
    Delete "$INSTDIR\MuratusDesk.exe"
    Delete "$INSTDIR\crossdesk_updater.exe"
    Delete "$INSTDIR\crossdesk_service.exe"
    Delete "$INSTDIR\crossdesk_session_helper.exe"
    Delete "$INSTDIR\crossdesk_privacy_cursor_helper.exe"
    Delete "$INSTDIR\crossdesk_privacy_window.dll"
    Delete "$INSTDIR\uninstall.exe"

    ; Leave the install directory before removing it
    SetOutPath "$TEMP"

    ; Recursively delete installation directory
    RMDir /r "$INSTDIR"

    ; Delete desktop and start menu shortcuts
    Delete "$DESKTOP\${PRODUCT_NAME}.lnk"
    Delete "$SMPROGRAMS\${PRODUCT_NAME}.lnk"
    SetShellVarContext all
    Delete "$SMPROGRAMS\${REPAIR_SHORTCUT}"
    SetShellVarContext current

    ; Delete registry uninstall entry
    DeleteRegKey HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\${UNINSTALL_REG_KEY}"

    ; Delete remembered install dir
    DeleteRegKey HKCU "Software\${PRODUCT_NAME}"
SectionEnd

; ------ Functions ------
Function .onInstSuccess
    ; Updaters require exit code zero after a successful app upgrade.
    ${If} $UpdateMode = 0
        IfSilent 0 +2
        SetErrorLevel 0
    ${EndIf}
FunctionEnd

Function un.DataPage
    !insertmacro MUI_HEADER_TEXT "MuratusDesk kaldir" "Yerel veriler varsayilan olarak saklanir (yeniden kurulumda kullanilir)."
    nsDialogs::Create 1018
    Pop $0
    ${If} $0 == error
        Abort
    ${EndIf}
    ${NSD_CreateCheckbox} 0 4u 100% 14u "MuratusDesk yerel verilerini de sil"
    Pop $PurgeCheckbox
    ${NSD_CreateLabel} 12u 23u 94% 42u "Bu bilgisayarin cihaz kimligini, kayitli sifreleri, guvenilen cihazlari, kullanici ayarlarini, baglanti kayitlarini ve gunluk dosyalarini siler. Geri alinamaz."
    Pop $0
    nsDialogs::Show
FunctionEnd

Function un.LeaveDataPage
    ${NSD_GetState} $PurgeCheckbox $PurgeLocalData
FunctionEnd

Function LaunchApp
    ${If} $UpdateMode = 1
        Return
    ${EndIf}
    Exec "$INSTDIR\MuratusDesk.exe"
FunctionEnd

Function .onInstFailed
    SetErrorLevel $InstallFailureCode
FunctionEnd

Function StopInstalledService
    IfFileExists "$INSTDIR\MuratusDesk.exe" 0 stop_with_sc
    IfFileExists "$INSTDIR\crossdesk_service.exe" 0 stop_with_sc

    DetailPrint "Stopping existing MuratusDesk service"
    ClearErrors
    ExecWait '"$INSTDIR\MuratusDesk.exe" --service-stop' $0
    ${IfNot} ${Errors}
    ${AndIf} $0 = 0
        Return
    ${EndIf}

stop_with_sc:
    DetailPrint "Stopping existing MuratusDesk service via Service Control Manager"
    ClearErrors
    ExecWait '"$SYSDIR\sc.exe" stop ${PRODUCT_SERVICE_NAME}' $0
    ${If} ${Errors}
        StrCpy $0 -1
    ${EndIf}
    ${If} $0 != 0
    ${AndIf} $0 != 1060
    ${AndIf} $0 != 1062
        MessageBox MB_ICONSTOP|MB_OK "Failed to stop the existing MuratusDesk service. The installation will be aborted." /SD IDOK
        Abort
    ${EndIf}
    Sleep 1500
FunctionEnd

Function RegisterInstalledService
    IfFileExists "$INSTDIR\MuratusDesk.exe" 0 missing_service_binary
    IfFileExists "$INSTDIR\crossdesk_service.exe" 0 missing_service_binary
    IfFileExists "$INSTDIR\crossdesk_session_helper.exe" 0 missing_service_binary

    DetailPrint "Registering MuratusDesk service"
    ClearErrors
    ExecWait '"$INSTDIR\MuratusDesk.exe" --service-install' $0
    ${If} ${Errors}
    ${OrIf} $0 != 0
        DetailPrint "Failed to register the MuratusDesk service."
        ${If} $UnattendedBeforeInstall = 1
            Call FailUnattendedUpgrade
        ${EndIf}
        MessageBox MB_ICONSTOP|MB_OK "Failed to register the MuratusDesk service. The installation will be aborted." /SD IDOK
        Abort
    ${EndIf}

    DetailPrint "MuratusDesk service registered"
    Return

missing_service_binary:
    MessageBox MB_ICONSTOP|MB_OK "MuratusDesk service files are missing from the installer package. The installation will be aborted." /SD IDOK
    Abort
FunctionEnd

Function FailUnattendedUpgrade
    DetailPrint "Service upgrade is incomplete. Open 'MuratusDesk Service Repair' from the Start menu, or run $INSTDIR\${REPAIR_FILENAME}."
    MessageBox MB_ICONSTOP|MB_OK "Servis guncellemesi tamamlanamadi. Baslat menusunden 'MuratusDesk Service Repair' kisayolunu acin ve yonetici izni verin. Su dosyayi da calistirabilirsiniz:$\r$\n$INSTDIR\${REPAIR_FILENAME}" /SD IDOK
    StrCpy $InstallFailureCode 42
    SetErrorLevel 42
    Abort
FunctionEnd

Function VerifyUnattendedUpgrade
    ; Migration can enable a legacy installation. An existing opt-in must also
    ; be verified if the migration unexpectedly lost that preference.
    ${If} ${RunningX64}
        SetRegView 64
    ${EndIf}
    ReadRegDWORD $1 HKLM "Software\MuratusDesk\Unattended" "Enabled"
    SetRegView 32
    ${If} $1 = 1
    ${OrIf} $UnattendedBeforeInstall = 1
        ClearErrors
        ExecWait '"$INSTDIR\MuratusDesk.exe" --service-start' $0
        ${IfNot} ${Errors}
        ${AndIf} $0 = 0
            nsExec::ExecToLog '"$INSTDIR\crossdesk_service.exe" --verify-upgrade "${SERVICE_BUILD_ID}"'
            Pop $0
            StrCmp $0 "0" verified_upgrade
        ${EndIf}
        Call FailUnattendedUpgrade
    ${EndIf}
verified_upgrade:
FunctionEnd

Function un.UnregisterInstalledService
    ; Also disarm unattended startup when removal must fall back to sc.exe.
    ${If} ${RunningX64}
        SetRegView 64
    ${EndIf}
    DeleteRegKey HKLM "Software\MuratusDesk\Unattended"
    SetRegView 32
    IfFileExists "$INSTDIR\MuratusDesk.exe" 0 unregister_with_sc

    DetailPrint "Stopping MuratusDesk service"
    ExecWait '"$INSTDIR\MuratusDesk.exe" --service-stop' $0
    ${If} $0 = 0
        DetailPrint "Removing MuratusDesk service"
        ExecWait '"$INSTDIR\MuratusDesk.exe" --service-uninstall' $0
        ${If} $0 = 0
            Return
        ${EndIf}
    ${EndIf}

unregister_with_sc:
    DetailPrint "Removing MuratusDesk service via Service Control Manager"
    ExecWait '"$SYSDIR\sc.exe" stop ${PRODUCT_SERVICE_NAME}' $0
    ${If} $0 != 0
    ${AndIf} $0 != 1060
    ${AndIf} $0 != 1062
        MessageBox MB_ICONSTOP|MB_OK "Failed to stop the MuratusDesk service. Uninstall will be aborted."
        Abort
    ${EndIf}
    Sleep 1500

    ExecWait '"$SYSDIR\sc.exe" delete ${PRODUCT_SERVICE_NAME}' $0
    ${If} $0 != 0
    ${AndIf} $0 != 1060
        MessageBox MB_ICONSTOP|MB_OK "Failed to remove the MuratusDesk service. Uninstall will be aborted."
        Abort
    ${EndIf}
FunctionEnd
