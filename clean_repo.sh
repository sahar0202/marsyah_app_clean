#!/bin/bash
# clean_repo.sh
# Script untuk membersihkan repo Marsyah dari file besar (SDK/NDK, toolchains, dll)

echo "[1/4] Membuat .gitignore..."
cat > .gitignore << 'EOF'
# Buildozer & Android SDK/NDK
.buildozer/
.toolchains/
bin/
*.zip
*.so
*.dll
*.exe

# Python cache
__pycache__/
*.pyc
*.pyo

# Virtualenv
venv*/
EOF

echo "[2/4] Hapus file besar dari index Git..."
git rm -r --cached .buildozer
git rm -r --cached .toolchains
git rm --cached cmdline-tools.zip

echo "[3/4] Commit perubahan..."
git add .gitignore
git commit -m "Remove large files and add .gitignore"

echo "[4/4] Push ulang ke GitHub..."
git push -u origin main

echo "=== Repo Marsyah sudah bersih dan dipush ulang ==="
