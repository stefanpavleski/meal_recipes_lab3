#!/usr/bin/env bash
# Ја инсталира апликацијата на емулаторот, го вклучува дневниот потсетник,
# испраќа тест нотификација и снима screenshot од секој чекор.
# Координатите се за профилот pixel_2 (1080x1920, 420 dpi).
set -u

PKG=com.example.meal_recipes
OUT=ci-results
mkdir -p "$OUT"

shot() {
  adb exec-out screencap -p > "$OUT/$1.png"
}

adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS
adb logcat -c

adb shell am start -n "$PKG/.MainActivity"
sleep 40
shot 01_home

# Ѕвончето во AppBar -> екран „Потсетник"
adb shell input tap 767 137
sleep 4
shot 02_reminder

# Прекинувач „Дневен потсетник"
adb shell input tap 898 357
sleep 6
shot 03_reminder_enabled

# „Испрати тест нотификација"
adb shell input tap 541 759
sleep 4
shot 04_test_sent

adb shell cmd statusbar expand-notifications
sleep 3
shot 05_notification_shade

# Клик на нотификацијата -> треба да се отвори рандом рецепт
adb shell input tap 500 676
sleep 15
shot 06_after_notification_tap

adb shell dumpsys notification --noredact > "$OUT/dumpsys_notification.txt" 2>&1
adb shell dumpsys alarm > "$OUT/dumpsys_alarm.txt" 2>&1
adb logcat -d > "$OUT/logcat_full.txt" 2>&1

grep -n "$PKG" "$OUT/dumpsys_alarm.txt" | head -40 > "$OUT/alarms_for_app.txt"
grep -n -i -A12 "pkg=$PKG" "$OUT/dumpsys_notification.txt" | head -120 > "$OUT/notifications_for_app.txt"
grep -i -E "flutter|firebase|FATAL|AndroidRuntime" "$OUT/logcat_full.txt" | tail -300 > "$OUT/logcat_app.txt"
rm -f "$OUT/dumpsys_notification.txt" "$OUT/dumpsys_alarm.txt" "$OUT/logcat_full.txt"

ls -la "$OUT"
