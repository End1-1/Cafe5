#include <QApplication>
#include <QCommandLineOption>
#include <QCommandLineParser>
#include <QCoreApplication>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QLabel>
#include <QMessageBox>
#include <QProcess>
#include <QProcessEnvironment>
#include <QProgressBar>
#include <QSettings>
#include <QStandardPaths>
#include <QThread>
#include <QTimer>
#include <QVBoxLayout>
#include <QWidget>

#include <cstdio>

#ifdef Q_OS_WIN
#  include <windows.h>
#  include <string>
#endif

#include "updatemanger.h"

namespace {

QString setupPackageName(const QString &appName)
{
    if (appName.compare(QStringLiteral("officen"), Qt::CaseInsensitive) == 0
        || appName.compare(QStringLiteral("frontdesk"), Qt::CaseInsensitive) == 0) {
        return QStringLiteral("frontdesk");
    }
    return appName.toLower();
}

QString setupDownloadUrl(const QString &appName, const QString &version)
{
    return QStringLiteral("https://picasso.am/files/%1_setup_%2.exe")
        .arg(setupPackageName(appName), version);
}

QString setupFileName(const QString &appName, const QString &version)
{
    return QStringLiteral("%1_setup_%2.exe").arg(setupPackageName(appName), version);
}

QString defaultPicassoRoot()
{
#ifdef Q_OS_WIN
    const QString programFiles = qEnvironmentVariable("ProgramFiles");
    if (!programFiles.isEmpty()) {
        return QDir(programFiles).filePath(QStringLiteral("Picasso"));
    }
#endif
    return QStringLiteral("C:/Program Files/Picasso");
}

QString registryString(const QString &subkey, const QString &valueName)
{
    const QString path = subkey.isEmpty()
                             ? QStringLiteral("HKEY_LOCAL_MACHINE\\Software\\Picasso")
                             : QStringLiteral("HKEY_LOCAL_MACHINE\\Software\\Picasso\\") + subkey;
    QSettings settings(path, QSettings::NativeFormat);
    return settings.value(valueName).toString().trimmed();
}

QString markerExeForModule(const QString &packageName)
{
    if (packageName == QStringLiteral("frontdesk")) {
        return QStringLiteral("OfficeN.exe");
    }
    if (packageName == QStringLiteral("shop")) {
        return QStringLiteral("Shop_net.exe");
    }
    if (packageName == QStringLiteral("waiter")) {
        return QStringLiteral("Waiter.exe");
    }
    if (packageName == QStringLiteral("cookingprogress")) {
        return QStringLiteral("CookingProgress.exe");
    }
    if (packageName == QStringLiteral("selfboard")) {
        return QStringLiteral("SelfBoard.exe");
    }
    return QString();
}

QString resolveModuleInstallDir(const QString &appModule, const QString &moduleDirOverride)
{
    if (!moduleDirOverride.isEmpty()) {
        return QDir::fromNativeSeparators(moduleDirOverride);
    }

    const QString packageName = setupPackageName(appModule);
    const QString marker = markerExeForModule(packageName);
    const QString subDirPath = QDir(defaultPicassoRoot()).filePath(packageName);

    const QString regPath = registryString(packageName, QStringLiteral("InstallPath"));
    if (!regPath.isEmpty() && QDir(regPath).exists()) {
        if (marker.isEmpty() || !QFile::exists(QDir(regPath).filePath(marker))) {
            return QDir::fromNativeSeparators(regPath);
        }
        if (QFileInfo(regPath).fileName().compare(packageName, Qt::CaseInsensitive) == 0) {
            return QDir::fromNativeSeparators(regPath);
        }
        return subDirPath;
    }

    QString root = registryString(QString(), QStringLiteral("InstallPath"));
    if (root.isEmpty()) {
        root = defaultPicassoRoot();
    }
    if (!marker.isEmpty() && QFile::exists(QDir(root).filePath(marker))) {
        return subDirPath;
    }
    return subDirPath;
}

QString moduleDirFromArgs(int argc, char *argv[])
{
    for (int i = 1; i < argc; ++i) {
        const QString arg = QString::fromLocal8Bit(argv[i]);
        if (arg.startsWith(QStringLiteral("--module-dir="), Qt::CaseInsensitive)) {
            return QDir::fromNativeSeparators(arg.mid(13));
        }
    }
    return QString();
}

QString moduleDirFromEnv()
{
    const QString env = QString::fromLocal8Bit(qgetenv("PICASSO_MODULE_DIR")).trimmed();
    if (env.isEmpty()) {
        return QString();
    }
    return QDir::fromNativeSeparators(env);
}

/** Keep launching when a newer app adds CLI flags this build does not know yet. */
QStringList filterKnownUpdaterArgs(const QStringList &allArgs)
{
    // allArgs[0] is the program name (QCoreApplication::arguments).
    QStringList out;
    if (allArgs.isEmpty()) {
        return out;
    }
    out << allArgs.first();
    bool expectValue = false;
    for (int i = 1; i < allArgs.size(); ++i) {
        const QString &arg = allArgs.at(i);
        if (expectValue) {
            out << arg;
            expectValue = false;
            continue;
        }
        if (arg == QStringLiteral("--app") || arg == QStringLiteral("--version")
            || arg == QStringLiteral("--module-dir")) {
            out << arg;
            expectValue = true;
            continue;
        }
        if (arg.startsWith(QStringLiteral("--app="), Qt::CaseInsensitive)
            || arg.startsWith(QStringLiteral("--version="), Qt::CaseInsensitive)
            || arg.startsWith(QStringLiteral("--module-dir="), Qt::CaseInsensitive)
            || arg == QStringLiteral("-h") || arg == QStringLiteral("--help")) {
            out << arg;
            continue;
        }
        // Drop unknown options (and their possible following value).
        if (arg.startsWith(QLatin1Char('-'))) {
            if (!arg.contains(QLatin1Char('=')) && i + 1 < allArgs.size()
                && !allArgs.at(i + 1).startsWith(QLatin1Char('-'))) {
                ++i;
            }
            continue;
        }
        out << arg;
    }
    return out;
}

bool copyFileOverwrite(const QString &src, const QString &dst)
{
    if (!QFile::exists(src)) {
        return false;
    }
    if (QFile::exists(dst) && !QFile::remove(dst)) {
        return false;
    }
    return QFile::copy(src, dst);
}

bool copyDirRecursive(const QString &srcDir, const QString &dstDir)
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
                return false;
            }
            continue;
        }
        const QString parent = QFileInfo(dstPath).absolutePath();
        if (!QDir().mkpath(parent)) {
            return false;
        }
        if (!copyFileOverwrite(fi.absoluteFilePath(), dstPath)) {
            return false;
        }
    }
    return true;
}

