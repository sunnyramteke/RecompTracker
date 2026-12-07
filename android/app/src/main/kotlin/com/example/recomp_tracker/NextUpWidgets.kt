package com.example.recomp_tracker

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

// Home-screen widget (US-48). Data is written by lib/widget/home_widget_sync.dart.

private fun launch(context: Context, data: SharedPreferences): PendingIntent =
    HomeWidgetLaunchIntent.getActivity(
        context,
        MainActivity::class.java,
        Uri.parse(data.getString("uri", null) ?: "recomp://app/today"),
    )

private fun logCigarette(context: Context): PendingIntent =
    HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("recomp://log-cigarette"))

private fun RemoteViews.nextUp(context: Context, data: SharedPreferences) {
    setTextViewText(R.id.title, data.getString("title", null) ?: "Open Recomp Tracker")
    setTextViewText(R.id.time, data.getString("time", null) ?: "")
    setOnClickPendingIntent(R.id.root, launch(context, data))
}

class NextUpSmallWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val views = RemoteViews(context.packageName, R.layout.widget_small).apply {
            nextUp(context, widgetData)
            setTextViewText(R.id.action, widgetData.getString("action", null) ?: "Log cigarette")
            setOnClickPendingIntent(
                R.id.action,
                if (widgetData.getBoolean("action_log", true)) logCigarette(context)
                else launch(context, widgetData),
            )
        }
        appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, views) }
    }
}

class NextUpMediumWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val views = RemoteViews(context.packageName, R.layout.widget_medium).apply {
            nextUp(context, widgetData)
            for ((text, bar, key) in listOf(
                Triple(R.id.protein, R.id.protein_bar, "protein"),
                Triple(R.id.steps, R.id.steps_bar, "steps"),
                Triple(R.id.water, R.id.water_bar, "water"),
            )) {
                setTextViewText(text, widgetData.getString(key, null) ?: "")
                setProgressBar(bar, 100, widgetData.getInt("${key}_pct", 0), false)
            }
            setTextViewText(R.id.cigarettes, widgetData.getString("cigarettes", null) ?: "")
            setOnClickPendingIntent(R.id.action, logCigarette(context))
        }
        appWidgetIds.forEach { appWidgetManager.updateAppWidget(it, views) }
    }
}
