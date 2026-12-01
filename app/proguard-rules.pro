# OkHttp / Firebase membawa aturan sendiri. Tambahkan aturan di sini bila perlu.

# Login Google native (Credential Manager). Tanpa ini build RELEASE (minify) bisa merusak pemuatan provider lewat refleksi.
-keep class androidx.credentials.** { *; }
-keep interface androidx.credentials.** { *; }
-keep class androidx.credentials.playservices.** { *; }
-keep class com.google.android.libraries.identity.googleid.** { *; }
-dontwarn androidx.credentials.**
-dontwarn com.google.android.libraries.identity.googleid.**
