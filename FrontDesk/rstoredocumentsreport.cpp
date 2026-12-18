#include "rstoredocumentsreport.h"

#include "c5message.h"
#include "c5user.h"
#include "ninterface.h"
#include "store_document_status.h"

#include <QCoreApplication>
#include <QDesktopServices>
#include <QDialog>
#include <QDir>
#include <QEventLoop>
#include <QJsonArray>
#include <QJsonObject>
#include <QProcess>
#include <QProgressDialog>
#include <QTemporaryFile>
#include <QTextStream>
#include <QTimer>
#include <QToolBar>
#include <QUrl>
#include <memory>

RStoreDocumentsReport::RStoreDocumentsReport(const QString &title, QIcon icon, const QString &editorName)
    : RAbstractEditorReport(title, icon, editorName)
{}

QToolBar *RStoreDocumentsReport::toolBar()
{
    const bool firstBuild = (fToolBar == nullptr);
    QToolBar *tb = RAbstractEditorReport::toolBar();
    if (firstBuild && tb) {
        tb->addAction(QIcon(QStringLiteral(":/draft.png")),
                      tr("Make\ndraft"),
                      this,
                      [this] { makeSelectedDrafts(); });
        tb->addAction(QIcon(QStringLiteral(":/save.png")),
                      tr("Save\nposted"),
                      this,
                      [this] { postSelectedDrafts(); });
    }
    return tb;
}

bool RStoreDocumentsReport::syncQuery(const QString &route, const QJsonObject &params, QJsonObject &response,
                                      QString &error)
{
    QEventLoop loop;
    bool ok = false;
    NInterface::query(route,
                      mUser->mSessionKey,
                      this,
                      params,
                      [&](const QJsonObject &jdoc) {
                          response = jdoc;
                          ok = true;
                          loop.quit();
                      },
                      [&](const QJsonObject &jerr) {
                          error = jerr.value(QStringLiteral("message")).toString();
                          if (error.isEmpty()) {
                              error = jerr.value(QStringLiteral("errorMessage")).toString();
                          }
                          loop.quit();
                          return true;
                      },
                      false,
                      120000,
                      true);
    loop.exec();
    if (!ok && error.isEmpty()) {
        error = tr("Request failed");
    }
    return ok;
}

void RStoreDocumentsReport::makeSelectedDrafts()
{
    processSelectedStatus(STORE_DOC_STATUS_DRAFT,
                          tr("Making drafts…"),
                          tr("Make the selected documents drafts?"));
}

void RStoreDocumentsReport::postSelectedDrafts()
{
    processSelectedStatus(STORE_DOC_STATUS_POSTED,
                          tr("Saving with posting…"),
                          tr("Save the selected documents with posting?"));
}

