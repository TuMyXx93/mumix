# Keep app entry point
-keep class com.numix.app.MainActivity { *; }

# Keep Flutter plugin registration & shared_preferences_android Pigeon bridges
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }
-keep class io.flutter.plugins.sharedpreferences.** { *; }

# Optional Google Play Core deferred-components classes are not used by Numix
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
-dontwarn com.google.errorprone.annotations.**
