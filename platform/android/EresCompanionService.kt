package ai.eres.eres

import android.animation.ValueAnimator
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.IBinder
import android.provider.Settings
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView
import androidx.core.app.NotificationCompat

class EresCompanionService : Service() {
    private var windowManager: WindowManager? = null
    private var islandView: View? = null
    private var layoutParams: WindowManager.LayoutParams? = null
    private var statusLabel: TextView? = null
    private var statusText: String = "Tayyor"
    private var pulseAnimator: ValueAnimator? = null

    companion object {
        const val ACTION_STOP = "ai.eres.eres.action.STOP_COMPANION"
        const val ACTION_REFRESH = "ai.eres.eres.action.REFRESH_COMPANION"
        const val ACTION_UPDATE = "ai.eres.eres.action.UPDATE_COMPANION"
        const val EXTRA_STATUS = "status"
        private const val CHANNEL_ID = "eres_companion"
        private const val NOTIFICATION_ID = 4102
        @Volatile var isRunning: Boolean = false
            private set
    }

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> {
                stopForeground(true)
                stopSelf()
                return START_NOT_STICKY
            }
            ACTION_REFRESH -> {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)) showIsland()
                return START_STICKY
            }
            ACTION_UPDATE -> {
                statusText = intent.getStringExtra(EXTRA_STATUS)?.take(60) ?: statusText
                statusLabel?.text = "ERES  •  $statusText"
                (getSystemService(NOTIFICATION_SERVICE) as NotificationManager).notify(NOTIFICATION_ID, buildNotification())
                return START_STICKY
            }
        }

        val notification = buildNotification()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        isRunning = true
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(this)) {
            showIsland()
        } else {
            removeIsland()
        }
        return START_STICKY
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "ERES Live Island",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "ERES user-started assistant companion status"
                setShowBadge(false)
            }
            (getSystemService(NOTIFICATION_SERVICE) as NotificationManager).createNotificationChannel(channel)
        }
    }

    private fun buildNotification(): Notification {
        val openIntent = packageManager.getLaunchIntentForPackage(packageName)
        val openPending = openIntent?.let {
            PendingIntent.getActivity(this, 4103, it, PendingIntent.FLAG_UPDATE_CURRENT or immutableFlag())
        }
        val stopIntent = Intent(this, EresCompanionService::class.java).setAction(ACTION_STOP)
        val stopPending = PendingIntent.getService(this, 4104, stopIntent, PendingIntent.FLAG_UPDATE_CURRENT or immutableFlag())
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle("ERES faol")
            .setContentText("Live Island · $statusText")
            .setCategory(Notification.CATEGORY_SERVICE)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setContentIntent(openPending)
            .addAction(android.R.drawable.ic_media_pause, "To‘xtatish", stopPending)
            .build()
    }

    private fun immutableFlag(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0

    private fun showIsland() {
        if (islandView != null || Build.VERSION.SDK_INT < Build.VERSION_CODES.O || !Settings.canDrawOverlays(this)) return
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(18, 10, 12, 10)
            background = GradientDrawable().apply {
                setColor(0xF016202C.toInt())
                cornerRadius = 48f
                setStroke(1, 0xFF477DA8.toInt())
            }
            elevation = 14f
        }
        val orb = TextView(this).apply {
            text = "●"
            textSize = 21f
            setTextColor(0xFF75C4FF.toInt())
            setPadding(0, 0, 10, 0)
        }
        val label = TextView(this).apply {
            text = "ERES  •  $statusText"
            textSize = 13f
            setTextColor(0xFFFFFFFF.toInt())
            typeface = Typeface.DEFAULT_BOLD
        }
        val close = TextView(this).apply {
            text = "×"
            textSize = 22f
            setTextColor(0xFFB8C8D8.toInt())
            setPadding(18, 0, 2, 0)
            setOnClickListener { removeIsland() }
            contentDescription = "Live Island panelini yopish"
        }
        statusLabel = label
        root.addView(orb)
        pulseAnimator?.cancel()
        pulseAnimator = ValueAnimator.ofFloat(0.72f, 1.0f).apply {
            duration = 1050
            repeatMode = ValueAnimator.REVERSE
            repeatCount = ValueAnimator.INFINITE
            addUpdateListener { animation ->
                val scale = animation.animatedValue as Float
                orb.scaleX = scale
                orb.scaleY = scale
                orb.alpha = 0.68f + (scale - 0.72f) * 0.9f
            }
            start()
        }
        root.addView(label)
        root.addView(close)

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            y = (resources.displayMetrics.density * 24).toInt()
        }
        root.setOnTouchListener(DragListener(params))
        try {
            windowManager?.addView(root, params)
            islandView = root
            layoutParams = params
        } catch (_: Exception) {
            islandView = null
            layoutParams = null
        }
    }

    private fun removeIsland() {
        pulseAnimator?.cancel()
        pulseAnimator = null
        val view = islandView ?: return
        try { windowManager?.removeView(view) } catch (_: Exception) { }
        islandView = null
        layoutParams = null
        statusLabel = null
    }

    private inner class DragListener(private val params: WindowManager.LayoutParams) : View.OnTouchListener {
        private var startX = 0
        private var startY = 0
        private var touchX = 0f
        private var touchY = 0f
        private var moved = false
        override fun onTouch(view: View, event: MotionEvent): Boolean {
            when (event.action) {
                MotionEvent.ACTION_DOWN -> {
                    startX = params.x
                    startY = params.y
                    touchX = event.rawX
                    touchY = event.rawY
                    moved = false
                    return true
                }
                MotionEvent.ACTION_MOVE -> {
                    if (kotlin.math.abs(event.rawX - touchX) > 8 || kotlin.math.abs(event.rawY - touchY) > 8) moved = true
                    params.x = startX + (event.rawX - touchX).toInt()
                    params.y = startY + (event.rawY - touchY).toInt()
                    try { windowManager?.updateViewLayout(view, params) } catch (_: Exception) { }
                    return true
                }
                MotionEvent.ACTION_UP -> {
                    if (!moved) {
                        val launch = packageManager.getLaunchIntentForPackage(packageName)
                        launch?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                        if (launch != null) startActivity(launch)
                    }
                    return true
                }
            }
            return false
        }
    }

    override fun onDestroy() {
        pulseAnimator?.cancel()
        pulseAnimator = null
        removeIsland()
        isRunning = false
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null
}
