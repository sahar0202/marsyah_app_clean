#!/bin/bash
echo "=== Marsyah Build Validation ==="

# 1. Cek Python venv
if [[ -n "$VIRTUAL_ENV" ]]; then
  echo "[OK] Virtualenv aktif: $VIRTUAL_ENV"
else
  echo "[WARN] Virtualenv belum aktif!"
fi

# 2. Cek paket build essentials
for pkg in build-essential autoconf automake libtool pkg-config; do
  dpkg -s $pkg &> /dev/null
  if [[ $? -eq 0 ]]; then
    echo "[OK] $pkg terpasang"
  else
    echo "[MISSING] $pkg belum terpasang"
  fi
done

# 3. Cek SDK
if [[ -d "$HOME/.buildozer/android/platform/android-sdk" ]]; then
  echo "[OK] Android SDK ada"
else
  echo "[MISSING] Android SDK tidak ditemukan"
fi

# 4. Cek NDK r25b
NDK_PATH="$HOME/.buildozer/android/platform/android-ndk-r25b-linux"
if [[ -f "$NDK_PATH/toolchains/llvm/prebuilt/linux-x86_64/bin/clang" ]]; then
  echo "[OK] Android NDK r25b lengkap"
else
  echo "[MISSING] Android NDK r25b tidak lengkap"
fi

# 5. Cek wheel Kivy
if ls $HOME/.buildozer/android/packages/ | grep -q Kivy; then
  echo "[OK] Wheel Kivy tersedia di packages/"
else
  echo "[MISSING] Wheel Kivy tidak ditemukan di packages/"
fi

# 6. Cek buildozer.spec
SPEC="$HOME/marsyah_app/buildozer.spec"
if grep -q "android.ndk_path" $SPEC; then
  echo "[OK] buildozer.spec sudah set NDK path"
else
  echo "[MISSING] buildozer.spec belum set android.ndk_path"
fi

echo "=== Validasi selesai ==="
