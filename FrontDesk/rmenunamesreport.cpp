#include "rmenunamesreport.h"
#include <QTableView>
#include "c5user.h"
#include "dlgconfirmnumber.h"
#include "dlgmenuname.h"
#include "ninterface.h"
#include "ui_rabstracteditorreport.h"

RMenuNamesReport::RMenuNamesReport(const QString &title, QIcon icon, const QString &editorName, QWidget *parent)
    : RAbstractEditorReport(title, icon, editorName, parent)
{
    setDeferredLoad(true);
    connect(ui->tbl, &QTableView::doubleClicked, this, [this](const QModelIndex &index) {
        if(!index.isValid()) {
            return;
        }

        const QModelIndex srcIndex = reportMapViewIndexToSource(index);
        if(!srcIndex.isValid()) {
            return;
        }

        openEditor(reportSourceCellData(srcIndex.row(), 0).toInt());
    });
}

void RMenuNamesReport::newData()
{
    openEditor(0);
}

void RMenuNamesReport::removeAction()
{
    const int id = selectedRowId();
    if(id <= 0) {
        return;
    }

    QString menuName;
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if(srcIndex.isValid()) {
        menuName = reportSourceCellData(srcIndex.row(), 1).toString().trimmed();
    }
    const QString message = tr("All dishes of menu \"%1\" (including QR menu) will be deleted. This cannot be undone.")
                                .arg(menuName.isEmpty() ? QString::number(id) : menuName);
    if(!DlgConfirmNumber::ask(this, tr("Delete menu name"), message)) {
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/menunames/remove"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("f_id"), id}},
                      [this](const QJsonObject &) { reloadReport(); },
                      [](const QJsonObject &) { return false; },
                      true);
}

void RMenuNamesReport::openEditor(int id)
{
    DlgMenuName dlg(mUser, id, this);
    if(dlg.exec() == QDialog::Accepted) {
        reloadReport();
    }
}

int RMenuNamesReport::selectedRowId() const
{
    const QModelIndex index = ui->tbl->currentIndex();
    if(!index.isValid()) {
        return 0;
    }

    const QModelIndex srcIndex = reportMapViewIndexToSource(index);
    if(!srcIndex.isValid()) {
        return 0;
    }

    return reportSourceCellData(srcIndex.row(), 0).toInt();
}
