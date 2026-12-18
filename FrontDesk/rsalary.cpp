#include "rsalary.h"

#include <QAbstractItemModel>
#include <QAction>
#include <QDate>
#include <QIcon>
#include <QJsonArray>
#include <QJsonDocument>
#include <QMenu>
#include <QPointer>
#include <QTableView>
#include <QTimer>
#include "c5config.h"
#include "c5message.h"
#include "c5user.h"
#include "c5utils.h"
#include "dlgsalarypay.h"
#include "ninterface.h"
#include "rfilterdialog.h"
#include "ui_rabstracteditorreport.h"

namespace {
constexpr int kColName = 0;
constexpr int kColDebt = 1;
constexpr int kColStaff = 2;
}

RSalary::RSalary(const QString &title, QIcon icon, const QString &editorName)
    : RAbstractEditorReport(title, icon, editorName)
{
    ui->tbl->setContextMenuPolicy(Qt::CustomContextMenu);
    connect(ui->tbl, &QWidget::customContextMenuRequested, this, &RSalary::showSalaryContextMenu);
    if (QAbstractItemModel *model = ui->tbl->model()) {
        connect(model, &QAbstractItemModel::modelReset, this, [this]() {
            QTimer::singleShot(0, this, [this]() {
                const int viewMode = filterObject(QStringLiteral("viewmode")).value(QStringLiteral("viewmode")).toInt(1);
                if (viewMode != 1 || !ui->tbl->model() || ui->tbl->model()->columnCount() <= kColStaff) {
                    return;
                }
                ui->tbl->setColumnHidden(kColStaff, true);
                ui->tblTotal->setColumnHidden(kColStaff, true);
            });
        });
    }
}

void RSalary::showSalaryContextMenu(const QPoint &pos)
{
    const QModelIndex index = ui->tbl->indexAt(pos);
    if (!index.isValid()) {
        return;
    }
    ui->tbl->setCurrentIndex(index);

    const int viewMode = filterObject(QStringLiteral("viewmode")).value(QStringLiteral("viewmode")).toInt(1);
    if (viewMode != 1) {
        return;
    }

    int staffId = 0;
    QString name;
    double debt = 0;
    if (!selectedSalaryRow(&staffId, &name, &debt)) {
        return;
    }

    QMenu menu(this);
    QAction *actPay = menu.addAction(QIcon(QStringLiteral(":/salary.png")), tr("Issue salary"));
    connect(actPay, &QAction::triggered, this, [this, staffId, name, debt]() {
        issueSalary(staffId, name, debt);
    });
    QAction *actHistory = menu.addAction(QIcon(QStringLiteral(":/report.png")), tr("Show accrual and payment history"));
    connect(actHistory, &QAction::triggered, this, [this, staffId, name]() {
        showAccrualHistory(staffId, name);
    });
    menu.exec(ui->tbl->viewport()->mapToGlobal(pos));
}

bool RSalary::selectedSalaryRow(int *staffId, QString *name, double *debt) const
{
    const QModelIndex viewIndex = ui->tbl->currentIndex();
    if (!viewIndex.isValid()) {
        return false;
    }
    const QModelIndex srcIndex = reportMapViewIndexToSource(viewIndex);
    if (!srcIndex.isValid()) {
        return false;
    }

    const int id = reportSourceCellData(srcIndex.row(), kColStaff).toInt();
    if (id <= 0) {
        return false;
    }
    if (staffId) {
        *staffId = id;
    }
    if (name) {
        *name = reportSourceCellData(srcIndex.row(), kColName).toString().trimmed();
    }
    if (debt) {
        const QVariant value = reportSourceCellData(srcIndex.row(), kColDebt);
        bool ok = false;
        double parsed = value.toDouble(&ok);
        if (!ok) {
            parsed = str_float(value.toString());
        }
        *debt = parsed;
    }
    return true;
}

void RSalary::showAccrualHistory(int staffId, const QString &name)
{
    constexpr int kDetailedMode = 3;
    const QString prefix = QStringLiteral("%1_%2").arg(mEditorName).arg(kDetailedMode);

    const QString userKey = QStringLiteral("rfilter_%1_user").arg(prefix);
    const QString userNameKey = userKey + QStringLiteral("_name");
    const QString groupKey = QStringLiteral("rfilter_%1_group").arg(prefix);
    const QString groupNameKey = groupKey + QStringLiteral("_name");
    const QVariant prevUser = __c5config.getRegValue(userKey);
    const QVariant prevUserName = __c5config.getRegValue(userNameKey);
    const QVariant prevGroup = __c5config.getRegValue(groupKey);
    const QVariant prevGroupName = __c5config.getRegValue(groupNameKey);

    __c5config.setRegValue(userKey, staffId);
    __c5config.setRegValue(userNameKey, name);
    __c5config.setRegValue(groupKey, 0);
    __c5config.setRegValue(groupNameKey, QString());

    QJsonArray values;
    const QString stored = __c5config.getRegValue(QStringLiteral("filter_values_%1").arg(prefix)).toString();
    if(!stored.isEmpty()) {
        values = QJsonDocument::fromJson(stored.toUtf8()).array();
    }
    if(!RFilterDialog::datesPinned(mEditorName)) {
        RFilterDialog::resetDatesToToday(values);
    }

    if(!editReportFilter(prefix, values)) {
        __c5config.setRegValue(userKey, prevUser);
        __c5config.setRegValue(userNameKey, prevUserName);
        __c5config.setRegValue(groupKey, prevGroup);
        __c5config.setRegValue(groupNameKey, prevGroupName);
        return;
    }

    const int oldMode = viewModeValue();
    if(oldMode >= 0 && oldMode != kDetailedMode) {
        const QByteArray json = QJsonDocument(reportFilterValues()).toJson(QJsonDocument::Compact);
        __c5config.setRegValue(QStringLiteral("filter_values_%1_%2").arg(mEditorName).arg(oldMode),
                               QString::fromUtf8(json));
    }

    replaceFilterValues(values);
    setFilterValue(QStringLiteral("viewmode"), kDetailedMode);
    if(filterObject(QStringLiteral("user")).value(QStringLiteral("user")).toInt() <= 0) {
        setFilterValue(QStringLiteral("user"), staffId);
    }
    persistCurrentFilters();
    checkViewModeButton(kDetailedMode);
    getData();
}

void RSalary::issueSalary(int staffId, const QString &name, double debt)
{
    DlgSalaryPay dlg(this);
    dlg.setEmployee(staffId, name, debt);
    if (dlg.exec() != QDialog::Accepted) {
        return;
    }

    QJsonObject params;
    params.insert(QStringLiteral("staff"), staffId);
    params.insert(QStringLiteral("amount"), dlg.amount());
    params.insert(QStringLiteral("cashbox_id"), dlg.cashboxId());
    params.insert(QStringLiteral("payment_type_id"), dlg.paymentTypeId());
    params.insert(QStringLiteral("date"), QDate::currentDate().toString(QStringLiteral("yyyy-MM-dd")));
    sendPay(params);
}

void RSalary::sendPay(QJsonObject params)
{
    QPointer<RSalary> self(this);
    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/pay-one"),
                       mUser->mSessionKey,
                       this,
                       params,
                       [self](const QJsonObject &) {
                           if (!self) {
                               return;
                           }
                           C5Message::info(tr("Salary issued"));
                           self->getData();
                       });
}
