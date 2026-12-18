#include "rconsumedgoods.h"
#include "ui_rconsumedgoods.h"

#include "c5message.h"
#include "c5user.h"
#include "ninterface.h"
#include "rconsumedgoodstable.h"
#include "rconsumedgoodstree.h"

#include <QCoreApplication>
#include <QDesktopServices>
#include <QDialog>
#include <QDir>
#include <QEventLoop>
#include <QJsonArray>
#include <QJsonObject>
#include <QProcess>
#include <QProgressDialog>
#include <QShowEvent>
#include <QTabWidget>
#include <QTemporaryFile>
#include <QTextStream>
#include <QTimer>
#include <QToolBar>
#include <QUrl>
#include <memory>

RConsumedGoods::RConsumedGoods(C5User *user, const QString &title, QIcon icon)
    : C5Widget()
    , ui(new Ui::RConsumedGoods)
{
    ui->setupUi(this);
    mUser = user;
    fLabel = title;
    fIcon = icon;
    setupTabs();
    connect(ui->tabWidget, &QTabWidget::currentChanged, this, &RConsumedGoods::onTabChanged);
}

RConsumedGoods::~RConsumedGoods()
{
    delete ui;
}

void RConsumedGoods::setupTabs()
{
    mTree = new RConsumedGoodsTree(mUser, tr("Dishes and consumption"), fIcon, this);
    ui->tabWidget->addTab(mTree, tr("Dishes and consumption"));

    mTable = new RConsumedGoodsTable(tr("Only consumed goods"), fIcon, QStringLiteral("form_consumed_goods"), this);
    ui->tabWidget->addTab(mTable, tr("Only consumed goods"));

    propagateUserToReports();
}

void RConsumedGoods::propagateUserToReports()
{
    for (int i = 0; i < ui->tabWidget->count(); ++i) {
        if (auto *child = qobject_cast<C5Widget *>(ui->tabWidget->widget(i))) {
            child->mUser = mUser;
        }
    }
}

C5Widget *RConsumedGoods::activeChildWidget() const
{
    return qobject_cast<C5Widget *>(ui->tabWidget->currentWidget());
}

void RConsumedGoods::ensureTabLoaded(int index)
{
    if (index < 0 || mLoadedTabIndexes.contains(index)) {
        return;
    }

    propagateUserToReports();

    QWidget *w = ui->tabWidget->widget(index);
    if (auto *table = qobject_cast<RConsumedGoodsTable *>(w)) {
        table->reloadReport();
    } else if (!qobject_cast<RConsumedGoodsTree *>(w)) {
        return;
    }

    mLoadedTabIndexes.insert(index);
}

void RConsumedGoods::onTabChanged(int index)
{
    ensureTabLoaded(index);
    syncToolbarFromActiveReport();
}

void RConsumedGoods::openOnlyConsumedWithFilter(const QJsonArray &filterValues)
{
    if (!mTable || !ui) {
        return;
    }
    mTable->overrideFilterValues(filterValues);
    const int tableIndex = ui->tabWidget->indexOf(mTable);
    if (tableIndex >= 0) {
        ui->tabWidget->setCurrentIndex(tableIndex);
        mLoadedTabIndexes.remove(tableIndex);
        ensureTabLoaded(tableIndex);
    }
    syncToolbarFromActiveReport();
}

void RConsumedGoods::showEvent(QShowEvent *e)
{
    C5Widget::showEvent(e);
    propagateUserToReports();
    ensureTabLoaded(ui->tabWidget->currentIndex());
    syncToolbarFromActiveReport();
}

void RConsumedGoods::hotKey(const QString &key)
{
    if (C5Widget *child = activeChildWidget()) {
        child->hotKey(key);
        return;
    }
    C5Widget::hotKey(key);
}

QToolBar *RConsumedGoods::toolBar()
{
    if (!fToolBar) {
        fToolBar = new QToolBar();
        fToolBar->setToolButtonStyle(Qt::ToolButtonTextUnderIcon);
    }
    syncToolbarFromActiveReport();
    return fToolBar;
}

void RConsumedGoods::syncToolbarFromActiveReport()
{
    if (!fToolBar) {
        return;
    }

    fToolBar->clear();
    mRecalcActionInserted = false;
    propagateUserToReports();

    C5Widget *child = activeChildWidget();
    if (!child) {
        return;
    }

    QToolBar *innerToolbar = child->toolBar();
    if (innerToolbar) {
        for (QAction *src : innerToolbar->actions()) {
            QAction *action = fToolBar->addAction(src->icon(), src->text());
            action->setToolTip(src->toolTip());
            action->setEnabled(src->isEnabled());
            connect(action, &QAction::triggered, src, &QAction::trigger);
        }
    }

    if (!mRecalcActionInserted) {
        fToolBar->addAction(QIcon(QStringLiteral(":/goods_store.png")),
                            tr("Recalculate\nstore output"),
                            this,
                            [this] { recalculateStoreOutput(); });
        mRecalcActionInserted = true;
    }
}