bool stagingLooksComplete(const QString &stagingDir)
{
    const QDir d(stagingDir);
    return QFile::exists(d.filePath(QStringLiteral("Updater.exe")))
           && QFile::exists(d.filePath(QStringLiteral("Qt6Widgets.dll")))
           && QFile::exists(d.filePath(QStringLiteral("Qt6Core.dll")))
           && QFile::exists(d.filePath(QStringLiteral("platforms/qwindows.dll")));
}

bool isPicassoUpdaterStagingDir(const QString &dir)
{
    const QString name = QFileInfo(dir).fileName();
    return name.compare(QStringLiteral("PicassoUpdater"), Qt::CaseInsensitive) == 0
           || name.startsWith(QStringLiteral("PicassoUpdater_"), Qt::CaseInsensitive);
}

void applyQtRuntimeEnv(const QString &rtDir)
{
    if (rtDir.isEmpty()) {
        return;
    }
    const QString platformsDir = QDir(rtDir).filePath(QStringLiteral("platforms"));
#ifdef Q_OS_WIN
    SetDllDirectoryW(reinterpret_cast<LPCWSTR>(rtDir.utf16()));
#endif
    qputenv("PATH", QFile::encodeName(rtDir) + ';' + qgetenv("PATH"));
    qputenv("QT_PLUGIN_PATH", QFile::encodeName(rtDir));
    qputenv("QT_QPA_PLATFORM_PLUGIN_PATH", QFile::encodeName(platformsDir));
}

