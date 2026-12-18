#include "dlgsolditemcorrectcogs.h"
#include "ui_dlgsolditemcorrectcogs.h"

#include <QCoreApplication>
#include <QEventLoop>
#include <QHeaderView>
#include <QJsonArray>
#include <QJsonObject>
#include <QMetaObject>
#include <QProgressDialog>
#include <QTableWidgetItem>

#include "c5message.h"
#include "c5user.h"
#include "ninterface.h"

#include <memory>

namespace {

QTableWidgetItem *makeCorrectCogsItem(const QString &text, Qt::Alignment align = Qt::AlignLeft | Qt::AlignVCenter)
{
    auto *item = new QTableWidgetItem(text);
    item->setFlags(item->flags() & ~Qt::ItemIsEditable);
    item->setTextAlignment(align);
    return item;
}

} // namespace

DlgSoldItemCorrectCogs::DlgSoldItemCorrectCogs(C5User *user,
                                               const QString &date1,
                                               const QString &date2,
                                               int groupId,
                                               int fiscalReceipt,
                                               int viewMode,
                                               int goodsId,
                                               const QString &goodsName,
                                               QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgSoldItemCorrectCogs)
    , mUser(user)
    , mDate1(date1)
    , mDate2(date2)
    , mGroupId(groupId)
    , mFiscalReceipt(fiscalReceipt)
    , mViewMode(viewMode > 0 ? viewMode : 1)
    , mGoodsId(goodsId)
    , mGoodsName(goodsName)
{
    ui->setupUi(this);
    setWindowModality(Qt::WindowModal);
    setAttribute(Qt::WA_DeleteOnClose, false);

    if (mGoodsId > 0 && !mGoodsName.isEmpty()) {
        setWindowTitle(tr("Correct COGS") + QStringLiteral(": ") + mGoodsName);
    }

    for (int c = 2; c <= 10; ++c) {
        ui->tbl->horizontalHeader()->setSectionResizeMode(c, QHeaderView::ResizeToContents);
    }
    ui->tbl->horizontalHeader()->setSectionResizeMode(0, QHeaderView::ResizeToContents);
    ui->tbl->horizontalHeader()->setSectionResizeMode(1, QHeaderView::Stretch);

    connect(ui->btnClose, &QPushButton::clicked, this, &QDialog::reject);
    connect(ui->btnApply, &QPushButton::clicked, this, &DlgSoldItemCorrectCogs::onApply);

    // Defer so the dialog paints before the blocking progress loop.
    QMetaObject::invokeMethod(this, [this] { loadPreview(); }, Qt::QueuedConnection);
}

DlgSoldItemCorrectCogs::~DlgSoldItemCorrectCogs()
{
    delete ui;
}

QJsonObject DlgSoldItemCorrectCogs::baseParams() const
{
    QJsonObject params{
        {QStringLiteral("editor"), QStringLiteral("form_sold_items")},
        {QStringLiteral("date1"), mDate1},
        {QStringLiteral("date2"), mDate2},
        {QStringLiteral("group_id"), mGroupId},
        {QStringLiteral("fiscal_receipt"), mFiscalReceipt},
        {QStringLiteral("viewmode"), mViewMode},
        {QStringLiteral("filter"),
         QJsonArray{
             QJsonObject{{QStringLiteral("date1"), mDate1}},
             QJsonObject{{QStringLiteral("date2"), mDate2}},
             QJsonObject{{QStringLiteral("group_id"), mGroupId}},
             QJsonObject{{QStringLiteral("fiscal_receipt"), mFiscalReceipt}},
             QJsonObject{{QStringLiteral("viewmode"), mViewMode}},
         }},
    };
    if (mGoodsId > 0) {
        params.insert(QStringLiteral("goods_id"), mGoodsId);
    }
    return params;
}

