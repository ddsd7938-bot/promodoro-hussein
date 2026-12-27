package com.husseinali.pomodoro.promodoro_hussein

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent

class FocusBlockerService : AccessibilityService() {
    private var lastTriggerMs = 0L
    private var lastBlockedPkg = ""

    private val protectedSystemPackages = setOf(
        "com.android.systemui",
        "android",
        "com.android.dialer",
        "com.google.android.dialer",
        "com.samsung.android.dialer",
        "com.android.incallui",
        "com.android.phone"
    )

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return
        if (event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) return

        val pkg = event.packageName?.toString() ?: return
        if (pkg == applicationContext.packageName) return
        if (protectedSystemPackages.contains(pkg)) return

        if (!FocusBlockerPrefs.isCurrentlyLocked(this)) return

        val blockedSet = FocusBlockerPrefs.getLockedPackages(this)
        if (!blockedSet.contains(pkg)) return

        val now = System.currentTimeMillis()
        if (pkg == lastBlockedPkg && (now - lastTriggerMs) < 900L) {
            return
        }
        lastTriggerMs = now
        lastBlockedPkg = pkg

        FocusBlockerPrefs.incrementAttempts(this)
        performGlobalAction(GLOBAL_ACTION_HOME)

        val lockIntent = Intent(this, LockOverlayActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("blocked_package", pkg)
            putExtra("end_ms", FocusBlockerPrefs.getEndMs(this@FocusBlockerService))
            putExtra("owner_name", FocusBlockerPrefs.getOwnerName(this@FocusBlockerService))
        }
        startActivity(lockIntent)
    }

    override fun onInterrupt() {}
}
