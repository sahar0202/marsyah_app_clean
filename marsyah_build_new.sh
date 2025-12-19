#!/bin/bash
# marsyah_build.sh
# Script otomatis untuk build Marsyah APK di WSL dengan Buildozer

# === 1. Persiapan Environment ===
echo "[1/6] Update & install dependencies..."
sudo apt update && sudo apt upgrade -y
sudo apt install -y python3-pip python3-venv git unzip openjdk-17-jdk \
    zlib1g-dev libncurses5-dev libgdbm-dev libnss3-dev libssl-dev \
    libreadline-dev libffi-dev curl build-essential

# === 2. Buat Virtual Environment ===
echo "[2/6] Membuat virtual environment..."
python3 -m venv venv_marsyah
source venv_marsyah/bin/activate

# === 3. Install Buildozer & Kivy ===
echo "[3/6] Install Buildozer & Kivy..."
pip install --upgrade pip cython==0.29.36
pip install buildozer kivy pyjnius requests

# === 4. Clone Project Marsyah ===
echo "[4/6] Clone project Marsyah..."
if [ ! -d "marsyah_app" ]; then
    git clone https://github.com/username/marsyah_app.git
fi
cd marsyah_app

# === 5. Generate Buildozer Spec ===
echo "[5/6] Generate buildozer.spec..."
if [ ! -f "buildozer.spec" ]; then
    buildozer init
    # Patch buildozer.spec sesuai Marsyah
    sed -i 's/title = My Application/title = Marsyah/g' buildozer.spec
    sed -i 's/package.name = myapp/package.name = marsyah/g' buildozer.spec
    sed -i 's/package.domain = org.test/package.domain = com.marsyah/g' buildozer.spec
    sed -i 's/source.include_exts = py,png,jpg,kv,atlas/source.include_exts = py,kv,json,yaml,png,jpg/g' buildozer.spec
    sed -i 's/requirements = python3,kivy/requirements = python3,kivy,requests,pyjnius/g' buildozer.spec
    sed -i 's/# (str) Application versioning (method 1)/version = 0.1.0/g' buildozer.spec
fi

# === 6. Build APK ===
echo "[6/6] Build APK Marsyah..."
buildozer android debug

echo "=== Build selesai ==="
echo "APK Marsyah tersedia di: bin/Marsyah-0.1.0-debug.apk"
