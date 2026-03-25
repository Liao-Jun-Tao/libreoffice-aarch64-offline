#!/bin/bash
# LibreOffice 6.4.7.2 aarch64 offline installer
# For: Kylin Linux Advanced Server V10 (aarch64, glibc 2.28)
# Source: AlmaLinux 8.10 AppStream

set -e

echo "=========================================="
echo " LibreOffice 6.4.7.2 Offline Installer"
echo " Target: Kylin V10 aarch64"
echo "=========================================="

# Check architecture
ARCH=$(uname -m)
if [ "$ARCH" != "aarch64" ]; then
    echo "[ERROR] This package is for aarch64, but your system is $ARCH"
    exit 1
fi

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "[ERROR] Please run as root: sudo bash install.sh"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo ""
echo "[1/3] Installing RPM packages..."
rpm -Uvh --force --nodeps *.rpm 2>&1 || {
    echo "[WARN] Some packages may have dependency issues, trying yum localinstall..."
    yum localinstall -y *.rpm 2>&1 || {
        echo "[WARN] yum failed, trying dnf..."
        dnf localinstall -y --disablerepo=* *.rpm 2>&1
    }
}

echo ""
echo "[2/3] Verifying installation..."
if command -v libreoffice &>/dev/null; then
    echo "[OK] LibreOffice found at: $(which libreoffice)"
    libreoffice --version 2>/dev/null || echo "[INFO] Version check may require display"
else
    echo "[INFO] Checking alternative paths..."
    for p in /usr/bin/libreoffice /usr/lib64/libreoffice/program/soffice; do
        if [ -f "$p" ]; then
            echo "[OK] Found: $p"
            break
        fi
    done
fi

echo ""
echo "[3/3] Installation complete!"
echo ""
echo "Usage:"
echo "  libreoffice --writer    # Word processor"
echo "  libreoffice --calc      # Spreadsheet"
echo "  libreoffice --impress   # Presentations"
echo "  libreoffice --headless --convert-to pdf input.docx  # CLI convert"
echo ""
echo "=========================================="
