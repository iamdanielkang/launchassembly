package com.launchassembly.crm

import android.app.Application
import dev.hotwire.navigation.config.Hotwire
import dev.hotwire.navigation.config.PathConfiguration

class LaunchAssemblyApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        configureHotwire()
    }

    private fun configureHotwire() {
        Hotwire.config.debugLoggingEnabled = BuildConfig.DEBUG
        Hotwire.config.userAgentPrefix = "LaunchAssembly/"

        // Load path configuration from bundled asset and remote server
        Hotwire.loadPathConfiguration(
            context = this,
            location = PathConfiguration.Location(
                assetFilePath = "json/path-configuration.json",
                remoteFileUrl = "${BASE_URL}/hotwire_native/v1/android/path_configuration"
            )
        )
    }

    companion object {
        // Change this to your production URL for release builds
        const val BASE_URL = "http://10.0.2.2:3000"
    }
}