void RStoreDocumentsReport::processSelectedStatus(int status, const QString &progressTitle, const QString &confirmText)
{
    const QStringList ids = selectedDocumentIds();
    if (ids.isEmpty()) {
        C5Message::info(tr("Select documents first"));
        return;
    }

    QString question = confirmText;
    if (ids.size() > 1) {
        question += QStringLiteral(" (%1)").arg(ids.size());
    }
    if (C5Message::question(question) != QDialog::Accepted) {
        return;
    }

    QJsonArray idsArray;
    for (const QString &id : ids) {
        idsArray.append(id);
    }

    auto webSuppress = std::make_unique<NInterfaceProgressSuppressor>();

    QProgressDialog progress(progressTitle, tr("Cancel"), 0, ids.size(), this);
    progress.setWindowModality(Qt::ApplicationModal);
    progress.setMinimumDuration(0);
    progress.setValue(0);
    progress.setLabelText(tr("Starting…"));
    progress.show();
    QCoreApplication::processEvents();

    QJsonObject startResponse;
    QString startError;
    if (!syncQuery(QStringLiteral("/engine/v2/common/store-move/set-status-batch"),
                   {{QStringLiteral("ids"), idsArray}, {QStringLiteral("status"), status}},
                   startResponse,
                   startError)) {
        progress.close();
        webSuppress.reset();
        C5Message::error(startError.isEmpty() ? tr("Request failed") : startError);
        return;
    }

    const QString jobId = startResponse.value(QStringLiteral("job_id")).toString();
    if (jobId.isEmpty()) {
        progress.close();
        webSuppress.reset();
        C5Message::error(tr("Server did not start the job"));
        return;
    }

    QJsonObject result;
    QString jobError;
    bool cancelled = false;
    bool cancelSent = false;
    int pollFailures = 0;
    constexpr int kMaxPollFailures = 5;

    while (true) {
        if (!cancelSent && progress.wasCanceled()) {
            cancelSent = true;
            progress.setCancelButton(nullptr);
            progress.setLabelText(tr("Cancelling…"));
            QCoreApplication::processEvents();
            QJsonObject cancelResponse;
            QString cancelError;
            syncQuery(QStringLiteral("/engine/v2/common/jobs/cancel"),
                      {{QStringLiteral("id"), jobId}},
                      cancelResponse,
                      cancelError);
        }

        QEventLoop wait;
        QTimer::singleShot(500, &wait, &QEventLoop::quit);
        wait.exec();
        QCoreApplication::processEvents();

        QJsonObject statusResponse;
        QString statusError;
        if (!syncQuery(QStringLiteral("/engine/v2/common/jobs/status"),
                       {{QStringLiteral("id"), jobId}},
                       statusResponse,
                       statusError)) {
            if (++pollFailures < kMaxPollFailures) {
                continue;
            }
            progress.close();
            webSuppress.reset();
            C5Message::error(statusError.isEmpty() ? tr("Request failed") : statusError);
            return;
        }
        pollFailures = 0;

        if (!statusResponse.value(QStringLiteral("done")).toBool()) {
            const QJsonObject prog = statusResponse.value(QStringLiteral("progress")).toObject();
            const int done = prog.value(QStringLiteral("done")).toInt();
            const int total = prog.value(QStringLiteral("total")).toInt(ids.size());
            if (total > 0) {
                progress.setMaximum(total);
            }
            progress.setValue(qBound(0, done, progress.maximum()));
            if (cancelSent || statusResponse.value(QStringLiteral("cancel_requested")).toBool()) {
                progress.setLabelText(tr("Cancelling… %1 / %2").arg(done).arg(progress.maximum()));
            } else {
                progress.setLabelText(tr("Processing %1 / %2").arg(done).arg(progress.maximum()));
            }
            QCoreApplication::processEvents();
            continue;
        }

        cancelled = statusResponse.value(QStringLiteral("cancelled")).toBool();
        if (statusResponse.contains(QStringLiteral("error"))) {
            jobError = statusResponse.value(QStringLiteral("error")).toString();
            if (jobError.isEmpty()) {
                jobError = tr("Job failed");
            }
        } else {
            result = statusResponse.value(QStringLiteral("result")).toObject();
            if (result.value(QStringLiteral("cancelled")).toBool()) {
                cancelled = true;
            }
        }
        break;
    }

    progress.setValue(progress.maximum());
    progress.setLabelText(cancelled ? tr("Cancelled") : tr("Done"));
    QCoreApplication::processEvents();
    progress.close();
    webSuppress.reset();

    if (!jobError.isEmpty()) {
        C5Message::error(jobError);
        getData();
        return;
    }

    const int okCount = result.value(QStringLiteral("ok")).toInt();
    const int totalCount = result.value(QStringLiteral("total")).toInt(ids.size());
    const int processedCount = result.value(QStringLiteral("processed")).toInt(okCount);
    const QJsonArray errorsJson = result.value(QStringLiteral("errors")).toArray();

    QStringList errors;
    for (const QJsonValue &v : errorsJson) {
        const QJsonObject row = v.toObject();
        const QString id = row.value(QStringLiteral("id")).toString();
        const QString err = row.value(QStringLiteral("error")).toString();
        errors.append(QStringLiteral("%1 — %2").arg(id.left(8), err.isEmpty() ? tr("Failed") : err));
    }

    const QString summary = cancelled
        ? tr("Cancelled: %1 ok, processed %2 / %3").arg(okCount).arg(processedCount).arg(totalCount)
        : tr("Done: %1 / %2").arg(okCount).arg(totalCount);

    if (!errors.isEmpty()) {
        QTemporaryFile tmp(QDir::temp().filePath(QStringLiteral("store_docs_status_XXXXXX.txt")));
        tmp.setAutoRemove(false);
        if (tmp.open()) {
            QTextStream out(&tmp);
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
            out.setCodec("UTF-8");
#endif
            out << progressTitle << QLatin1Char('\n');
            out << summary << QLatin1Char('\n');
            out << QString(60, QLatin1Char('-')) << QLatin1Char('\n');
            for (const QString &line : errors) {
                out << line << QLatin1Char('\n');
            }
            const QString errPath = tmp.fileName();
            tmp.close();
            if (!QProcess::startDetached(QStringLiteral("notepad.exe"), {errPath})) {
                QDesktopServices::openUrl(QUrl::fromLocalFile(errPath));
            }
        } else {
            C5Message::error(summary + QLatin1Char('\n') + errors.join(QLatin1Char('\n')));
        }
    } else {
        C5Message::info(summary);
    }

    getData();
}
