#include <dlfcn.h>
#include <jni.h>
#include <malloc.h>
#include <sys/mman.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>

#ifndef M_PURGE
#define M_PURGE (-101)
#endif
#ifndef M_PURGE_ALL
#define M_PURGE_ALL (-104)
#endif

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_purgeMemory(JNIEnv *, jobject, jboolean all) {
    using MalloptFn = int (*)(int, int);
    static const auto mallopt_fn = reinterpret_cast<MalloptFn>(dlsym(RTLD_DEFAULT, "mallopt"));
    if (!mallopt_fn) {
        return;
    }
    if (all && mallopt_fn(M_PURGE_ALL, 0) == 1) {
        return;
    }
    mallopt_fn(M_PURGE, 0);
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_releaseCodePages(JNIEnv *, jobject) {
    FILE *maps = fopen("/proc/self/maps", "re");
    if (!maps) {
        return;
    }
    char *line = nullptr;
    size_t capacity = 0;
    ssize_t length;
    while ((length = getline(&line, &capacity, maps)) > 0) {
        if (line[length - 1] == '\n') {
            line[--length] = '\0';
        }
        unsigned long start;
        unsigned long end;
        unsigned long inode;
        char perms[5];
        if (sscanf(line, "%lx-%lx %4s %*s %*s %lu", &start, &end, perms, &inode) != 4) continue;
        if (strcmp(perms, "r-xp") != 0 || inode == 0) continue;
        const char *path = strchr(line, '/');
        if (!path) continue;
        if (strncmp(path, "/dev/", 5) == 0 || strncmp(path, "/memfd:", 7) == 0) continue;
        const size_t suffix = strlen(" (deleted)");
        const size_t pathLength = strlen(path);
        if (pathLength >= suffix && strcmp(path + pathLength - suffix, " (deleted)") == 0) continue;
        madvise(reinterpret_cast<void *>(start), end - start, MADV_DONTNEED);
    }
    free(line);
    fclose(maps);
}

#ifdef LIBCLASH
#include "jni_helper.h"
#include "libmeta.h"

extern "C"
JNIEXPORT jboolean JNICALL
Java_com_appshub_bettbox_core_Core_startTun(JNIEnv *env, jobject, const jint fd, jobject cb) {
    const auto interface = new_global(cb);
    return startTUN(fd, interface) ? JNI_TRUE : JNI_FALSE;
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_stopTun(JNIEnv *) {
    stopTun();
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_suspend(JNIEnv *, jobject, jint suspended) {
    suspend(suspended);
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_setScreenState(JNIEnv *, jobject, jint on) {
    setScreenState(on);
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_networkChanged(JNIEnv *, jobject) {
    networkChanged();
}

extern "C"
JNIEXPORT jboolean JNICALL
Java_com_appshub_bettbox_core_Core_fillTraffic(JNIEnv *env, jobject, jlongArray out) {
    if (out == nullptr || env->GetArrayLength(out) < 2) {
        return JNI_FALSE;
    }
    long long pair[2] = {0, 0};
    getTrafficPair(&pair[0], &pair[1]);
    const jlong values[2] = {static_cast<jlong>(pair[0]), static_cast<jlong>(pair[1])};
    env->SetLongArrayRegion(out, 0, 2, values);
    return JNI_TRUE;
}

extern "C"
JNIEXPORT jstring JNICALL
Java_com_appshub_bettbox_core_Core_quickStart(JNIEnv *env, jobject, jstring init_params,
                                               jstring setup_params, jstring state_params) {
    scoped_string init_chars = get_string(init_params);
    scoped_string setup_chars = get_string(setup_params);
    scoped_string state_chars = get_string(state_params);
    const auto result = quickStart(init_chars, setup_chars, state_chars);
    const auto value = new_string(result);
    freeCString(result);
    return value;
}

extern "C"
JNIEXPORT jstring JNICALL
Java_com_appshub_bettbox_core_Core_getAndroidVpnOptions(JNIEnv *env, jobject) {
    const auto result = getAndroidVpnOptions();
    const auto value = new_string(result);
    freeCString(result);
    return value;
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_updateDns(JNIEnv *env, jobject, jstring dns) {
    scoped_string dns_chars = get_string(dns);
    updateDns(dns_chars);
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_updateNetworkKey(JNIEnv *env, jobject, jstring key) {
    scoped_string key_chars = get_string(key);
    updateNetworkKey(key_chars);
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_startListener(JNIEnv *, jobject) {
    startListener();
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_stopListener(JNIEnv *, jobject) {
    stopListener();
}

extern "C"
JNIEXPORT void JNICALL
Java_com_appshub_bettbox_core_Core_forceGc(JNIEnv *, jobject) {
    forceGc();
}


static jmethodID m_tun_interface_protect;
static jmethodID m_tun_interface_resolve_process;


static void release_jni_object_impl(void *obj) {
    ATTACH_JNI();
    del_global(static_cast<jobject>(obj));
}

static void call_tun_interface_protect_impl(void *tun_interface, const int fd) {
    if (tun_interface == nullptr) return;
    ATTACH_JNI();
    env->CallVoidMethod(static_cast<jobject>(tun_interface),
                        m_tun_interface_protect,
                        fd);
    jni_catch_exception(env);
}

static const char *
call_tun_interface_resolve_process_impl(void *tun_interface, int protocol,
                                        const char *source,
                                        const char *target,
                                        const int uid) {
    if (tun_interface == nullptr) return strdup("");
    ATTACH_JNI();
    if (env->PushLocalFrame(8) < 0) {
        return strdup("");
    }
    const auto src_str = new_string(source != nullptr ? source : "");
    const auto dst_str = new_string(target != nullptr ? target : "");
    const auto packageName = reinterpret_cast<jstring>(env->CallObjectMethod(static_cast<jobject>(tun_interface),
                                                                       m_tun_interface_resolve_process,
                                                                       protocol,
                                                                       src_str,
                                                                       dst_str,
                                                                       uid));
    jni_catch_exception(env);
    const auto result = get_string(packageName);
    env->PopLocalFrame(nullptr);
    return result;
}

extern "C"
JNIEXPORT jint JNICALL
JNI_OnLoad(JavaVM *vm, void *) {
    JNIEnv *env = nullptr;
    if (vm->GetEnv(reinterpret_cast<void **>(&env), JNI_VERSION_1_6) != JNI_OK) {
        return JNI_ERR;
    }

    initialize_jni(vm, env);

    const auto c_tun_interface = find_class("com/appshub/bettbox/core/TunInterface");

    m_tun_interface_protect = find_method(c_tun_interface, "protect", "(I)V");
    m_tun_interface_resolve_process = find_method(c_tun_interface, "resolverProcess",
                                                  "(ILjava/lang/String;Ljava/lang/String;I)Ljava/lang/String;");

    registerCallbacks(&call_tun_interface_protect_impl,
                      &call_tun_interface_resolve_process_impl,
                      &release_jni_object_impl);
    return JNI_VERSION_1_6;
}
#endif
