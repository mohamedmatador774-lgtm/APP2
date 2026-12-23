# Keep MLKit barcode scanner registrars and classes from R8 full-mode stripping
-keep class * implements com.google.firebase.components.ComponentRegistrar {
    <init>(...);
    <methods>;
}
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.libraries.barhopper.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_barcode_bundled.** { *; }
-keep class dev.steenbakker.mobile_scanner.** { *; }
