#ifndef C5UPDATERLAUNCHER_H
#define C5UPDATERLAUNCHER_H

#include <QCoreApplication>
#include <QDebug>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <QProcessEnvironment>
#include <QRegularExpression>
#include <QSettings>
#include <QStandardPaths>
#include <QString>
#include <QThread>

#ifdef Q_OS_WIN
#  include <windows.h>
#  include <shellapi.h>
#  include <string>
#endif

/**
 * Starts shared Picasso\\updater\\Updater.exe (or sibling next to the module).
 *
 * On Windows each app copies the entire updater folder to its own TEMP dir
 * (%TEMP%\\PicassoUpdater_<app>_<pid>\\) before launch, so FrontDesk and Waiter
 * can update concurrently without fighting over the same files.
 * CREATE_BREAKAWAY_FROM_JOB keeps the child alive after qApp->exit().
 * Qt runtime is taken only from the updater install dir — never from the module.
 *
 * CLI is only --app / --version. Module path is PICASSO_MODULE_DIR so an older
 * Updater.exe (without --module-dir) still starts instead of "Unknown option".
 */
namespace C5UpdaterLauncher {

inline bool copyFileOverwrite(const QString &src, const QString &dst)
{
    if (!QFile::exists(src)) {
        return false;
    }
    if (QFile::exists(dst) && !QFile::remove(dst)) {
        return false;
    }
    return QFile::copy(src, dst);
}

/** Recursively copy srcDir into dstDir. Fail closed on any file copy error. */
inline bool copyDirRecursive(const QString &srcDir, const QString &dstDir)
{
    if (srcDir.isEmpty() || dstDir.isEmpty()) {
        return false;
    }
    if (!QDir().mkpath(dstDir)) {
        return false;
    }

    QDirIterator it(srcDir,
                    QDir::Files | QDir::Dirs | QDir::NoDotAndDotDot,
                    QDirIterator::Subdirectories);
    while (it.hasNext()) {
        it.next();
        const QFileInfo fi = it.fileInfo();
        const QString rel = QDir(srcDir).relativeFilePath(fi.absoluteFilePath());
        const QString dstPath = QDir(dstDir).filePath(rel);
        if (fi.isDir()) {
            if (!QDir().mkpath(dstPath)) {
                qWarning("C5UpdaterLauncher: mkpath failed %s", qPrintable(dstPath));
                return false;
            }
            continue;
        }
        const QString parent = QFileInfo(dstPath).absolutePath();
        if (!QDir().mkpath(parent)) {
            qWarning("C5UpdaterLauncher: mkpath failed %s", qPrintable(parent));
            return false;
        }
        if (!copyFileOverwrite(fi.absoluteFilePath(), dstPath)) {
            qWarning("C5UpdaterLauncher: copy failed %s -> %s",
                     qPrintable(fi.absoluteFilePath()),
                     qPrintable(dstPath));
            return false;
        }
    }
    return true;
}

inline bool stagingLooksComplete(const QString &stagingDir)
{
    const QDir d(stagingDir);
    return QFile::exists(d.filePath(QStringLiteral("Updater.exe")))
           && QFile::exists(d.filePath(QStringLiteral("Qt6Widgets.dll")))
           && QFile::exists(d.filePath(QStringLiteral("Qt6Core.dll")))
           && QFile::exists(d.filePath(QStringLiteral("platforms/qwindows.dll")));
}

/**
 * Stage a full autonomous copy of updaterDir under a per-app / per-process TEMP dir.
 * Never share a single PicassoUpdater folder — concurrent FrontDesk + Waiter must not clash.
 */
inline QString stageUpdaterFolder(const QString &updaterDir, const QString &appName)
{
    const QString tempRoot = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    if (tempRoot.isEmpty() || updaterDir.isEmpty()) {
        return QString();
    }

    QString safeApp = appName.trimmed().toLower();
    safeApp.replace(QRegularExpression(QStringLiteral("[^a-z0-9_-]")), QStringLiteral("_"));
    if (safeApp.isEmpty()) {
        safeApp = QStringLiteral("app");
    }
#ifdef Q_OS_WIN
    const quint64 pid = static_cast<quint64>(GetCurrentProcessId());
#else
    const quint64 pid = static_cast<quint64>(QCoreApplication::applicationPid());
#endif
    const QString stagingDir = QDir(tempRoot).filePath(
        QStringLiteral("PicassoUpdater_%1_%2").arg(safeApp).arg(pid));

    if (!QDir().mkpath(stagingDir)) {
        qWarning("C5UpdaterLauncher: mkpath failed %s", qPrintable(stagingDir));
        return QString();
    }

    // Another module's Inno may be rewriting Program Files\Picasso\updater —
    // retry copy after a short wait so one of them releases the files.
    constexpr int kMaxAttempts = 5;
    constexpr int kRetryDelayMs = 3000;
    for (int attempt = 1; attempt <= kMaxAttempts; ++attempt) {
        if (copyDirRecursive(updaterDir, stagingDir) && stagingLooksComplete(stagingDir)) {
            return stagingDir;
        }
        qWarning("C5UpdaterLauncher: staging attempt %d/%d failed (%s)",
                 attempt,
                 kMaxAttempts,
                 qPrintable(stagingDir));
        if (attempt < kMaxAttempts) {
            QThread::msleep(kRetryDelayMs);
        }
    }
    qWarning("C5UpdaterLauncher: could not stage updater folder into %s",
             qPrintable(stagingDir));
    return QString();
}

inline QString resolveUpdaterPath(const QString &moduleDir)
{
    QString updaterPath;

    const QSettings updaterReg(QStringLiteral("HKEY_LOCAL_MACHINE\\Software\\Picasso\\updater"),
                               QSettings::NativeFormat);
    const QString sharedDir = updaterReg.value(QStringLiteral("InstallPath")).toString().trimmed();
    if (!sharedDir.isEmpty()) {
        const QString candidate = QDir(sharedDir).filePath(QStringLiteral("Updater.exe"));
        if (QFile::exists(candidate)) {
            updaterPath = QDir::toNativeSeparators(QFileInfo(candidate).absoluteFilePath());
        }
    }
    if (updaterPath.isEmpty()) {
        const QString sibling = QDir(moduleDir).filePath(QStringLiteral("../updater/Updater.exe"));
        if (QFile::exists(sibling)) {
            updaterPath = QDir::toNativeSeparators(QFileInfo(sibling).absoluteFilePath());
        }
    }
    if (updaterPath.isEmpty()) {
        const QString inModule = QDir(moduleDir).filePath(QStringLiteral("Updater.exe"));
        if (QFile::exists(inModule)) {
            updaterPath = QDir::toNativeSeparators(QFileInfo(inModule).absoluteFilePath());
        }
    }
    if (updaterPath.isEmpty()) {
        const QString legacy = QDir(moduleDir).filePath(QStringLiteral("updater.exe"));
        if (QFile::exists(legacy)) {
            updaterPath = QDir::toNativeSeparators(QFileInfo(legacy).absoluteFilePath());
        }
    }
    if (updaterPath.isEmpty()) {
        const QString pf = qEnvironmentVariable("ProgramFiles");
        if (!pf.isEmpty()) {
            const QString fallback = QDir(pf).filePath(QStringLiteral("Picasso/updater/Updater.exe"));
            if (QFile::exists(fallback)) {
                updaterPath = QDir::toNativeSeparators(QFileInfo(fallback).absoluteFilePath());
            }
        }
    }
    return updaterPath;
}

#ifdef Q_OS_WIN
/** Returns true if the process is still running after waitMs (loader crash → false). */
inline bool processStillAlive(HANDLE hProcess, DWORD waitMs)
{
    if (!hProcess) {
        return false;
    }
    const DWORD wait = WaitForSingleObject(hProcess, waitMs);
    if (wait == WAIT_TIMEOUT) {
        return true;
    }
    if (wait == WAIT_OBJECT_0) {
        DWORD code = 0;
        GetExitCodeProcess(hProcess, &code);
        qWarning("C5UpdaterLauncher: child exited early code=%lu",
                 static_cast<unsigned long>(code));
        return false;
    }
    qWarning("C5UpdaterLauncher: WaitForSingleObject failed err=%lu",
             static_cast<unsigned long>(GetLastError()));
    return false;
}

inline bool createProcessDetached(const QString &exePath,
                                  const QStringList &args,
                                  const QString &workDir,
                                  const QProcessEnvironment &env,
                                  DWORD livenessMs = 1000)
{
    QString cmd = QStringLiteral("\"%1\"").arg(QDir::toNativeSeparators(exePath));
    for (const QString &a : args) {
        cmd += QLatin1Char(' ');
        cmd += a.contains(QLatin1Char(' ')) ? QStringLiteral("\"%1\"").arg(a) : a;
    }

    QString envJoined;
    const QStringList keys = env.keys();
    for (const QString &k : keys) {
        envJoined += k;
        envJoined += QLatin1Char('=');
        envJoined += env.value(k);
        envJoined += QLatin1Char('\0');
    }
    envJoined += QLatin1Char('\0');
    std::wstring envBlock = envJoined.toStdWString();
    std::wstring cmdLine = cmd.toStdWString();
    std::wstring workDirW = QDir::toNativeSeparators(workDir).toStdWString();
    std::wstring exeW = QDir::toNativeSeparators(exePath).toStdWString();

    auto tryCreate = [&](DWORD flags) -> bool {
        STARTUPINFOW si = {sizeof(si)};
        PROCESS_INFORMATION pi{};
        std::wstring cmdCopy = cmdLine;
        const BOOL ok = CreateProcessW(
            exeW.c_str(),
            cmdCopy.data(),
            nullptr,
            nullptr,
            FALSE,
            flags | CREATE_UNICODE_ENVIRONMENT,
            envBlock.data(),
            workDirW.c_str(),
            &si,
            &pi);
        if (!ok) {
            qWarning("C5UpdaterLauncher: CreateProcess flags=0x%lx failed err=%lu",
                     static_cast<unsigned long>(flags),
                     static_cast<unsigned long>(GetLastError()));
            return false;
        }
        CloseHandle(pi.hThread);
        const bool alive = processStillAlive(pi.hProcess, livenessMs);
        CloseHandle(pi.hProcess);
        return alive;
    };

    // Prefer breakaway so the updater survives when the parent app exits.
    if (tryCreate(CREATE_BREAKAWAY_FROM_JOB | DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP)
        || tryCreate(CREATE_BREAKAWAY_FROM_JOB | CREATE_NEW_PROCESS_GROUP)
        || tryCreate(DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP)
        || tryCreate(CREATE_NEW_PROCESS_GROUP)
        || tryCreate(0)) {
        return true;
    }
    return false;
}

inline bool shellExecuteDetached(const QString &exePath,
                                 const QStringList &args,
                                 const QString &workDir,
                                 DWORD livenessMs = 1000)
{
    QString params;
    for (const QString &a : args) {
        if (!params.isEmpty()) {
            params += QLatin1Char(' ');
        }
        params += a.contains(QLatin1Char(' ')) ? QStringLiteral("\"%1\"").arg(a) : a;
    }

    SHELLEXECUTEINFOW sei{};
    sei.cbSize = sizeof(sei);
    sei.fMask = SEE_MASK_NOCLOSEPROCESS | SEE_MASK_FLAG_NO_UI;
    sei.lpVerb = L"open";
    sei.lpFile = reinterpret_cast<LPCWSTR>(exePath.utf16());
    sei.lpParameters = reinterpret_cast<LPCWSTR>(params.utf16());
    sei.lpDirectory = reinterpret_cast<LPCWSTR>(workDir.utf16());
    sei.nShow = SW_SHOWNORMAL;
    if (!ShellExecuteExW(&sei)) {
        qWarning("C5UpdaterLauncher: ShellExecuteEx failed err=%lu",
                 static_cast<unsigned long>(GetLastError()));
        return false;
    }
    bool alive = true;
    if (sei.hProcess) {
        alive = processStillAlive(sei.hProcess, livenessMs);
        CloseHandle(sei.hProcess);
    }
    return alive;
}
#endif

inline bool tryStart(const QString &appName, const QString &version)
{
    if (appName.isEmpty() || version.isEmpty()) {
        return false;
    }

    const QString moduleDir = QDir::fromNativeSeparators(QCoreApplication::applicationDirPath());
    const QString updaterPath = resolveUpdaterPath(moduleDir);
    if (updaterPath.isEmpty()) {
        qWarning("C5UpdaterLauncher: Updater.exe not found (moduleDir=%s)", qPrintable(moduleDir));
        return false;
    }

    const QString updaterDir = QFileInfo(updaterPath).absolutePath();
    // The updating app stages its own private TEMP copy so concurrent modules do not clash.
    const QString stagingDir = stageUpdaterFolder(updaterDir, appName);
    if (stagingDir.isEmpty()) {
        qWarning("C5UpdaterLauncher: staging failed (updaterDir=%s app=%s)",
                 qPrintable(updaterDir),
                 qPrintable(appName));
        return false;
    }

    const QString launchExe = QDir::toNativeSeparators(
        QDir(stagingDir).filePath(QStringLiteral("Updater.exe")));
    const QString launchDir = stagingDir;

    // CLI must stay compatible with older Updater.exe already on disk
    // (new apps often ship before shared updater\ is refreshed). Pass only
    // --app / --version; module path goes via PICASSO_MODULE_DIR.
    const QStringList args{
        QStringLiteral("--app=%1").arg(appName),
        QStringLiteral("--version=%1").arg(version),
    };

    QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
    // Staging only — do not put moduleDir ahead of updater Qt (loader mismatch).
    env.insert(QStringLiteral("PATH"),
               QDir::toNativeSeparators(launchDir) + QLatin1Char(';') + env.value(QStringLiteral("PATH")));
    env.insert(QStringLiteral("PICASSO_MODULE_DIR"), QDir::toNativeSeparators(moduleDir));
    env.insert(QStringLiteral("PICASSO_APP_DIR"), QDir::toNativeSeparators(updaterDir));
    env.insert(QStringLiteral("QT_PLUGIN_PATH"), QDir::toNativeSeparators(launchDir));
    env.insert(QStringLiteral("QT_QPA_PLATFORM_PLUGIN_PATH"),
               QDir::toNativeSeparators(QDir(launchDir).filePath(QStringLiteral("platforms"))));

#ifdef Q_OS_WIN
    if (createProcessDetached(launchExe, args, launchDir, env)) {
        qDebug("C5UpdaterLauncher: CreateProcess ok path=%s cwd=%s",
               qPrintable(launchExe),
               qPrintable(launchDir));
        return true;
    }
    if (shellExecuteDetached(launchExe, args, launchDir)) {
        qDebug("C5UpdaterLauncher: ShellExecute ok path=%s", qPrintable(launchExe));
        return true;
    }
#endif

    QProcess proc;
    proc.setProgram(launchExe);
    proc.setArguments(args);
    proc.setWorkingDirectory(launchDir);
    proc.setProcessEnvironment(env);

    qint64 pid = 0;
    if (proc.startDetached(&pid)) {
#ifdef Q_OS_WIN
        HANDLE h = OpenProcess(SYNCHRONIZE | PROCESS_QUERY_LIMITED_INFORMATION, FALSE,
                               static_cast<DWORD>(pid));
        if (h) {
            const bool alive = processStillAlive(h, 1000);
            CloseHandle(h);
            if (!alive) {
                qWarning("C5UpdaterLauncher: startDetached child died pid=%lld",
                         static_cast<long long>(pid));
                return false;
            }
        } else {
            QThread::msleep(1000);
        }
#else
        QThread::msleep(1000);
#endif
        qDebug("C5UpdaterLauncher: startDetached pid=%lld path=%s cwd=%s",
               static_cast<long long>(pid),
               qPrintable(launchExe),
               qPrintable(launchDir));
        return true;
    }

    qWarning("C5UpdaterLauncher: failed to start %s", qPrintable(launchExe));
    return false;
}

} // namespace C5UpdaterLauncher

#endif // C5UPDATERLAUNCHER_H
