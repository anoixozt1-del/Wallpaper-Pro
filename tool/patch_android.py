import os, re
app = "android/app"
gp = None
for n in ("build.gradle.kts", "build.gradle"):
    if os.path.exists(f"{app}/{n}"):
        gp = f"{app}/{n}"; break
s = open(gp).read()
kts = gp.endswith(".kts")
s = re.sub(r"compileSdk(Version)?\s*=?\s*flutter\.compileSdkVersion", "compileSdk = 36" if kts else "compileSdkVersion 36", s)
s = re.sub(r"minSdk(Version)?\s*=?\s*flutter\.minSdkVersion", "minSdk = 30" if kts else "minSdkVersion 30", s)
s = re.sub(r"targetSdk(Version)?\s*=?\s*flutter\.targetSdkVersion", "targetSdk = 36" if kts else "targetSdkVersion 36", s)
ndk = '        ndk { abiFilters += listOf("arm64-v8a") }\n' if kts else "        ndk { abiFilters 'arm64-v8a' }\n"
s = re.sub(r"(defaultConfig\s*\{\n)", lambda m: m.group(1) + ndk, s, count=1)
open(gp, "w").write(s)
mp = f"{app}/src/main/AndroidManifest.xml"
m = open(mp).read()
if "SET_WALLPAPER" not in m:
    m = m.replace("<application", '<uses-permission android:name="android.permission.SET_WALLPAPER"/>\n    <application', 1)
m = re.sub(r'android:label="[^"]*"', 'android:label="Wallpaper Pro"', m, count=1)
open(mp, "w").write(m)
print("patched", gp)