/** Fallback when Updater was started from Program Files (apps normally stage themselves). */
QString stageSelfFolder(const QString &appDir)
{
    const QString tempRoot = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    if (tempRoot.isEmpty() || appDir.isEmpty()) {
        return QString();
    }

#ifdef Q_OS_WIN
    const quint64 pid = static_cast<quint64>(GetCurrentProcessId());
#else
    const quint64 pid = static_cast<quint64>(QCoreApplication::applicationPid());
#endif
    // Unique dir — never share PicassoUpdater with another concurrent updater instance.
    const QString stagingDir = QDir(tempRoot).filePath(
        QStringLiteral("PicassoUpdater_host_%1").arg(pid));

    if (!QDir().mkpath(stagingDir)) {
        return QString();
    }

    constexpr int kMaxAttempts = 5;
    constexpr int kRetryDelayMs = 3000;
    for (int attempt = 1; attempt <= kMaxAttempts; ++attempt) {
        if (copyDirRecursive(appDir, stagingDir) && stagingLooksComplete(stagingDir)) {
            return stagingDir;
        }
        if (attempt < kMaxAttempts) {
#ifdef Q_OS_WIN
            Sleep(kRetryDelayMs);
#else
            QThread::msleep(kRetryDelayMs);
#endif
        }
    }
    return QString();
}

#ifdef Q_OS_WIN
bool processStillAlive(HANDLE hProcess, DWORD waitMs)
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
        return false;
    }
    return false;
}
#endif

/**
 * Self-update strategy:
 * 1. Apps copy updater to %TEMP%\PicassoUpdater_<app>_<pid>\ and start that copy
 * 2. If somehow started from Program Files, copy to PicassoUpdater_host_<pid> and relaunch
 * 3. Host downloads setup via WinHTTP and runs Inno /SILENT (retries on locked updater files)
 *
 * Returns true to continue in this process; false if a child was launched (caller exits 0).
 * On hard failure sets *fatalError and returns true (caller shows MessageBox / exit 1).
 */
