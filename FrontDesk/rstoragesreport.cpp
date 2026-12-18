#include "rstoragesreport.h"
#include <QDialog>
#include "c5message.h"
#include "c5user.h"
#include "c5utils.h"
#include "dlgconfirmnumber.h"
#include "dlgstorage.h"
#include "ninterface.h"
#include "ui_rabstracteditorreport.h"

RStoragesReport::RStoragesReport(const QString &title, QIcon icon, const QString &editorName,
                                 QWidget *parent)
    : RAbstractEditorReport(title, icon, editorName, parent)
{
    setDeferredLoad(true);
}

void RStoragesReport::on_tbl_doubleClicked(const QModelIndex &index)
{
    if (!index.isValid()) {
        return;
    }

    const QModelIndex srcIndex = reportMapViewIndexToSource(index);
    if (!srcIndex.isValid()) {
        return;
    }

    openEditor(reportSourceCellData(srcIndex.row(), 0).toInt());
}

void RStoragesReport::newData()
{
    openEditor(0);
}

void RStoragesReport::removeAction()
{
    const int id = selectedRowId();
    if (id <= 0) {
        return;
    }
    if (!mUser || mUser->id() != 1) {
        C5Message::error(tr("Only superadmin can delete storage"));
        return;
    }

    QString storageName;
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if (srcIndex.isValid()) {
        storageName = reportSourceCellData(srcIndex.row(), 1).toString().trimmed();
    }

    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/get-item"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("editor"), mEditorName}, {QStringLiteral("id"), id}},
                       [this, id, storageName](const QJsonObject &jdoc) {
                           const QJsonObject row = jdoc.value(QStringLiteral("row")).toObject();
                           const QString name = storageName.isEmpty()
                                                   ? row.value(QStringLiteral("f_name")).toString().trimmed()
                                                   : storageName;
                           QString message = tr("The entire storage \"%1\" will be deleted, including all stock movements and documents. This cannot be undone.")
                                                 .arg(name.isEmpty() ? QString::number(id) : name);
                           if (row.value(QStringLiteral("has_purchase_debt")).toInt() == 1) {
                               message += QStringLiteral("\n\n");
                               message += tr("WARNING: this storage has purchases that created supplier debt (%1 docs, debt %2). Debts for these purchases will also be deleted.")
                                              .arg(row.value(QStringLiteral("purchase_debt_count")).toInt())
                                              .arg(float_str(row.value(QStringLiteral("purchase_debt_sum")).toDouble(), 2));
                           }
                           if (!DlgConfirmNumber::ask(this, tr("Delete storage"), message)) {
                               return;
                           }

                           NInterface::query(QStringLiteral("/engine/v2/officen/editors/remove"),
                                             mUser->mSessionKey,
                                             this,
                                             {{QStringLiteral("editor"), mEditorName},
                                              {QStringLiteral("f_id"), id}},
                                             [this](const QJsonObject &) { reloadReport(); },
                                             [](const QJsonObject &) { return false; },
                                             true);
                       });
}

void RStoragesReport::openEditor(int id)
{
    DlgStorage dlg(mUser, id, this);
    if (dlg.exec() == QDialog::Accepted) {
        reloadReport();
    }
}

int RStoragesReport::selectedRowId() const
{
    const QModelIndex index = ui->tbl->currentIndex();
    if (!index.isValid()) {
        return 0;
    }

    const QModelIndex srcIndex = reportMapViewIndexToSource(index);
    if (!srcIndex.isValid()) {
        return 0;
    }

    return reportSourceCellData(srcIndex.row(), 0).toInt();
}
