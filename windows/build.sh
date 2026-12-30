#!/bin/sh
# Builds build/awaken.exe from Linux or WSL. With --install, copies it to the Windows account and adds it to the
# Start menu.
#
# Blood has no Linux to Windows build of its own: it only gives the LLVM code, which is compiled and
# linked here with the free MinGW-w64 libraries. Nothing from Microsoft's SDK is needed.
set -eu
cd "$(dirname "$0")"
TOOLS="${AWAKEN_TOOLS:-$HOME/.local/share/awaken-tools}"
PATH="$PATH:$HOME/.blood/bin:$TOOLS/bin"

for lib in "${MINGW_LIB:-}" /usr/x86_64-w64-mingw32/lib "$TOOLS/mingw/lib"; do
    if [ -n "$lib" ] && [ -f "$lib/crt2.o" ]; then LIB=$lib; break; fi
done
[ -n "${LIB:-}" ] || { echo "MinGW-w64 libraries not found: install mingw-w64-crt (Arch) or mingw-w64-x86-64-dev (Ubuntu)" >&2; exit 1; }

TARGET=x86_64-pc-windows-msvc
WORK=../build/windows
OUT=../build/awaken.exe
rm -rf "$WORK" "$OUT"
mkdir -p "$WORK/obj"

blood build awaken.windows.main --release --target $TARGET --emit ir -o "$WORK/ir"
FLAGS=$(sed -n 's/^cflags: //p' "$WORK/ir/MANIFEST.txt")
# FLAGS holds several words.
# shellcheck disable=SC2016
find "$WORK/ir" -name '*.ll' | xargs -P 8 -I{} sh -c \
    'clang -c '"$FLAGS"' "$1" -o "$2/$(basename "$1" .ll).obj"' _ {} "$WORK/obj"

# Two names every program using floats or a large stack frame refers to, usually given by Microsoft's
# own runtime: a mark that is never read, and the stack probe, which Windows also has in ntdll.
echo '@_fltused = global i32 0' | clang -c --target=$TARGET -Wno-override-module -x ir - -o "$WORK/obj/fltused.obj"
llvm-dlltool -m i386:x86-64 -d ntdll.def -l "$WORK/ntdll.lib"
llvm-rc /FO "$WORK/app.res" app.rc

# The MinGW-w64 libraries of Ubuntu 24.04 look for the start of the program under GNU's name for it.
lld-link /lldmingw /entry:mainCRTStartup /subsystem:windows /stack:8388608 /opt:ref /opt:safeicf \
    /alternatename:___chkstk_ms=__chkstk /alternatename:__image_base__=__ImageBase "/out:$OUT" \
    "$LIB/crt2.o" "$WORK"/obj/*.obj "$WORK/app.res" \
    "$LIB/libmingw32.a" "$LIB/libmingwex.a" "$LIB/libucrt.a" "$LIB/libkernel32.a" "$LIB/libuser32.a" \
    "$LIB/libgdi32.a" "$LIB/libadvapi32.a" "$LIB/libshell32.a" "$LIB/libdwmapi.a" "$LIB/libshcore.a" \
    "$LIB/libsynchronization.a" "$LIB/libbcrypt.a" "$LIB/libws2_32.a" "$WORK/ntdll.lib"

# The app must run on a bare Windows: any other library means something else slipped in.
llvm-readobj --coff-imports "$OUT" | sed -n 's/^  Name: //p' | tr 'A-Z' 'a-z' | sort -u > "$WORK/imports"
if grep -Evx '(kernel32|user32|gdi32|advapi32|shell32|dwmapi|shcore|ntdll|ws2_32|bcrypt|bcryptprimitives)\.dll|api-ms-win-.*\.dll' "$WORK/imports"; then
    echo "awaken.exe depends on the libraries above, which Windows may not have" >&2
    exit 1
fi
echo "Built $(cd ../build && pwd)/awaken.exe"

if [ "${1:-}" = "--install" ]; then
    # Windows programs complain when started from a Linux folder.
    cd /mnt/c
    HOME_WIN=$(cmd.exe /c "echo %LOCALAPPDATA%" | tr -d '\r')
    DEST="$(wslpath "$HOME_WIN")/Programs/awaken"
    mkdir -p "$DEST"
    if [ -f "$DEST/awaken.exe" ]; then
        "$OLDPWD/$OUT" --quit
        tries=0
        while tasklist.exe /FI "IMAGENAME eq awaken.exe" | grep -qi awaken.exe; do
            tries=$((tries + 1))
            [ $tries -lt 20 ] || { echo "awaken is still running: quit it from its menu, then try again" >&2; exit 1; }
            sleep 0.25
        done
    fi
    cp "$OLDPWD/$OUT" "$DEST/awaken.exe"
    # A shortcut opened again keeps what it had, so an older one goes first.
    powershell.exe -NoProfile -Command '
        $ErrorActionPreference = "Stop"
        $path = [Environment]::GetFolderPath("Programs") + "\awaken.lnk"
        if (Test-Path $path) { Remove-Item $path }
        $link = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
        $link.TargetPath = "$env:LOCALAPPDATA\Programs\awaken\awaken.exe"
        $link.WorkingDirectory = "$env:LOCALAPPDATA\Programs\awaken"
        $link.Save()'
    echo "Installed in $HOME_WIN\\Programs\\awaken\\awaken.exe, and in the Start menu"
fi