void RConsumedGoods::reloadActiveReport()
{
    if (auto *tree = qobject_cast<RConsumedGoodsTree *>(activeChildWidget())) {
        tree->query();
    } else if (auto *table = qobject_cast<RConsumedGoodsTable *>(activeChildWidget())) {
        table->reloadReport();
    }
}

QJsonArray RConsumedGoods::activeFilterForRecalc() const
{
    if (auto *tree = qobject_cast<RConsumedGoodsTree *>(activeChildWidget())) {
        const QJsonObject fo = tree->reportFilter();
        QJsonArray out;
        for (auto it = fo.begin(); it != fo.end(); ++it) {
            out.append(QJsonObject{{it.key(), it.value()}});
        }
        return out;
    }
    if (auto *table = qobject_cast<RConsumedGoodsTable *>(activeChildWidget())) {
        return table->reportFilterValues();
    }
    return {};
}

bool RConsumedGoods::syncQuery(const QString &route, const QJsonObject &params, QJsonObject &response, QString &error)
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

void RConsumedGoods::recalculateStoreOutput()
{
    if (C5Message::question(tr("Recalculate store output for the selected period?\n"
                               "Existing write-offs will be removed and sales will be posted again."))
        != QDialog::Accepted) {
        return;
    }

    auto webSuppress = std::make_unique<NInterfaceProgressSuppressor>();

    QProgressDialog progress(tr("Recalculating store output…"), tr("Cancel"), 0, 0, this);
    progress.setWindowModality(Qt::ApplicationModal);
    progress.setMinimumDuration(0);
    progress.setValue(0);
    progress.setLabelText(tr("Starting…"));
    progress.show();
    QCoreApplication::processEvents();

    QJsonObject startResponse;
    QString startError;
    if (!syncQuery(QStringLiteral("/engine/v2/officen/editors/recalc-sales-batch"),
                   {{QStringLiteral("editor"), QStringLiteral("form_consumed_goods")},
                    {QStringLiteral("filter"), activeFilterForRecalc()}},
                   startResponse,
                   startError)) {
        progress.close();
        webSuppress.reset();
        C5Message::error(startError.isEmpty() ? tr("Request failed") : startError);
        return;
    }

    if (startResponse.value(QStringLiteral("empty")).toBool()) {
        progress.close();
        webSuppress.reset();
        C5Message::info(tr("No closed sales found for the selected period"));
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
            const int total = prog.value(QStringLiteral("total")).toInt();
            if (total > 0) {
                progress.setMaximum(total);
            }
            progress.setValue(qBound(0, done, progress.maximum() > 0 ? progress.maximum() : done));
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
        reloadActiveReport();
        return;
    }

    const int okCount = result.value(QStringLiteral("ok")).toInt();
    const int totalCount = result.value(QStringLiteral("total")).toInt();
    const int processedCount = result.value(QStringLiteral("processed")).toInt(okCount);
    const QJsonArray errorsJson = result.value(QStringLiteral("errors")).toArray();

    QStringList errors;
    for (const QJsonValue &v : errorsJson) {
        const QJsonObject row = v.toObject();
        const QString label = row.value(QStringLiteral("label")).toString();
        const QString id = row.value(QStringLiteral("id")).toString();
        const QString err = row.value(QStringLiteral("error")).toString();
        const QString who = !label.isEmpty() ? label : (!id.isEmpty() ? id.left(8) : tr("Unknown"));
        errors.append(QStringLiteral("%1 — %2").arg(who, err.isEmpty() ? tr("Failed") : err));
    }

    const QString summary = cancelled
        ? tr("Cancelled: %1 ok, processed %2 / %3").arg(okCount).arg(processedCount).arg(totalCount)
        : tr("Done: %1 / %2").arg(okCount).arg(totalCount);

    if (!errors.isEmpty()) {
        QTemporaryFile tmp(QDir::temp().filePath(QStringLiteral("consumed_goods_recalc_XXXXXX.txt")));
        tmp.setAutoRemove(false);
        if (tmp.open()) {
            QTextStream out(&tmp);
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
            out.setCodec("UTF-8");
#endif
            out << tr("Consumed goods — store output recalculation errors") << QLatin1Char('\n');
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

    reloadActiveReport();
}
