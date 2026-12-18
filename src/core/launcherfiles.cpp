#include "core/launcherfiles.h"

#include <QCoreApplication>
#include <QFileInfo>

LauncherFiles LauncherFiles::current()
{
    return {qEnvironmentVariable("PBOOKORBIT_LAUNCHER")};
}

LauncherFiles LauncherFiles::installed()
{
    // The binary is in appDir(), beside the script
    const QString appDir = QFileInfo(QCoreApplication::applicationFilePath()).absolutePath();
    const QString script = QFileInfo(appDir).absolutePath() + "/pbookorbit.app";
    return {QFileInfo::exists(script) ? script : QString()};
}

QString LauncherFiles::appDir() const
{
    return QFileInfo(script).absolutePath() + "/pbookorbit";
}

QString LauncherFiles::update() const
{
    return appDir() + "/update/pbookorbit";
}

QString LauncherFiles::restart() const
{
    return appDir() + "/restart";
}
