package com.example.geeta

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import java.io.BufferedReader
import java.io.File
import java.io.InputStreamReader

class RootChecker(private val context: Context) {

    /**
     * بترجع true لو أي فحص من الفحوصات اكتشف علامة root.
     * any{} بتوقف عند أول فحص إيجابي (short-circuit).
     */
    fun isDeviceRooted(): Boolean {
        return checkSuBinaries() ||
                checkDangerousPaths() ||
                checkPrivilegedAccess() ||
                checkRootManagementApps() ||
                checkBuildTags()
    }

    // ---------- 1) وجود ملفات su ----------
    private fun checkSuBinaries(): Boolean {
        val paths = arrayOf(
            "/system/bin/su",
            "/system/xbin/su",
            "/sbin/su",
            "/system/su",
            "/system/bin/.ext/.su",
            "/system/usr/we-need-root/su",
            "/data/local/su",
            "/data/local/bin/su",
            "/data/local/xbin/su",
            "/su/bin/su",
            "/system/sd/xbin/su",
            "/vendor/bin/su"
        )
        return paths.any { path ->
            try {
                File(path).exists()
            } catch (e: Exception) {
                false
            }
        }
    }

    // ---------- 2) مسارات خطرة قابلة للكتابة ----------
    // على جهاز عادي هالمسارات للقراءة فقط (read-only)
    private fun checkDangerousPaths(): Boolean {
        val paths = arrayOf(
            "/system",
            "/system/bin",
            "/system/sbin",
            "/system/xbin",
            "/vendor/bin",
            "/sbin",
            "/etc"
        )
        return paths.any { path ->
            try {
                val file = File(path)
                file.exists() && file.canWrite()
            } catch (e: Exception) {
                false
            }
        }
    }

    // ---------- 3) محاولة تنفيذ su فعلياً (privileged access) ----------
    private fun checkPrivilegedAccess(): Boolean {
        var process: Process? = null
        return try {
            process = Runtime.getRuntime().exec(arrayOf("/system/xbin/which", "su"))
            val reader = BufferedReader(InputStreamReader(process.inputStream))
            reader.readLine() != null
        } catch (e: Exception) {
            false
        } finally {
            process?.destroy()
        }
    }

    // ---------- 4) تطبيقات إدارة الـ root ----------
    private fun checkRootManagementApps(): Boolean {
        val packages = arrayOf(
            "com.topjohnwu.magisk",
            "eu.chainfire.supersu",
            "com.koushikdutta.superuser",
            "com.noshufou.android.su",
            "com.thirdparty.superuser",
            "com.yellowes.su",
            "com.kingroot.kinguser",
            "com.kingo.root"
        )
        val pm = context.packageManager
        return packages.any { pkg ->
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    pm.getPackageInfo(pkg, PackageManager.PackageInfoFlags.of(0))
                } else {
                    @Suppress("DEPRECATION")
                    pm.getPackageInfo(pkg, 0)
                }
                true
            } catch (e: PackageManager.NameNotFoundException) {
                false
            } catch (e: Exception) {
                false
            }
        }
    }

    // ---------- 5) نوع الـ build (test-keys = ROM غير رسمي) ----------
    private fun checkBuildTags(): Boolean {
        val tags = Build.TAGS
        return tags != null && tags.contains("test-keys")
    }
}