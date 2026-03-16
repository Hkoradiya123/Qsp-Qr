package com.example.myapp

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.util.Base64
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class QrCodeWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.home_widget_layout)

            val intent = Intent(context, MainActivity::class.java)
            val pendingIntent = PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_IMMUTABLE)
            views.setOnClickPendingIntent(R.id.qr_code_image, pendingIntent)

            val widgetData = HomeWidgetPlugin.getData(context)
            val qrCodeString = widgetData.getString("qr_code_string", null)

            if (qrCodeString != null) {
                try {
                    val imageBytes = Base64.decode(qrCodeString, Base64.DEFAULT)
                    if (imageBytes != null) {
                        val bitmap: Bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size)
                        views.setImageViewBitmap(R.id.qr_code_image, bitmap)
                    }
                } catch (e: Exception) {
                    // Handle exception
                }
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
