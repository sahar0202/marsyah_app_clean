[app]
title = Marsyah
package.name = marsyah
package.domain = org.marsyah
source.dir = .
source.include_exts = py,png,jpg,kv,atlas
version = 0.1.0

requirements = python3,kivy,requests,pyjnius
android.whitelist = pyjnius
p4a.whitelist_requirements = kivy.pyjnius
p4a.local_recipes = /home/sahar/.buildozer/android/local_recipes
exclude_patterns = tests, test_*.py

android.api = 31
android.minapi = 21
android.ndk_path = /home/sahar/.buildozer/android/platform/android-ndk-r25b-linux

log_level = 2
