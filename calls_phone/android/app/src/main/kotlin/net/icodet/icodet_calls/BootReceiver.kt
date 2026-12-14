package net.icodet.icodet_calls

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) CallService.start(context)
    }
}

// SUMMARY
// Starts the call service again after the phone restarts, if it is paired with a main till.
