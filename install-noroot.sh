#!/bin/bash
# LibreOffice 6.4.7.2 aarch64 - No-root portable install
# For: Kylin Linux Advanced Server V10 (aarch64, glibc 2.28)
# Includes all dependencies - one-shot offline install

set -e

echo "=========================================="
echo " LibreOffice 6.4.7.2 Portable Install"
echo " (No root required)"
echo "=========================================="

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_DIR="$HOME/libreoffice"

echo ""
echo "[1/5] Creating install directory: $INSTALL_DIR"
rm -rf "$INSTALL_DIR"
mkdir -p "$INSTALL_DIR"

echo "[2/5] Extracting LibreOffice RPM packages..."
cd "$SCRIPT_DIR"
for rpm in *.rpm; do
    echo "  $rpm"
    rpm2cpio "$rpm" | (cd "$INSTALL_DIR" && cpio -idm 2>/dev/null)
done

echo "[3/5] Extracting dependency libraries..."
if [ -d "$SCRIPT_DIR/deps" ]; then
    for rpm in deps/*.rpm; do
        echo "  $(basename $rpm)"
        rpm2cpio "$rpm" | (cd "$INSTALL_DIR" && cpio -idm 2>/dev/null)
    done
fi

echo "[4/5] Creating launcher script..."
cat > "$INSTALL_DIR/libreoffice.sh" << 'LAUNCHER'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LO_DIR="$SCRIPT_DIR/usr/lib64/libreoffice"
if [ ! -d "$LO_DIR" ]; then
    LO_DIR="$SCRIPT_DIR/usr/lib/libreoffice"
fi

# Set library search paths for all bundled dependencies
export LD_LIBRARY_PATH="$SCRIPT_DIR/usr/lib64:$SCRIPT_DIR/usr/lib:$SCRIPT_DIR/usr/lib64/nss:$SCRIPT_DIR/usr/lib64/mesa:$SCRIPT_DIR/lib64:$LO_DIR/program:${LD_LIBRARY_PATH}"
export XDG_DATA_DIRS="$SCRIPT_DIR/usr/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
export URE_BOOTSTRAP="file://$LO_DIR/program/fundamentalrc"
export FONTCONFIG_PATH="$SCRIPT_DIR/usr/share/fontconfig"

exec "$LO_DIR/program/soffice" "$@"
LAUNCHER
chmod +x "$INSTALL_DIR/libreoffice.sh"

# Create shortcut aliases
cat > "$INSTALL_DIR/doc2docx.sh" << 'CONVERTER'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ $# -eq 0 ]; then
    echo "Usage: $0 <file.doc> [file2.doc ...]"
    echo "       $0 *.doc"
    echo "       $0 --outdir /output/path file.doc"
    exit 1
fi

OUTDIR="."
if [ "$1" = "--outdir" ]; then
    OUTDIR="$2"
    shift 2
fi

"$SCRIPT_DIR/libreoffice.sh" --headless --convert-to docx --outdir "$OUTDIR" "$@"
CONVERTER
chmod +x "$INSTALL_DIR/doc2docx.sh"

echo "[5/5] Verifying..."
if [ -f "$INSTALL_DIR/usr/lib64/libreoffice/program/soffice" ]; then
    echo ""
    echo "[OK] Installation successful!"
    echo ""
    echo "=========================================="
    echo " Commands:"
    echo ""
    echo "  # Check version"
    echo "  ~/libreoffice/libreoffice.sh --version"
    echo ""
    echo "  # Convert doc to docx"
    echo "  ~/libreoffice/doc2docx.sh input.doc"
    echo "  ~/libreoffice/doc2docx.sh *.doc"
    echo "  ~/libreoffice/doc2docx.sh --outdir /output *.doc"
    echo ""
    echo "  # General usage"
    echo "  ~/libreoffice/libreoffice.sh --headless --convert-to pdf input.docx"
    echo ""
    echo " Add to PATH (optional):"
    echo "  echo 'export PATH=\"$INSTALL_DIR:\$PATH\"' >> ~/.bashrc"
    echo "  source ~/.bashrc"
    echo "=========================================="
else
    echo "[ERROR] soffice not found. Checking paths..."
    find "$INSTALL_DIR" -name "soffice" -type f 2>/dev/null
fi
