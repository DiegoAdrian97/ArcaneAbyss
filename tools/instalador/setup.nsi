; Instalador de Arcane: Abyss (por usuario, sin permisos de administrador)
Unicode true
!include "MUI2.nsh"
!include "FileFunc.nsh"
!include "x64.nsh"
!ifndef VERSION
  !define VERSION "0.1.0"
!endif
!define APP "Arcane Abyss"
!define TITULO "Arcane: Abyss"
!define EXE "ArcaneAbyss.exe"
!define UNREG "Software\Microsoft\Windows\CurrentVersion\Uninstall\ArcaneAbyss"
Name "${TITULO}"
OutFile "${OUT}"
InstallDir "$LOCALAPPDATA\Programs\${APP}"
InstallDirRegKey HKCU "Software\ArcaneAbyss" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
SetCompressorDictSize 64
BrandingText "${TITULO} ${VERSION}"
VIProductVersion "${VERSION}.0"
VIAddVersionKey /LANG=0 "ProductName" "${TITULO}"
VIAddVersionKey /LANG=0 "FileDescription" "Instalador de ${TITULO}"
VIAddVersionKey /LANG=0 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=0 "ProductVersion" "${VERSION}"
VIAddVersionKey /LANG=0 "LegalCopyright" "Diego Adrian"
!define MUI_ICON "..\..\assets\ui\icono.ico"
!define MUI_UNICON "..\..\assets\ui\icono.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEFINISHPAGE_BITMAP "lateral.bmp"
!define MUI_UNWELCOMEFINISHPAGE_BITMAP "lateral.bmp"
!define MUI_HEADERIMAGE
!define MUI_HEADERIMAGE_BITMAP "cabecera.bmp"
!define MUI_HEADERIMAGE_RIGHT
!define MUI_WELCOMEPAGE_TITLE "${TITULO}"
!define MUI_WELCOMEPAGE_TEXT "RPG de fantasía oscura en primera persona.$\r$\n$\r$\nSe instala solo para tu usuario, no pide permisos de administrador y no necesita internet.$\r$\n$\r$\nHacé clic en Siguiente para continuar."
!define MUI_FINISHPAGE_RUN "$INSTDIR\${EXE}"
!define MUI_FINISHPAGE_RUN_TEXT "Jugar ahora"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_COMPONENTS
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Spanish"
Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "${TITULO} necesita Windows de 64 bits."
    Abort
  ${EndIf}
FunctionEnd
Section "Juego" SecJuego
  SectionIn RO
  SetOutPath "$INSTDIR"
  File "${SRC}\ArcaneAbyss.exe"
  File "${SRC}\ArcaneAbyss.pck"
  File /nonfatal "${SRC}\*.dll"
  File "/oname=LEEME.txt" "LEEME.txt"
  File "/oname=CREDITOS.md" "..\..\docs\CREDITOS.md"
  WriteUninstaller "$INSTDIR\Desinstalar.exe"
  CreateDirectory "$SMPROGRAMS\${APP}"
  CreateShortCut "$SMPROGRAMS\${APP}\${APP}.lnk" "$INSTDIR\${EXE}"
  CreateShortCut "$SMPROGRAMS\${APP}\Medir rendimiento.lnk" "$INSTDIR\${EXE}" "-- --medir"
  CreateShortCut "$SMPROGRAMS\${APP}\Desinstalar.lnk" "$INSTDIR\Desinstalar.exe"
  WriteRegStr HKCU "Software\ArcaneAbyss" "InstallDir" "$INSTDIR"
  WriteRegStr HKCU "${UNREG}" "DisplayName" "${TITULO}"
  WriteRegStr HKCU "${UNREG}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNREG}" "DisplayIcon" "$INSTDIR\${EXE}"
  WriteRegStr HKCU "${UNREG}" "Publisher" "Diego Adrian"
  WriteRegStr HKCU "${UNREG}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNREG}" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
  WriteRegDWORD HKCU "${UNREG}" "NoModify" 1
  WriteRegDWORD HKCU "${UNREG}" "NoRepair" 1
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKCU "${UNREG}" "EstimatedSize" "$0"
SectionEnd
Section "Acceso directo en el escritorio" SecEsc
  CreateShortCut "$DESKTOP\${APP}.lnk" "$INSTDIR\${EXE}"
SectionEnd
LangString D1 ${LANG_SPANISH} "El juego completo."
LangString D2 ${LANG_SPANISH} "Un ícono en el escritorio."
!insertmacro MUI_FUNCTION_DESCRIPTION_BEGIN
  !insertmacro MUI_DESCRIPTION_TEXT ${SecJuego} $(D1)
  !insertmacro MUI_DESCRIPTION_TEXT ${SecEsc} $(D2)
!insertmacro MUI_FUNCTION_DESCRIPTION_END
Section "Uninstall"
  Delete "$INSTDIR\ArcaneAbyss.exe"
  Delete "$INSTDIR\ArcaneAbyss.pck"
  Delete "$INSTDIR\*.dll"
  Delete "$INSTDIR\LEEME.txt"
  Delete "$INSTDIR\CREDITOS.md"
  Delete "$INSTDIR\Desinstalar.exe"
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\${APP}\*.lnk"
  RMDir "$SMPROGRAMS\${APP}"
  Delete "$DESKTOP\${APP}.lnk"
  DeleteRegKey HKCU "${UNREG}"
  DeleteRegKey HKCU "Software\ArcaneAbyss"
  MessageBox MB_YESNO|MB_ICONQUESTION|MB_DEFBUTTON2 "¿Borrar también tus partidas guardadas y opciones?" /SD IDNO IDNO fin
    RMDir /r "$APPDATA\ArcaneAbyss"
  fin:
SectionEnd
