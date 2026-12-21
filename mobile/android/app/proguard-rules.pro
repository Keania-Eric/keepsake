# OkHttp (used by the Paystack SDK) picks a TLS provider at run time and
# refers to optional ones the app doesn't ship (square.github.io/okhttp,
# "R8 / ProGuard"). SLF4J falls back to no logging without a binder.
-dontwarn org.bouncycastle.jsse.**
-dontwarn org.conscrypt.**
-dontwarn org.openjsse.**
-dontwarn org.slf4j.impl.StaticLoggerBinder