bool ensureRunningFromTemp(int argc, char *argv[], bool *fatalError)
{
    *fatalError = false;
    const QString self = QFileInfo(QString::fromLocal8Bit(argv[0])).absoluteFilePath();
    const QString appDir = QFileInfo(self).absolutePath();
    const QString moduleDirArg = moduleDirFromArgs(argc, argv);
    const QString moduleDirEnv = moduleDirFromEnv();
    const QString moduleDir = !moduleDirArg.isEmpty() ? moduleDirArg : moduleDirEnv;

    // Already running from a full TEMP staging folder (launcher or previous hop).
    if (isPicassoUpdaterStagingDir(appDir) && stagingLooksComplete(appDir)) {
        applyQtRuntimeEnv(appDir);
        return true;
    }

    // Also accept legacy flat %TEMP%\PicassoUpdateHost.exe if somehow still used.
    const QString tempRoot = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    const QString legacyHost = QDir(tempRoot).filePath(QStringLiteral("PicassoUpdateHost.exe"));
    if (QDir::toNativeSeparators(self).compare(QDir::toNativeSeparators(legacyHost),
                                               Qt::CaseInsensitive)
        == 0) {
        applyQtRuntimeEnv(tempRoot);
        return true;
    }

    const QString stagingDir = stageSelfFolder(appDir);
    if (stagingDir.isEmpty()) {
        *fatalError = true;
        return true;
    }

    const QString tempExe = QDir(stagingDir).filePath(QStringLiteral("Updater.exe"));
    QStringList args;
    for (int i = 1; i < argc; ++i) {
        args << QString::fromLocal8Bit(argv[i]);
    }

    QProcessEnvironment env = QProcessEnvironment::systemEnvironment();
    env.insert(QStringLiteral("PICASSO_APP_DIR"), QDir::toNativeSeparators(appDir));
    if (!moduleDir.isEmpty()) {
        env.insert(QStringLiteral("PICASSO_MODULE_DIR"), QDir::toNativeSeparators(moduleDir));
    }
    env.insert(QStringLiteral("PATH"),
               QDir::toNativeSeparators(stagingDir) + QLatin1Char(';')
                   + env.value(QStringLiteral("PATH")));
    env.insert(QStringLiteral("QT_PLUGIN_PATH"), QDir::toNativeSeparators(stagingDir));
    env.insert(QStringLiteral("QT_QPA_PLATFORM_PLUGIN_PATH"),
               QDir::toNativeSeparators(QDir(stagingDir).filePath(QStringLiteral("platforms"))));

#ifdef Q_OS_WIN
    {
        QString cmd = QStringLiteral("\"%1\"").arg(QDir::toNativeSeparators(tempExe));
        for (const QString &a : args) {
            cmd += QLatin1Char(' ');
            cmd += a.contains(QLatin1Char(' ')) ? QStringLiteral("\"%1\"").arg(a) : a;
        }
        QString envJoined;
        for (const QString &k : env.keys()) {
            envJoined += k;
            envJoined += QLatin1Char('=');
            envJoined += env.value(k);
            envJoined += QLatin1Char('\0');
        }
        envJoined += QLatin1Char('\0');
        std::wstring envBlock = envJoined.toStdWString();
        std::wstring cmdLine = cmd.toStdWString();
        std::wstring workDirW = QDir::toNativeSeparators(stagingDir).toStdWString();
        std::wstring exeW = QDir::toNativeSeparators(tempExe).toStdWString();

        auto tryCreate = [&](DWORD flags) -> bool {
            STARTUPINFOW si = {sizeof(si)};
            PROCESS_INFORMATION pi{};
            std::wstring cmdCopy = cmdLine;
            if (!CreateProcessW(exeW.c_str(), cmdCopy.data(), nullptr, nullptr, FALSE,
                                flags | CREATE_UNICODE_ENVIRONMENT, envBlock.data(),
                                workDirW.c_str(), &si, &pi)) {
                return false;
            }
            CloseHandle(pi.hThread);
            const bool alive = processStillAlive(pi.hProcess, 1000);
            CloseHandle(pi.hProcess);
            return alive;
        };

        if (tryCreate(CREATE_BREAKAWAY_FROM_JOB | DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP)
            || tryCreate(CREATE_BREAKAWAY_FROM_JOB | CREATE_NEW_PROCESS_GROUP)
            || tryCreate(DETACHED_PROCESS | CREATE_NEW_PROCESS_GROUP)
            || tryCreate(0)) {
            return false; // child running — parent exits
        }
    }
#endif

    QProcess proc;
    proc.setProgram(tempExe);
    proc.setArguments(args);
    proc.setWorkingDirectory(stagingDir);
    proc.setProcessEnvironment(env);

    qint64 pid = 0;
    if (proc.startDetached(&pid)) {
#ifdef Q_OS_WIN
        HANDLE h = OpenProcess(SYNCHRONIZE | PROCESS_QUERY_LIMITED_INFORMATION, FALSE,
                               static_cast<DWORD>(pid));
        if (h) {
            const bool alive = processStillAlive(h, 1000);
            CloseHandle(h);
            if (alive) {
                return false;
            }
        } else {
            return false;
        }
#else
        return false;
#endif
    }

    *fatalError = true;
    return true;
}

} // namespace

