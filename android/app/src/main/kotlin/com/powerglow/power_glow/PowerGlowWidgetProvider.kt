package com.powerglow.power_glow

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class PowerGlowWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val batteryLevel = widgetData.getString("battery_level", "—") ?: "—"
        val themeName    = widgetData.getString("theme_name", "PowerGlow") ?: "PowerGlow"
        val isCharging   = widgetData.getBoolean("is_charging", false)

        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.power_glow_widget).apply {
                setTextViewText(R.id.widget_battery, batteryLevel)
                setTextViewText(R.id.widget_theme,   themeName)
                setViewVisibility(
                    R.id.widget_bolt,
                    if (isCharging) android.view.View.VISIBLE else android.view.View.GONE
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
