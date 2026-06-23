# Keep Flutter classes
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep our notification service
-keep class com.misraklabs.notifibooks.NotificationService { *; }
-keep class com.misraklabs.notifibooks.MainActivity { *; }

# Keep notification listener service
-keep public class * extends android.service.notification.NotificationListenerService

# Keep method channel related
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable

# Keep Google Play Core (deferred components)
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# Keep background service
-keep class id.flutter.flutter_background_service.** { *; }
-dontwarn id.flutter.flutter_background_service.**
