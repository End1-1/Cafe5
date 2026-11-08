#include "rgoodscommentsreport.h"
#include <QDialog>
#include <QTableView>
#include "c5message.h"
#include "c5user.h"
#include "dlggoodscomment.h"
#include "ninterface.h"
#include "ui_rabstracteditorreport.h"

RGoodsCommentsReport::RGoodsCommentsReport(const QString &title, QIcon icon, const QString &editorName, QWidget *parent)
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

void RGoodsCommentsReport::newData()
{
    openEditor(0);
}

void RGoodsCommentsReport::removeAction()
{
    const int id = selectedRowId();
    if(id <= 0) {
        return;
    }

    if(C5Message::question(tr("Delete selected goods comment?")) != QDialog::Accepted) {
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/goodscomments/remove"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("f_id"), id}},
                      [this](const QJsonObject &) { reloadReport(); },
                      [](const QJsonObject &) { return false; },
                      true);
}

void RGoodsCommentsReport::openEditor(int id)
{
    DlgGoodsComment dlg(mUser, id, this);
    if(dlg.exec() == QDialog::Accepted) {
        reloadReport();
    }
}

int RGoodsCommentsReport::selectedRowId() const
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
