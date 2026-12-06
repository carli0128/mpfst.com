echo "== $(date -u +%H:%M:%S) old pod CLI tools:"; for b in pdftotext pdftoppm ffmpeg ffprobe convert magick tesseract sox node python3 rsync git; do printf "%s=%s " $b "$(command -v $b >/dev/null && echo yes || echo NO)"; done; echo
dpkg -l poppler-utils 2>/dev/null | tail -1 | cut -c1-80
echo "== old pod: packages installed by hand (dpkg log installs, last 15, excluding nvidia/libc):"; grep -h ' install ' /var/log/dpkg.log* 2>/dev/null | grep -vE 'nvidia|libc|<none>' | awk '{print $1, $4}' | sort -u | tail -15
echo "== old pod pip packages of note:"; python3 -m pip list 2>/dev/null | grep -iE 'pymupdf|pypdf|pdfplumber|poppler' 
echo "== OLDPDF DONE"
