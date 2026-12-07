# Android Native Study Reminder & Permission Test Checklist

Because Flutter `MethodChannel` unit tests mock the Android platform layer, run this native verification checklist on a physical Android device or Android Emulator before release.

**Package ID:** `com.daisiesanddrills.bloom_lpt`  
**Receiver:** `com.daisiesanddrills.bloom_lpt.BloomReminderReceiver`  
**Broadcast Action:** `com.daisiesanddrills.bloom_lpt.ACTION_FIRE_DAILY_REMINDER`

---

## Test Matrix

| # | Scenario | Target OS | Steps | Expected Result |
| --- | --- | --- | --- | --- |
| 1 | **Stage 8 — Enable Reminder (Granted)** | Android 13+ (API 33+) | Fresh install → complete onboarding + 4-step spotlight → tap **Enable Reminder** → tap **Allow** on Android system prompt. | Daily Study Reminder turns ON at `7:00 PM` (preferred time); alarm registered in `AlarmManager`; no other categories enabled. |
| 2 | **Stage 8 — Not Now** | Android 13+ & ≤ 12 | Fresh install → complete/skip spotlight → tap **Not Now**. | No OS permission prompt shown; no alarm scheduled; goes straight to Home Dashboard; prompt never appears again on relaunch. |
| 3 | **Stage 8 — Denied → Permanently Denied** | Android 13+ | Tap **Enable Reminder** → tap **Don't allow** → open Settings → tap **Allow** → tap **Don't allow** again. | After second denial, Settings switches action from **Allow** to **Open Android Settings** and stops invoking `requestPermissions`. |
| 4 | **Android ≤ 12 (Enabled at OS level)** | Android 10–12 (API 29–32) | Fresh install → finish/skip spotlight → tap **Enable Reminder**. | Stage 8 appears; no runtime permission dialog is shown; Daily Study Reminder turns ON and schedules at `7:00 PM`. |
| 5 | **Android ≤ 12 (App-Level Blocked)** | Android 10–12 | Disable app notifications in Android System Settings → launch Bloom LPT → open **Settings → Notifications & Study Reminders**. | Shows **Blocked** + **Open Android Settings**; tapping **Enable Reminder** or toggle NEVER invokes a runtime dialog and directs user to Android Settings. |
| 6 | **Permission Revocation & Preference Preservation** | Android 13+ & ≤ 12 | Enable Daily Study Reminder (e.g., `8:15 PM`) → leave app → revoke notifications in Android Settings → return to Bloom LPT → open Settings. | `studyRemindersEnabled` stays ON and `8:15 PM` is preserved; Settings shows **Paused — Notifications Off in Android Settings** + **Open Android Settings**; pending alarm is cancelled; **Send Test Pop-up** is hidden; zero re-prompt on app resume. |
| 7 | **Permission Restoration (Enabled vs. Disabled)** | Android 13+ & ≤ 12 | (A) With reminder ON + paused, re-enable notifications in Android Settings and return to app. (B) Turn reminder OFF, revoke OS permission, re-enable OS permission, return to app. | (A) Alarm immediately resumes for `8:15 PM`. (B) Reminder remains OFF and no alarm is scheduled. |
| 8 | **Alarm Delivery & Duplicate Prevention** | Android 13+ & ≤ 12 | Enable reminder → change preferred time twice → force-stop & reopen app → inspect `dumpsys alarm`. | Only **one** `PendingIntent` (`ACTION_FIRE_DAILY_REMINDER`) exists in `AlarmManager`; heads-up notification displays when triggered and chains tomorrow's alarm. |
| 9 | **Reboot & Time Change Restoration** | Android 13+ & ≤ 12 | Enable reminder → reboot device (or broadcast `BOOT_COMPLETED` / `TIME_SET`). Repeat with permission revoked. | With permission granted + enabled: alarm is restored. With permission revoked or reminder disabled: no alarm is scheduled and no notification fires. |

---

## Helpful `adb` Verification Commands

```powershell
# 1. Inspect scheduled alarms for Bloom LPT (verify single PendingIntent, no duplicates)
adb shell dumpsys alarm | Select-String "bloom_lpt"

# 2. Fire the daily reminder broadcast directly to verify heads-up delivery & permission guard
adb shell am broadcast -a com.daisiesanddrills.bloom_lpt.ACTION_FIRE_DAILY_REMINDER -n com.daisiesanddrills.bloom_lpt/.BloomReminderReceiver

# 3. Simulate device reboot restoration
adb shell am broadcast -a android.intent.action.BOOT_COMPLETED -n com.daisiesanddrills.bloom_lpt/.BloomReminderReceiver

# 4. Revoke / grant POST_NOTIFICATIONS on Android 13+
adb shell pm revoke com.daisiesanddrills.bloom_lpt android.permission.POST_NOTIFICATIONS
adb shell pm grant com.daisiesanddrills.bloom_lpt android.permission.POST_NOTIFICATIONS

# 5. Inspect native SharedPreferences (bloom_reminder_prefs.xml) on debuggable builds
adb shell run-as com.daisiesanddrills.bloom_lpt cat shared_prefs/bloom_reminder_prefs.xml
```
