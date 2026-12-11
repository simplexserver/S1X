# Android NDK Example

This sample uses Android NativeActivity, EGL, OpenGL ES 3 and the S1X native ImGui source.

## CMake

The example target is declared in this folder's CMakeLists.txt. Add the directory to an Android NDK CMake build or use it as the native CMake project for a NativeActivity app.

The project needs the NDK's android_native_app_glue source and links android, EGL, GLESv3 and log.

## Manifest

Use NativeActivity and name the shared library target:

~~~xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:hasCode="false" android:label="S1X Native Demo">
        <activity
            android:name="android.app.NativeActivity"
            android:configChanges="orientation|keyboardHidden|screenSize"
            android:exported="true">
            <meta-data
                android:name="android.app.lib_name"
                android:value="s1x_android_demo" />
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
~~~

## Gradle

Point externalNativeBuild at this directory's CMakeLists.txt. You can reference the file directly from the S1X checkout; keep the repository layout intact so the relative Core and backends paths resolve:

~~~gradle
android {
    defaultConfig {
        externalNativeBuild {
            cmake {
                cppFlags "-std=c++11"
            }
        }
    }

    externalNativeBuild {
        cmake {
            path file("../../../../S1X/ImGui/Native/Examples/Android/CMakeLists.txt")
        }
    }
}
~~~

Adjust the relative path so it points to the CMakeLists.txt inside your S1X checkout. If you copy this example into your app tree, update S1X_NATIVE_ROOT in that CMakeLists.txt to the ImGui/Native directory.

## Input and keyboard

The example forwards Android motion and key events to the native backend. It also demonstrates the JNI bridge for the software keyboard and Unicode characters.

When embedding the backend in an existing Activity, pass its native window to ImGui_ImplAndroid_Init and forward each AInputEvent to ImGui_ImplAndroid_HandleInputEvent. The app remains responsible for showing the soft keyboard when ImGuiIO::WantTextInput changes to true and for passing committed UTF-8 characters to ImGuiIO::AddInputCharactersUTF8.

## Build

Build through Android Studio or invoke Gradle with the Android NDK configured:

~~~bash
./gradlew assembleDebug
~~~

The produced library is packaged into the APK for the selected Android ABI.
