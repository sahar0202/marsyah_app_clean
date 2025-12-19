#!/bin/bash
echo "=== Marsyah Build Validation, Auto-Fix, Build, Diagnosis, Parallel Multi-Device Push & Logging ==="

LOGFILE="marsyah_build.log"
NDK_PATH="$HOME/.buildozer/android/platform/android-ndk-r25b-linux"
PKG_PATH="$HOME/.buildozer/android/packages"
SPEC="$HOME/marsyah_app/buildozer.spec"
PACKAGE_NAME="org.marsyah.marsyah"

# 1. Validasi environment
if [[ -n "$VIRTUAL_ENV" ]]; then
  echo "[OK] Virtualenv aktif: $VIRTUAL_ENV"
else
  echo "[WARN] Virtualenv belum aktif!"
fi

for pkg in build-essential autoconf automake libtool pkg-config; do
  dpkg -s $pkg &> /dev/null || { echo "[FIX] Menginstall $pkg..."; sudo apt-get install -y $pkg; }
done

[[ -d "$HOME/.buildozer/android/platform/android-sdk" ]] && echo "[OK] Android SDK ada" || echo "[MISSING] Android SDK tidak ditemukan"
[[ -f "$NDK_PATH/toolchains/llvm/prebuilt/linux-x86_64/bin/clang" ]] && echo "[OK] Android NDK r25b lengkap" || echo "[MISSING] Android NDK r25b tidak lengkap"

[[ -d "$PKG_PATH" ]] || { echo "[FIX] Membuat folder packages..."; mkdir -p $PKG_PATH; }
ls $PKG_PATH | grep -q Kivy && echo "[OK] Wheel Kivy tersedia" || echo "[MISSING] Wheel Kivy tidak ditemukan"

grep -q "android.ndk_path" $SPEC && echo "[OK] buildozer.spec sudah set NDK path" || echo "[MISSING] buildozer.spec belum set android.ndk_path"

echo "=== Validasi selesai ==="

# 2. Build APK
cd ~/marsyah_app || exit
buildozer android clean
buildozer android debug | tee $LOGFILE
echo "=== Build selesai. Log tersimpan di $LOGFILE ==="

# 3. Diagnosis otomatis
echo "=== Analisis log build ==="
grep -i "error" $LOGFILE | tail -n 20

grep -qi "C compiler cannot create executables" $LOGFILE && echo "[DIAGNOSIS] Compiler gagal. Cek NDK path atau paket build-essential."
grep -qi "undeclared name not builtin: long" $LOGFILE && echo "[DIAGNOSIS] Kivy recipe lama. Solusi: pakai wheel Kivy 2.2.1."
grep -qi "No such file or directory" $LOGFILE && echo "[DIAGNOSIS] Ada file hilang. Cek SDK/NDK unzip dan path."
grep -qi "failed" $LOGFILE && echo "[DIAGNOSIS] Buildozer gagal eksekusi command."

# 4. Parallel Multi-device Push & Logging
APK_PATH=$(find ~/marsyah_app/bin -name "*.apk" 2>/dev/null)
if [[ -n "$APK_PATH" ]]; then
  echo "✅ Build sukses! APK siap: $APK_PATH"
  DEVICES=$(adb devices | grep -w "device" | awk '{print $1}')
  if [[ -n "$DEVICES" ]]; then
    echo "[INFO] Deploy ke semua device secara paralel dengan logging..."
    for DEV in $DEVICES; do
      (
        DEVICE_LOG="marsyah_device_${DEV}.log"
        echo "[OK] Device: $DEV" | tee $DEVICE_LOG
        adb -s $DEV uninstall $PACKAGE_NAME 2>&1 | tee -a $DEVICE_LOG
        adb -s $DEV install -r "$APK_PATH" 2>&1 | tee -a $DEVICE_LOG
        adb -s $DEV shell monkey -p $PACKAGE_NAME -c android.intent.category.LAUNCHER 1 2>&1 | tee -a $DEVICE_LOG
        echo "🚀 Marsyah sudah diluncurkan di $DEV!" | tee -a $DEVICE_LOG
      ) &
    done
    wait
    echo "=== Semua device selesai deploy & launch. Log per device tersimpan ==="
  else
    echo "[WARN] Tidak ada device Android terdeteksi. Mencoba restart adb server..."
    adb kill-server
    adb start-server
    sleep 3
    DEVICES=$(adb devices | grep -w "device" | awk '{print $1}')
    if [[ -n "$DEVICES" ]]; then
      for DEV in $DEVICES; do
        (
          DEVICE_LOG="marsyah_device_${DEV}.log"
          echo "[OK] Device: $DEV" | tee $DEVICE_LOG
          adb -s $DEV uninstall $PACKAGE_NAME 2>&1 | tee -a $DEVICE_LOG
          adb -s $DEV install -r "$APK_PATH" 2>&1 | tee -a $DEVICE_LOG
          adb -s $DEV shell monkey -p $PACKAGE_NAME -c android.intent.category.LAUNCHER 1 2>&1 | tee -a $DEVICE_LOG
          echo "🚀 Marsyah sudah diluncurkan di $DEV!" | tee -a $DEVICE_LOG
        ) &
      done
      wait
      echo "=== Semua device selesai deploy & launch setelah restart adb. Log per device tersimpan ==="
    else
      echo "❌ Device tetap tidak terdeteksi. Hubungkan device lalu jalankan: adb install -r $APK_PATH"
    fi
  fi
else
  echo "❌ Build gagal. Cek diagnosis di atas dan log lengkap di $LOGFILE"
fi

echo "=== Workflow selesai ==="

# 5. Summary Aggregator
echo "=== Membuat ringkasan log per device ==="
SUMMARY="marsyah_deploy_summary.log"
echo "=== Ringkasan Deploy Marsyah ($(date)) ===" > $SUMMARY

for DEVICE_LOG in marsyah_device_*.log; do
  if [[ -f "$DEVICE_LOG" ]]; then
    echo "--- $DEVICE_LOG ---" >> $SUMMARY
    grep -E "OK|APK|🚀|ERROR|WARN|INFO" "$DEVICE_LOG" >> $SUMMARY
    echo "" >> $SUMMARY
  fi
done

echo "✅ Ringkasan deploy tersimpan di $SUMMARY"