bool DlgSoldItemCorrectCogs::syncQuery(const QString &route, const QJsonObject &params, QJsonObject &response,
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

void DlgSoldItemCorrectCogs::loadPreview()
{
    ui->lbHeader->setText(tr("Loading..."));
    ui->lbSummary->clear();
    ui->lbSkipped->clear();
    ui->tbl->setRowCount(0);
    ui->btnApply->setEnabled(false);
    mPlanRows = QJsonArray();

    auto webSuppress = std::make_unique<NInterfaceProgressSuppressor>();

    QProgressDialog progress(tr("Correct COGS"), tr("Cancel"), 0, 1, this);
    progress.setWindowModality(Qt::ApplicationModal);
    progress.setMinimumDuration(0);
    progress.setValue(0);
    progress.setLabelText(tr("Loading component list…"));
    progress.show();
    QCoreApplication::processEvents();

    QJsonObject listResponse;
    QString error;
    if (!syncQuery(QStringLiteral("/engine/v2/officen/editors/correct-cogs-list"),
                   baseParams(),
                   listResponse,
                   error)) {
        webSuppress.reset();
        progress.close();
        C5Message::error(error);
        ui->lbHeader->setText(tr("Failed to load component list"));
        return;
    }

    const QJsonArray items = listResponse.value(QStringLiteral("items")).toArray();
    if (items.isEmpty()) {
        webSuppress.reset();
        progress.close();
        const QString msg = listResponse.value(QStringLiteral("message")).toString();
        ui->lbHeader->setText(msg.isEmpty() ? tr("Nothing to correct") : msg);
        return;
    }

    progress.setMaximum(items.size());
    progress.setValue(0);

    QStringList skipped;

    for (int i = 0; i < items.size(); ++i) {
        if (progress.wasCanceled()) {
            ui->lbHeader->setText(tr("Cancelled"));
            break;
        }

        const QJsonObject item = items.at(i).toObject();
        const QString itemName = item.value(QStringLiteral("f_item_name")).toString();
        const QString label = itemName;

        progress.setLabelText(tr("Average price: %1 (%2 / %3)").arg(label).arg(i + 1).arg(items.size()));
        progress.setValue(i);
        QCoreApplication::processEvents();

        QJsonObject req = baseParams();
        req.insert(QStringLiteral("item_id"), item.value(QStringLiteral("f_item_id")).toInt());
        req.insert(QStringLiteral("item_name"), itemName);
        req.insert(QStringLiteral("qty_used"), item.value(QStringLiteral("qty_used")).toDouble());
        req.insert(QStringLiteral("cogs_old"), item.value(QStringLiteral("cogs_old")).toDouble());
        req.insert(QStringLiteral("rows"), item.value(QStringLiteral("f_rows")).toInt());

        QJsonObject plan;
        QString oneError;
        if (!syncQuery(QStringLiteral("/engine/v2/officen/editors/correct-cogs-item-plan"),
                       req,
                       plan,
                       oneError)) {
            skipped.append(QStringLiteral("%1 — %2").arg(label, oneError.isEmpty() ? tr("Failed") : oneError));
            continue;
        }

        if (!plan.value(QStringLiteral("ok")).toBool()) {
            skipped.append(QStringLiteral("%1 — %2")
                               .arg(label, plan.value(QStringLiteral("reason")).toString(tr("Skipped"))));
            continue;
        }

        mPlanRows.append(plan);
    }

    progress.setValue(items.size());
    progress.setLabelText(tr("Done"));
    QCoreApplication::processEvents();
    progress.close();
    webSuppress.reset();

    if (mGoodsId > 0 && !mGoodsName.isEmpty()) {
        ui->lbHeader->setText(tr("%1 — %2 … %3").arg(mGoodsName, mDate1, mDate2));
    } else {
        ui->lbHeader->setText(tr("Period %1 … %2").arg(mDate1, mDate2));
    }

    if (!skipped.isEmpty()) {
        ui->lbSkipped->setText(tr("Skipped: %1").arg(skipped.join(QStringLiteral("; "))));
    } else {
        ui->lbSkipped->clear();
    }

    fillTable();
    refreshSummary();
    ui->btnApply->setEnabled(!mPlanRows.isEmpty());
}

void DlgSoldItemCorrectCogs::fillTable()
{
    ui->tbl->setRowCount(mPlanRows.size());
    for (int r = 0; r < mPlanRows.size(); ++r) {
        const QJsonObject row = mPlanRows.at(r).toObject();
        ui->tbl->setItem(r, 0, makeCorrectCogsItem(row.value(QStringLiteral("f_store_name")).toString()));
        ui->tbl->setItem(r, 1, makeCorrectCogsItem(row.value(QStringLiteral("f_item_name")).toString()));
        ui->tbl->setItem(r, 2, makeCorrectCogsItem(row.value(QStringLiteral("f_qty_open")).toString(),
                                                   Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 3, makeCorrectCogsItem(row.value(QStringLiteral("f_sum_open")).toString(),
                                                   Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 4, makeCorrectCogsItem(row.value(QStringLiteral("f_qty_in")).toString(),
                                                   Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 5, makeCorrectCogsItem(row.value(QStringLiteral("f_sum_in")).toString(),
                                                   Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 6, makeCorrectCogsItem(row.value(QStringLiteral("f_avg_price")).toString(),
                                                   Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 7, makeCorrectCogsItem(row.value(QStringLiteral("f_qty_used")).toString(),
                                                   Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 8, makeCorrectCogsItem(row.value(QStringLiteral("f_cogs_old")).toString(),
                                                   Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 9, makeCorrectCogsItem(row.value(QStringLiteral("f_cogs_new")).toString(),
                                                   Qt::AlignRight | Qt::AlignVCenter));
        ui->tbl->setItem(r, 10, makeCorrectCogsItem(row.value(QStringLiteral("f_delta")).toString(),
                                                    Qt::AlignRight | Qt::AlignVCenter));
    }
}

void DlgSoldItemCorrectCogs::refreshSummary()
{
    double sumOld = 0.0;
    double sumNew = 0.0;
    for (const QJsonValue &v : mPlanRows) {
        const QJsonObject row = v.toObject();
        sumOld += row.value(QStringLiteral("cogs_old_num")).toDouble();
        sumNew += row.value(QStringLiteral("cogs_new_num")).toDouble();
    }
    ui->lbSummary->setText(tr("COGS was: %1, will be: %2, delta: %3")
                               .arg(QString::number(sumOld, 'f', 2),
                                    QString::number(sumNew, 'f', 2),
                                    QString::number(sumNew - sumOld, 'f', 2)));
}

void DlgSoldItemCorrectCogs::onApply()
{
    if (mPlanRows.isEmpty()) {
        return;
    }

    if (C5Message::question(tr("Update component COGS for sales in %1 … %2?\n"
                               "Opening stock + receipts average will be written to sale components.")
                                .arg(mDate1, mDate2))
        != QDialog::Accepted) {
        return;
    }

    ui->btnApply->setEnabled(false);

    auto webSuppress = std::make_unique<NInterfaceProgressSuppressor>();

    QProgressDialog progress(tr("Correct COGS"), tr("Cancel"), 0, mPlanRows.size(), this);
    progress.setWindowModality(Qt::ApplicationModal);
    progress.setMinimumDuration(0);
    progress.setValue(0);
    progress.show();
    QCoreApplication::processEvents();

    QStringList errors;
    int okCount = 0;
    double sumOld = 0.0;
    double sumNew = 0.0;

    for (int i = 0; i < mPlanRows.size(); ++i) {
        if (progress.wasCanceled()) {
            break;
        }

        const QJsonObject row = mPlanRows.at(i).toObject();
        const QString itemName = row.value(QStringLiteral("f_item_name")).toString();
        const QString label = itemName;

        progress.setLabelText(tr("Updating: %1 (%2 / %3)").arg(label).arg(i + 1).arg(mPlanRows.size()));
        progress.setValue(i);
        QCoreApplication::processEvents();

        QJsonObject req = baseParams();
        req.insert(QStringLiteral("item_id"), row.value(QStringLiteral("f_item_id")).toInt());
        req.insert(QStringLiteral("avg_price"), row.value(QStringLiteral("avg_price")).toDouble());

        QJsonObject oneResponse;
        QString oneError;
        if (!syncQuery(QStringLiteral("/engine/v2/officen/editors/correct-cogs-apply-item"),
                       req,
                       oneResponse,
                       oneError)) {
            errors.append(QStringLiteral("%1 — %2").arg(label, oneError.isEmpty() ? tr("Failed") : oneError));
            continue;
        }

        sumOld += row.value(QStringLiteral("cogs_old_num")).toDouble();
        sumNew += row.value(QStringLiteral("cogs_new_num")).toDouble();
        ++okCount;
    }

    progress.setValue(mPlanRows.size());
    progress.setLabelText(tr("Done"));
    QCoreApplication::processEvents();
    progress.close();
    webSuppress.reset();

    if (!errors.isEmpty()) {
        C5Message::error(tr("Updated %1 / %2\n%3")
                             .arg(okCount)
                             .arg(mPlanRows.size())
                             .arg(errors.join(QLatin1Char('\n'))));
        ui->btnApply->setEnabled(true);
        if (okCount > 0) {
            mApplied = true;
        }
        return;
    }

    mApplied = true;
    C5Message::info(tr("Updated %n component(s).\nCOGS was: %1\nCOGS now: %2\nDelta: %3", "", okCount)
                        .arg(QString::number(sumOld, 'f', 2),
                             QString::number(sumNew, 'f', 2),
                             QString::number(sumNew - sumOld, 'f', 2)));
    accept();
}
