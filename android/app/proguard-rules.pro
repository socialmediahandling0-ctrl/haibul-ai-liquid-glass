# Flutter & R8/ProGuard production rules for HAIBUL AI
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep MainActivity MethodChannel entry points
-keep class com.haibul.haibul_ai.MainActivity { *; }

# Suppress optional missing annotation warnings from AndroidX
-dontwarn io.flutter.embedding.**
-dontwarn com.google.errorprone.annotations.**