int main(int argc, char *argv[])
{
    bool fatalError = false;
    if (!ensureRunningFromTemp(argc, argv, &fatalError)) {
        return 0;
    }
    if (fatalError) {
        // No QApplication yet — use native MessageBox on Windows.
#ifdef Q_OS_WIN
        MessageBoxW(nullptr,
                    L"Could not stage or start Picasso Updater from TEMP.\n"
                    L"Reinstall the application or run the setup from picasso.am.",
                    L"Updater",
                    MB_OK | MB_ICONERROR);
#else
        fprintf(stderr, "Could not stage or start Picasso Updater from TEMP.\n");
#endif
        return 1;
    }

    QApplication a(argc, argv);
    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Picasso Updater"));
    parser.addHelpOption();
    QCommandLineOption appOpt(QStringLiteral("app"), QStringLiteral("Application module name"), QStringLiteral("module"));
    QCommandLineOption verOpt(QStringLiteral("version"), QStringLiteral("Version to update to"), QStringLiteral("version"));
    QCommandLineOption moduleDirOpt(QStringLiteral("module-dir"),
                                    QStringLiteral("Module install directory"),
                                    QStringLiteral("path"));
    parser.addOption(appOpt);
    parser.addOption(verOpt);
    parser.addOption(moduleDirOpt);
    // Ignore unknown flags so a newer client cannot brick an older Updater.exe.
    if (!parser.parse(filterKnownUpdaterArgs(QCoreApplication::arguments()))) {
        QMessageBox::critical(nullptr, QStringLiteral("Updater"), parser.errorText());
        return 1;
    }

    const QString module = parser.value(appOpt).trimmed();
    const QString version = parser.value(verOpt).trimmed();
    const QString moduleDirCli = parser.value(moduleDirOpt).trimmed();
    const QString moduleDirOverride =
        !moduleDirCli.isEmpty() ? moduleDirCli : moduleDirFromEnv();
    const QString moduleInstallDir = resolveModuleInstallDir(module, moduleDirOverride);
    if (module.isEmpty() || version.isEmpty()) {
        QMessageBox::critical(nullptr, QStringLiteral("Updater"),
                              QStringLiteral("Missing required arguments.\nUsage: Updater --app=<officen|shop|waiter|cookingprogress|selfboard> --version=<X.Y.Z>"));
        return 1;
    }

    QWidget w;
    w.setWindowTitle(QStringLiteral("Picasso Update"));
    w.setWindowFlags(w.windowFlags() | Qt::WindowStaysOnTopHint);
    auto *layout = new QVBoxLayout(&w);
    auto *label = new QLabel(QStringLiteral("Preparing update…"), &w);
    label->setWordWrap(true);
    label->setMinimumHeight(72);
    auto *pb = new QProgressBar(&w);
    pb->setRange(0, 100);
    pb->setTextVisible(true);
    layout->addWidget(label);
    layout->addWidget(pb);
    w.resize(480, 150);
    w.show();
    w.raise();
    w.activateWindow();

    UpdateManager um(setupDownloadUrl(module, version),
                     setupFileName(module, version),
                     module,
                     moduleInstallDir);
    um.setProgressBar(pb);
    um.setHostWindow(&w);
    QObject::connect(&um, &UpdateManager::statusChanged, label, &QLabel::setText);
    QObject::connect(&um, &UpdateManager::aboutToElevate, &w, [&w]() {
        w.setWindowFlag(Qt::WindowStaysOnTopHint, false);
        w.showNormal();
        w.lower();
    });
    QObject::connect(&um, &UpdateManager::error, [&](const QString &msg) {
        w.setWindowFlag(Qt::WindowStaysOnTopHint, false);
        w.show();
        QMessageBox::critical(&w, QStringLiteral("Update error"), msg);
        a.quit();
    });
    QObject::connect(&um, &UpdateManager::finished, [&]() {
        QTimer::singleShot(2500, &a, &QApplication::quit);
    });
    um.start();
    return a.exec();
}
