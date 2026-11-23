#include "c5salaryeditor.h"
#include "ui_c5salaryeditor.h"

#include "dlgsalarydishsales.h"
#include <QBrush>
#include <QDate>
#include <QHeaderView>
#include <QJsonArray>
#include <QJsonObject>
#include <QPrintDialog>
#include <QPrinter>
#include <QSignalBlocker>
#include <QTextDocument>
#include <QVector>

#include "c5cache.h"
#include "c5codenameselectorfunctions.h"
#include "c5config.h"
#include "c5message.h"
#include "c5user.h"
#include "c5utils.h"
#include "dict_payment_type.h"
#include "ninterface.h"
#include "paymenttypenames.h"

namespace {

constexpr int kSalaryTypeAccrual = 1;
constexpr int kPriorDebtRole = Qt::UserRole;

const QString kRegCashbox = QStringLiteral("salary_payment_cashbox");
const QString kRegCashboxName = QStringLiteral("salary_payment_cashbox_name");
const QString kRegPaymentType = QStringLiteral("salary_payment_type");

double cellAmount(const QTableWidget *table, int row, int col)
{
    const auto *it = table->item(row, col);
    return it ? str_table_amount(it->text()) : 0.0;
}

void setMoneyCell(QTableWidget *table, int row, int col, double value, bool editable = true)
{
    auto *it = table->item(row, col);
    if (!it) {
        it = new QTableWidgetItem();
        it->setTextAlignment(Qt::AlignRight | Qt::AlignVCenter);
        table->setItem(row, col, it);
    }
    it->setText(QString::number(value, 'f', 2));
    if (!editable) {
        it->setFlags(it->flags() & ~Qt::ItemIsEditable);
    } else {
        it->setFlags(it->flags() | Qt::ItemIsEditable);
    }
}

} // namespace

C5SalaryEditor::C5SalaryEditor(QWidget *parent)
    : C5Widget(parent)
    , ui(new Ui::C5SalaryEditor)
{
    ui->setupUi(this);
    fLabel = tr("Salary accrual");
    fIcon = QIcon(":/salary.png");
    ui->deDate->setDate(QDate::currentDate());
    mOpenDate = ui->deDate->date();
    mLoadOnShow = true;
    initTable();
    initPaymentSource();
    recalcTotal();

    connect(ui->tblSalary, &QTableWidget::cellChanged, this, [this](int row, int column) {
        if (column == colFixed || column == colCalculated || column == colBonus || column == colFine) {
            updateRowTotal(row);
        } else if (column == colTotal) {
            updateRowToPay(row);
            recalcTotal();
        } else if (column == colPayment) {
            recalcTotal();
        }
    });

    connect(ui->tblSalary, &QTableWidget::cellDoubleClicked, this, [this](int row, int column) {
        if (column == colPosition) {
            ui->tblSalary->setCurrentCell(row, column);
            on_btnChangePosition_clicked();
            return;
        }

        if (column == colDishBase) {
            ui->tblSalary->setCurrentCell(row, column);
            showDishSalesDetail(row);
        }
    });

    connect(ui->deDate, &QDateEdit::dateChanged, this, [this](const QDate &d) {
        if (!d.isValid()) {
            return;
        }

        if (ui->tblSalary->rowCount() > 0
            && C5Message::question(tr("Load document for the selected date? Current rows will be replaced."))
                   != QDialog::Accepted) {
            QSignalBlocker sb(ui->deDate);
            ui->deDate->setDate(mOpenDate.isValid() ? mOpenDate : QDate::currentDate());
            return;
        }

        open(d);
    });

    connect(ui->btnAutofill, &QToolButton::clicked, this, &C5SalaryEditor::autofillDocument);
}

C5SalaryEditor::~C5SalaryEditor()
{
    delete ui;
}

QToolBar *C5SalaryEditor::toolBar()
{
    if (!fToolBar) {
        createToolBar();
        fToolBar->addAction(QIcon(":/save.png"), tr("Save"), this, SLOT(saveDocument()));
        fToolBar->addAction(QIcon(":/calc.png"), tr("Calculate"), this, SLOT(calculateDocument()));
        fToolBar->addAction(QIcon(":/recycle.png"), tr("Remove"), this, SLOT(removeDocument()));
        fToolBar->addAction(QIcon(":/print.png"), tr("Print"), this, SLOT(print()));
    }

    return fToolBar;
}

void C5SalaryEditor::open(const QDate &date)
{
    QSignalBlocker sb(ui->deDate);
    ui->deDate->setDate(date);
    mOpenDate = date;
    mLoadOnShow = true;

    if (isVisible()) {
        showEvent(nullptr);
    }
}

void C5SalaryEditor::showEvent(QShowEvent *e)
{
    if (e) {
        QWidget::showEvent(e);
    }

    if (!mLoadOnShow) {
        return;
    }

    if (e && e->spontaneous()) {
        return;
    }

    mLoadOnShow = false;

    if (!mPaymentNamesLoaded) {
        mPaymentNamesLoaded = true;
        PaymentTypeNames::load(mUser->mSessionKey, this, [this]() {
            rebuildPaymentCombo();
        });
    }

    const QString dateStr = mOpenDate.isValid() ? mOpenDate.toString(QStringLiteral("yyyy-MM-dd"))
                                                : ui->deDate->date().toString(QStringLiteral("yyyy-MM-dd"));

    QSignalBlocker sb(ui->tblSalary);
    ui->tblSalary->setRowCount(0);
    ui->leTotalAmount->setText(QStringLiteral("0.00"));
    ui->lePaymentTotal->setText(QStringLiteral("0.00"));

    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/open"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("date"), dateStr}, {QStringLiteral("f_type"), kSalaryTypeAccrual}},
                       [this](const QJsonObject &jo) {
                           QSignalBlocker sb2(ui->tblSalary);

                           applyPaymentSource(jo.value(QStringLiteral("payment")).toObject());
                           const QJsonArray items = jo.value(QStringLiteral("items")).toArray();
                           ui->tblSalary->setRowCount(0);

                           for (const auto &v : items) {
                               const QJsonObject it = v.toObject();
                               const int row = ui->tblSalary->rowCount();
                               ui->tblSalary->insertRow(row);
                               const double credit = it.value(QStringLiteral("f_amount_credit")).toVariant().toDouble();
                               const double debt = it.value(QStringLiteral("f_debt")).toVariant().toDouble();
                               const double priorDebt = debt - credit;
                               fillRow(row,
                                       it.value(QStringLiteral("f_id")).toVariant().toInt(),
                                       it.value(QStringLiteral("f_staff")).toVariant().toInt(),
                                       it.value(QStringLiteral("f_staff_name")).toString(),
                                       it.value(QStringLiteral("f_position")).toVariant().toInt(),
                                       it.value(QStringLiteral("f_position_name")).toString(),
                                       it.value(QStringLiteral("f_time_in")).toString(),
                                       it.value(QStringLiteral("f_time_out")).toString(),
                                       it.value(QStringLiteral("f_fixed")).toVariant().toDouble(),
                                       it.value(QStringLiteral("f_calculated")).toVariant().toDouble(),
                                       it.value(QStringLiteral("f_bonus")).toVariant().toDouble(),
                                       it.value(QStringLiteral("f_fine")).toVariant().toDouble(),
                                       priorDebt,
                                       it.value(QStringLiteral("f_paid")).toVariant().toDouble());
                           }

                           recalcTotal();
                       });
}

void C5SalaryEditor::fillRow(int row, int dbId, int staffId, const QString &staffName, int positionId,
                             const QString &positionName, const QString &timeIn, const QString &timeOut, double fixed,
                             double calculated, double bonus, double fine, double priorDebt, double payment)
{
    auto readOnly = [this, row](int col, const QString &text) {
        auto *it = new QTableWidgetItem(text);
        it->setFlags(it->flags() & ~Qt::ItemIsEditable);
        ui->tblSalary->setItem(row, col, it);
        return it;
    };

    readOnly(colDbId, QString::number(dbId));
    readOnly(colPositionId, QString::number(positionId));
    readOnly(colStaffId, QString::number(staffId));
    readOnly(colNum, QString::number(row + 1))->setTextAlignment(Qt::AlignCenter);
    readOnly(colPosition, positionName);
    readOnly(colName, staffName);
    setTimeCell(row, colTimeIn, timeIn);
    setTimeCell(row, colTimeOut, timeOut);
    setMoneyCell(ui->tblSalary, row, colFixed, fixed);
    setMoneyCell(ui->tblSalary, row, colDishBase, 0, false);
    setMoneyCell(ui->tblSalary, row, colCalculated, calculated);
    setMoneyCell(ui->tblSalary, row, colBonus, bonus);
    setMoneyCell(ui->tblSalary, row, colFine, fine);
    setMoneyCell(ui->tblSalary, row, colTotal, rowTotal(row), false);
    setPriorDebt(row, priorDebt);
    updateRowToPay(row);
    setMoneyCell(ui->tblSalary, row, colPayment, payment, true);
}

void C5SalaryEditor::setPriorDebt(int row, double priorDebt)
{
    auto *it = ui->tblSalary->item(row, colToPay);
    if (!it) {
        it = new QTableWidgetItem();
        it->setFlags(it->flags() & ~Qt::ItemIsEditable);
        it->setTextAlignment(Qt::AlignRight | Qt::AlignVCenter);
        ui->tblSalary->setItem(row, colToPay, it);
    }
    it->setData(kPriorDebtRole, priorDebt);
}

double C5SalaryEditor::priorDebtOf(int row) const
{
    const auto *it = ui->tblSalary->item(row, colToPay);
    return it ? it->data(kPriorDebtRole).toDouble() : 0.0;
}

void C5SalaryEditor::updateRowToPay(int row)
{
    if (row < 0 || row >= ui->tblSalary->rowCount()) {
        return;
    }

    const double prior = priorDebtOf(row);
    const double toPay = prior + rowTotal(row);
    QSignalBlocker sb(ui->tblSalary);
    setMoneyCell(ui->tblSalary, row, colToPay, toPay, false);
    setPriorDebt(row, prior);
}

void C5SalaryEditor::setTimeCell(int row, int col, const QString &value)
{
    auto *it = ui->tblSalary->item(row, col);
    if (!it) {
        it = new QTableWidgetItem();
        it->setFlags(it->flags() & ~Qt::ItemIsEditable);
        it->setTextAlignment(Qt::AlignCenter);
        ui->tblSalary->setItem(row, col, it);
    }
    it->setText(value);
}

double C5SalaryEditor::rowTotal(int row) const
{
    const double gross = qAbs(cellAmount(ui->tblSalary, row, colFixed))
                         + qAbs(cellAmount(ui->tblSalary, row, colCalculated))
                         + qAbs(cellAmount(ui->tblSalary, row, colBonus));
    return qMax(0.0, gross - qAbs(cellAmount(ui->tblSalary, row, colFine)));
}

void C5SalaryEditor::appendStaffRow(int staffId, const QString &staffName, int positionId, const QString &positionName,
                                    const QString &timeIn, const QString &timeOut, double priorDebt)
{
    const int row = ui->tblSalary->rowCount();
    ui->tblSalary->insertRow(row);
    fillRow(row, 0, staffId, staffName, positionId, positionName, timeIn, timeOut, 0, 0, 0, 0, priorDebt, 0);
    ui->tblSalary->setCurrentCell(row, colFixed);
}

void C5SalaryEditor::on_btnAddStaff_clicked()
{
    const auto employees = selectItem<StructEmployee>(true, false, ui->btnAddStaff->mapToGlobal(QPoint(0, ui->btnAddStaff->height())));
    if (employees.isEmpty()) {
        return;
    }

    const auto &employee = employees.first();
    QString employeeName = QString("%1 %2").arg(employee.firstName, employee.lastName).trimmed();
    if (employeeName.isEmpty()) {
        employeeName = employee.login;
    }

    const QPoint selectorPos = ui->btnAddStaff->mapToGlobal(QPoint(0, ui->btnAddStaff->height()));

    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/staffposition"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("staff"), employee.id}},
                       [this, employee, employeeName, selectorPos](const QJsonObject &jo) {
                           int positionId = jo.value(QStringLiteral("f_position")).toInt();
                           QString positionName = jo.value(QStringLiteral("f_position_name")).toString().trimmed();
                           const double priorDebt = jo.value(QStringLiteral("f_debt")).toVariant().toDouble();

                           if (positionId <= 0) {
                               positionId = employee.groupId;
                           }
                           if (positionName.isEmpty()) {
                               positionName = employee.groupName.trimmed();
                           }

                           if (positionId <= 0 || positionName.isEmpty()) {
                               const auto groups = selectItem<StructEmployeeGroup>(true, false, selectorPos);
                               if (groups.isEmpty()) {
                                   return;
                               }
                               positionId = groups.first().id;
                               positionName = groups.first().name;
                           }

                           appendStaffRow(employee.id, employeeName, positionId, positionName, QString(), QString(),
                                          priorDebt);
                       });
}

void C5SalaryEditor::on_btnRemoveStaff_clicked()
{
    const int row = ui->tblSalary->currentRow();
    if (row < 0) {
        return;
    }

    ui->tblSalary->removeRow(row);
    for (int i = 0; i < ui->tblSalary->rowCount(); ++i) {
        auto *it = ui->tblSalary->item(i, colNum);
        if (!it) {
            it = new QTableWidgetItem();
            it->setFlags(it->flags() & ~Qt::ItemIsEditable);
            it->setTextAlignment(Qt::AlignCenter);
            ui->tblSalary->setItem(i, colNum, it);
        }
        it->setText(QString::number(i + 1));
    }
    recalcTotal();
}

void C5SalaryEditor::on_btnChangePosition_clicked()
{
    const int row = ui->tblSalary->currentRow();
    if (row < 0) {
        return;
    }

    QPoint selectorPos = {-1, -1};
    if (auto *it = ui->tblSalary->item(row, colPosition)) {
        const QRect r = ui->tblSalary->visualItemRect(it);
        selectorPos = ui->tblSalary->viewport()->mapToGlobal(QPoint(r.left(), r.bottom()));
    }

    const auto groups = selectItem<StructEmployeeGroup>(true, false, selectorPos);
    if (groups.isEmpty()) {
        return;
    }

    auto *itId = ui->tblSalary->item(row, colPositionId);
    if (!itId) {
        itId = new QTableWidgetItem();
        itId->setFlags(itId->flags() & ~Qt::ItemIsEditable);
        ui->tblSalary->setItem(row, colPositionId, itId);
    }
    itId->setText(QString::number(groups.first().id));

    auto *itName = ui->tblSalary->item(row, colPosition);
    if (!itName) {
        itName = new QTableWidgetItem();
        ui->tblSalary->setItem(row, colPosition, itName);
    }
    itName->setFlags(itName->flags() & ~Qt::ItemIsEditable);
    itName->setText(groups.first().name);
}

void C5SalaryEditor::autofillDocument()
{
    if (ui->tblSalary->rowCount() > 0
        && C5Message::question(tr("Replace current rows with employees from attendance?"))
               != QDialog::Accepted) {
        return;
    }

    const QString dateStr = ui->deDate->date().toString(QStringLiteral("yyyy-MM-dd"));

    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/autofill-accrual"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("date"), dateStr}},
                       [this](const QJsonObject &jo) {
                           const QJsonArray items = jo.value(QStringLiteral("items")).toArray();

                           QSignalBlocker sb(ui->tblSalary);
                           ui->tblSalary->setRowCount(0);

                           for (const QJsonValue &v : items) {
                               const QJsonObject it = v.toObject();
                               const int staffId = it.value(QStringLiteral("f_staff")).toVariant().toInt();
                               if (staffId <= 0) {
                                   continue;
                               }

                               QString staffName = it.value(QStringLiteral("f_staff_name")).toString().trimmed();
                               int positionId = it.value(QStringLiteral("f_position")).toVariant().toInt();
                               QString positionName = it.value(QStringLiteral("f_position_name")).toString().trimmed();

                               appendStaffRow(staffId,
                                              staffName,
                                              positionId,
                                              positionName,
                                              it.value(QStringLiteral("f_time_in")).toString(),
                                              it.value(QStringLiteral("f_time_out")).toString(),
                                              it.value(QStringLiteral("f_debt")).toVariant().toDouble());
                           }

                           if (items.isEmpty()) {
                               C5Message::info(tr("No registered employees with attendance on this date."));
                           }

                           recalcTotal();
                       });
}

void C5SalaryEditor::applyCalculatedRow(int row, double fixed, double dishBase, double calculated, double fine, double total)
{
    setMoneyCell(ui->tblSalary, row, colFixed, fixed, true);
    setMoneyCell(ui->tblSalary, row, colDishBase, dishBase, false);
    setMoneyCell(ui->tblSalary, row, colCalculated, calculated, true);
    setMoneyCell(ui->tblSalary, row, colFine, fine, true);
    setMoneyCell(ui->tblSalary, row, colTotal, total, false);
    updateRowToPay(row);
}

int C5SalaryEditor::countSamePositionRows(int positionId) const
{
    if (positionId <= 0) {
        return 1;
    }

    int count = 0;
    for (int row = 0; row < ui->tblSalary->rowCount(); ++row) {
        const auto *itPos = ui->tblSalary->item(row, colPositionId);
        if (itPos && itPos->text().toInt() == positionId) {
            ++count;
        }
    }

    return qMax(1, count);
}

void C5SalaryEditor::showDishSalesDetail(int row)
{
    if (row < 0 || row >= ui->tblSalary->rowCount()) {
        return;
    }

    const int staffId = ui->tblSalary->item(row, colStaffId)
                            ? ui->tblSalary->item(row, colStaffId)->text().toInt()
                            : 0;
    const int positionId = ui->tblSalary->item(row, colPositionId)
                               ? ui->tblSalary->item(row, colPositionId)->text().toInt()
                               : 0;
    const QString staffName = ui->tblSalary->item(row, colName)
                                  ? ui->tblSalary->item(row, colName)->text()
                                  : QString();

    if (staffId <= 0) {
        C5Message::info(tr("Employee is not set."));
        return;
    }
    if (positionId <= 0) {
        C5Message::info(tr("Position is not set."));
        return;
    }

    auto *dlg = new DlgSalaryDishSales(mUser,
                                       ui->deDate->date(),
                                       staffId,
                                       staffName,
                                       positionId,
                                       countSamePositionRows(positionId),
                                       this);
    dlg->setAttribute(Qt::WA_DeleteOnClose);
    dlg->open();
}

void C5SalaryEditor::calculateDocument()
{
    commit_table_edits(ui->tblSalary);

    if (ui->tblSalary->rowCount() == 0) {
        C5Message::info(tr("Add employees first."));
        return;
    }

    QJsonArray rows;

    for (int row = 0; row < ui->tblSalary->rowCount(); ++row) {
        const int staffId = ui->tblSalary->item(row, colStaffId)
                                ? ui->tblSalary->item(row, colStaffId)->text().toInt()
                                : 0;
        const int positionId = ui->tblSalary->item(row, colPositionId)
                                 ? ui->tblSalary->item(row, colPositionId)->text().toInt()
                                 : 0;
        const double bonus = cellAmount(ui->tblSalary, row, colBonus);

        QJsonObject r;
        r[QStringLiteral("f_staff")] = staffId;
        r[QStringLiteral("f_position")] = positionId;
        r[QStringLiteral("f_bonus")] = bonus;
        rows.push_back(r);
    }

    const QString dateStr = ui->deDate->date().toString(QStringLiteral("yyyy-MM-dd"));

    QJsonObject params;
    params[QStringLiteral("date")] = dateStr;
    params[QStringLiteral("rows")] = rows;

    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/calculate-accrual"),
                       mUser->mSessionKey,
                       this,
                       params,
                       [this, rows](const QJsonObject &jo) {
                           const QJsonArray items = jo.value(QStringLiteral("items")).toArray();
                           const int n = qMin(items.size(), rows.size());

                           QSignalBlocker sb(ui->tblSalary);
                           for (int i = 0; i < n; ++i) {
                               const QJsonObject it = items.at(i).toObject();
                               applyCalculatedRow(i,
                                                  it.value(QStringLiteral("f_fixed")).toVariant().toDouble(),
                                                  it.value(QStringLiteral("f_dish_taxable_base")).toVariant().toDouble(),
                                                  it.value(QStringLiteral("f_calculated")).toVariant().toDouble(),
                                                  it.value(QStringLiteral("f_fine")).toVariant().toDouble(),
                                                  it.value(QStringLiteral("f_total")).toVariant().toDouble());
                               setTimeCell(i, colTimeIn, it.value(QStringLiteral("f_time_in")).toString());
                               setTimeCell(i, colTimeOut, it.value(QStringLiteral("f_time_out")).toString());

                               const int lateMinutes = it.value(QStringLiteral("f_late_minutes")).toVariant().toInt();
                               if (auto *itFine = ui->tblSalary->item(i, colFine)) {
                                   itFine->setToolTip(lateMinutes > 0 ? tr("Late %1 min").arg(lateMinutes) : QString());
                                   itFine->setForeground(lateMinutes > 0 ? QBrush(Qt::red) : QBrush());
                               }
                           }
                           recalcTotal();
                       });
}

void C5SalaryEditor::saveDocument()
{
    commit_table_edits(ui->tblSalary);

    QJsonArray items;
    int rowsNoStaff = 0;
    double paymentSum = 0;

    for (int row = 0; row < ui->tblSalary->rowCount(); ++row) {
        const auto *itStaff = ui->tblSalary->item(row, colStaffId);
        const auto *itPos = ui->tblSalary->item(row, colPositionId);

        const int staffId = itStaff ? itStaff->text().toInt() : 0;
        const int posId = itPos ? itPos->text().toInt() : 0;

        const double fixed = qAbs(cellAmount(ui->tblSalary, row, colFixed));
        const double calculated = qAbs(cellAmount(ui->tblSalary, row, colCalculated));
        const double bonus = qAbs(cellAmount(ui->tblSalary, row, colBonus));
        const double fine = qAbs(cellAmount(ui->tblSalary, row, colFine));
        const double credit = qMax(0.0, fixed + calculated + bonus - fine);
        const double payment = qAbs(cellAmount(ui->tblSalary, row, colPayment));

        if (staffId <= 0) {
            ++rowsNoStaff;
            continue;
        }
        // Accrual of 0 is valid (payment is a separate column; earned amount for the day may be 0).

        QJsonObject jitem;
        jitem[QStringLiteral("f_staff")] = staffId;
        jitem[QStringLiteral("f_position")] = posId; // 0 = server uses s_user.f_group
        jitem[QStringLiteral("f_fixed")] = fixed;
        jitem[QStringLiteral("f_calculated")] = calculated;
        jitem[QStringLiteral("f_bonus")] = bonus;
        jitem[QStringLiteral("f_fine")] = fine;
        jitem[QStringLiteral("f_amount_credit")] = credit;
        if (payment > 0.001) {
            jitem[QStringLiteral("f_amount_debit")] = payment;
            paymentSum += payment;
        }
        items.push_back(jitem);
    }

    if (items.isEmpty()) {
        QString msg = tr("Nothing to save.");
        if (rowsNoStaff > 0) {
            msg += QStringLiteral("<br>") + tr("%n row(s): employee is not set.", nullptr, rowsNoStaff);
        } else {
            msg += QStringLiteral("<br>") + tr("Add employees first.");
        }
        C5Message::error(msg);
        return;
    }

    const int cashboxId = mCurrentPayment.isUnpaid() ? 0 : mCurrentPayment.cashboxId;
    const int paymentTypeId = mCurrentPayment.isUnpaid() ? PAYMENT_TYPE_CASH : mCurrentPayment.paymentTypeId;

    QJsonObject params;
    params[QStringLiteral("date")] = ui->deDate->date().toString(QStringLiteral("yyyy-MM-dd"));
    params[QStringLiteral("f_type")] = kSalaryTypeAccrual;
    params[QStringLiteral("items")] = items;
    if (paymentSum > 0.001) {
        params[QStringLiteral("cashbox_id")] = cashboxId;
        params[QStringLiteral("payment_type_id")] = paymentTypeId;
        __c5config.setRegValue(kRegCashbox, cashboxId);
        __c5config.setRegValue(kRegCashboxName, mCurrentPayment.cashboxName);
        __c5config.setRegValue(kRegPaymentType, paymentTypeId);
    }

    sendSave(params);
}

void C5SalaryEditor::sendSave(QJsonObject params)
{
    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/save"),
                       mUser->mSessionKey,
                       this,
                       params,
                       [this, params](const QJsonObject &jo) mutable {
                           if (jo.value(QStringLiteral("need_remove_cash_payment")).toBool()) {
                               QString msg = jo.value(QStringLiteral("message")).toString();
                               if (msg.isEmpty()) {
                                   msg = tr("Salary is already paid from the cashbox. Remove the cashbox payment and continue?");
                               }
                               if (C5Message::question(msg, tr("Remove"), tr("Cancel"))
                                       != QDialog::Accepted) {
                                   return;
                               }
                               NInterface::query1(QStringLiteral("/engine/v2/officen/salary/remove-document"),
                                                  mUser->mSessionKey,
                                                  this,
                                                  {{QStringLiteral("date"), params.value(QStringLiteral("date")).toString()},
                                                   {QStringLiteral("f_type"), 2}},
                                                  [this, params](const QJsonObject &) {
                                                      sendSave(params);
                                                  });
                               return;
                           }
                           C5Message::info(tr("Saved"));
                           recalcTotal();
                       });
}

void C5SalaryEditor::removeDocument()
{
    ui->tblSalary->setRowCount(0);
    recalcTotal();
}

void C5SalaryEditor::print()
{
    QTextDocument doc;
    doc.setHtml(buildPrintHtml());

    QPrinter printer(QPrinter::HighResolution);
    QPrintDialog dlg(&printer, this);
    if (dlg.exec() == QDialog::Accepted) {
        doc.print(&printer);
    }
}

void C5SalaryEditor::initTable()
{
    ui->tblSalary->setRowCount(0);
    ui->tblSalary->setColumnCount(colCount);
    ui->tblSalary->setHorizontalHeaderLabels({
        QStringLiteral("DbId"),
        QStringLiteral("PositionId"),
        QStringLiteral("StaffId"),
        QStringLiteral("#"),
        tr("Position"),
        tr("Name"),
        tr("Arrival"),
        tr("Leave"),
        tr("Fixed"),
        tr("Dish sales base"),
        tr("Calculated"),
        tr("Bonus"),
        tr("Fine"),
        tr("Total"),
        tr("To pay"),
        tr("Payment"),
    });
    ui->tblSalary->setColumnHidden(colDbId, true);
    ui->tblSalary->setColumnHidden(colPositionId, true);
    ui->tblSalary->setColumnHidden(colStaffId, true);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colNum, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colPosition, QHeaderView::Stretch);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colName, QHeaderView::Stretch);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colTimeIn, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colTimeOut, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colFixed, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colFine, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colDishBase, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colCalculated, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colBonus, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colTotal, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colToPay, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colPayment, QHeaderView::ResizeToContents);
    ui->tblSalary->verticalHeader()->setVisible(false);
    ui->tblSalary->setSelectionBehavior(QAbstractItemView::SelectRows);
}

void C5SalaryEditor::updateRowTotal(int row)
{
    const double total = rowTotal(row);

    QSignalBlocker sb(ui->tblSalary);
    auto *itTotal = ui->tblSalary->item(row, colTotal);
    if (!itTotal) {
        itTotal = new QTableWidgetItem();
        itTotal->setFlags(itTotal->flags() & ~Qt::ItemIsEditable);
        itTotal->setTextAlignment(Qt::AlignRight | Qt::AlignVCenter);
        ui->tblSalary->setItem(row, colTotal, itTotal);
    }
    itTotal->setText(QString::number(total, 'f', 2));

    updateRowToPay(row);
    recalcTotal();
}

void C5SalaryEditor::recalcTotal()
{
    double total = 0;
    for (int i = 0; i < ui->tblSalary->rowCount(); ++i) {
        total += qAbs(cellAmount(ui->tblSalary, i, colTotal));
    }
    ui->leTotalAmount->setText(QString::number(total, 'f', 2));
    ui->lePaymentTotal->setText(QString::number(paymentTotal(), 'f', 2));
}

double C5SalaryEditor::paymentTotal() const
{
    double total = 0;
    for (int i = 0; i < ui->tblSalary->rowCount(); ++i) {
        total += qAbs(cellAmount(ui->tblSalary, i, colPayment));
    }
    return total;
}

void C5SalaryEditor::initPaymentSource()
{
    mPaymentOptions.settingsGroup = QStringLiteral("SalaryPayment");
    mPaymentOptions.load();
    mPaymentPresets = mPaymentOptions.buildPresets(loadCashboxList());
    applyPaymentSource(QJsonObject());
}

QVector<QPair<int, QString>> C5SalaryEditor::loadCashboxList() const
{
    QVector<QPair<int, QString>> out;
    C5Cache *cache = C5Cache::cache(cache_cash_names);
    if (!cache) {
        return out;
    }
    for (int r = 0; r < cache->rowCount(); ++r) {
        const int id = cache->getInt(r, 0);
        if (id > 0) {
            out.append({id, cache->getString(r, 1)});
        }
    }
    return out;
}

void C5SalaryEditor::applyPaymentSource(const QJsonObject &payment)
{
    StorePaymentPreset preset;
    if (payment.value(QStringLiteral("exists")).toBool()) {
        preset.cashboxId = payment.value(QStringLiteral("f_cashbox_id")).toVariant().toInt();
        preset.cashboxName = payment.value(QStringLiteral("f_cashbox_name")).toString();
        preset.paymentTypeId = payment.value(QStringLiteral("f_payment_type_id")).toVariant().toInt();
    } else {
        preset.cashboxId = __c5config.getRegValue(kRegCashbox, 0).toInt();
        preset.cashboxName = __c5config.getRegValue(kRegCashboxName).toString();
        preset.paymentTypeId = __c5config.getRegValue(kRegPaymentType, PAYMENT_TYPE_CASH).toInt();
    }
    selectPayment(preset);
}

void C5SalaryEditor::selectPayment(const StorePaymentPreset &preset)
{
    mPaymentPresets = mPaymentOptions.buildPresets(loadCashboxList());
    mCurrentPayment = StorePaymentPreset();
    if (!preset.isUnpaid()) {
        for (const StorePaymentPreset &p : mPaymentPresets) {
            if (preset.paymentTypeId > 0 && p.paymentTypeId == preset.paymentTypeId) {
                mCurrentPayment = p;
                break;
            }
        }
        if (mCurrentPayment.isUnpaid()) {
            mCurrentPayment = preset;
            mCurrentPayment.paymentTypeName = PaymentTypeNames::title(preset.paymentTypeId);
            mCurrentPayment.currencyId = 1;
            mPaymentPresets.append(mCurrentPayment);
        }
    }
    rebuildPaymentCombo();
}

void C5SalaryEditor::rebuildPaymentCombo()
{
    const QSignalBlocker blocker(ui->cbPayment);
    ui->cbPayment->clear();
    const bool showUnpaid = mPaymentOptions.unpaidEnabled;
    if (showUnpaid) {
        ui->cbPayment->addItem(tr("Not from cashbox"));
    }
    for (const StorePaymentPreset &p : mPaymentPresets) {
        ui->cbPayment->addItem(p.label());
    }

    int idx = -1;
    if (mCurrentPayment.isUnpaid()) {
        if (showUnpaid) {
            idx = 0;
        } else if (!mPaymentPresets.isEmpty()) {
            mCurrentPayment = mPaymentPresets.first();
            idx = 0;
        }
    } else {
        for (int i = 0; i < mPaymentPresets.size(); ++i) {
            if (mPaymentPresets.at(i).matches(mCurrentPayment)) {
                idx = i + (showUnpaid ? 1 : 0);
                break;
            }
        }
    }
    if (idx >= 0) {
        ui->cbPayment->setCurrentIndex(idx);
    }
}

void C5SalaryEditor::on_cbPayment_currentIndexChanged(int index)
{
    if (index < 0) {
        return;
    }
    const bool showUnpaid = mPaymentOptions.unpaidEnabled;
    if (showUnpaid && index == 0) {
        mCurrentPayment = StorePaymentPreset();
        return;
    }
    const int presetIndex = index - (showUnpaid ? 1 : 0);
    if (presetIndex >= 0 && presetIndex < mPaymentPresets.size()) {
        mCurrentPayment = mPaymentPresets.at(presetIndex);
    }
}

void C5SalaryEditor::on_btnPaymentConfig_clicked()
{
    if (!DlgStoreInputPayment::configure(mPaymentOptions,
                                         loadCashboxList(),
                                         this,
                                         tr("Not from cashbox"),
                                         tr("Enable payment methods available for salary payment"))) {
        return;
    }
    selectPayment(mCurrentPayment);
}

QString C5SalaryEditor::buildPrintHtml() const
{
    QString html;
    html += QStringLiteral("<html><head><meta charset='utf-8'>"
                           "<style>"
                           "table{width:100%;border-collapse:collapse;}"
                           "th,td{border:1px solid #000;padding:6px;}"
                           "th{text-align:center;}"
                           "td.num{text-align:center;}"
                           "td.money{text-align:right;}"
                           "</style></head><body>");
    html += QStringLiteral("<h2>") + tr("Salary accrual").toHtmlEscaped() + QStringLiteral("</h2>");
    html += QStringLiteral("<p>") + tr("Date: %1").arg(ui->deDate->date().toString(QStringLiteral("dd.MM.yyyy"))).toHtmlEscaped()
            + QStringLiteral("</p>");
    html += QStringLiteral("<table><thead><tr>"
                           "<th>#</th><th>") + tr("Position").toHtmlEscaped() + QStringLiteral("</th><th>")
            + tr("Name").toHtmlEscaped() + QStringLiteral("</th><th>") + tr("Arrival").toHtmlEscaped()
            + QStringLiteral("</th><th>") + tr("Leave").toHtmlEscaped()
            + QStringLiteral("</th><th>") + tr("Fixed").toHtmlEscaped()
            + QStringLiteral("</th><th>") + tr("Dish sales base").toHtmlEscaped()
            + QStringLiteral("</th><th>") + tr("Calculated").toHtmlEscaped() + QStringLiteral("</th><th>")
            + tr("Bonus").toHtmlEscaped() + QStringLiteral("</th><th>") + tr("Fine").toHtmlEscaped()
            + QStringLiteral("</th><th>") + tr("Total").toHtmlEscaped()
            + QStringLiteral("</th><th>") + tr("To pay").toHtmlEscaped()
            + QStringLiteral("</th><th>") + tr("Payment").toHtmlEscaped()
            + QStringLiteral("</th></tr></thead><tbody>");

    for (int i = 0; i < ui->tblSalary->rowCount(); ++i) {
        html += QStringLiteral("<tr>");
        html += QStringLiteral("<td class='num'>") + QString::number(i + 1).toHtmlEscaped() + QStringLiteral("</td>");
        html += QStringLiteral("<td>") + (ui->tblSalary->item(i, colPosition) ? ui->tblSalary->item(i, colPosition)->text().toHtmlEscaped() : QString()) + QStringLiteral("</td>");
        html += QStringLiteral("<td>") + (ui->tblSalary->item(i, colName) ? ui->tblSalary->item(i, colName)->text().toHtmlEscaped() : QString()) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='num'>") + (ui->tblSalary->item(i, colTimeIn) ? ui->tblSalary->item(i, colTimeIn)->text().toHtmlEscaped() : QString()) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='num'>") + (ui->tblSalary->item(i, colTimeOut) ? ui->tblSalary->item(i, colTimeOut)->text().toHtmlEscaped() : QString()) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='money'>") + (ui->tblSalary->item(i, colFixed) ? ui->tblSalary->item(i, colFixed)->text().toHtmlEscaped() : QStringLiteral("0.00")) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='money'>") + (ui->tblSalary->item(i, colDishBase) ? ui->tblSalary->item(i, colDishBase)->text().toHtmlEscaped() : QStringLiteral("0.00")) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='money'>") + (ui->tblSalary->item(i, colCalculated) ? ui->tblSalary->item(i, colCalculated)->text().toHtmlEscaped() : QStringLiteral("0.00")) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='money'>") + (ui->tblSalary->item(i, colBonus) ? ui->tblSalary->item(i, colBonus)->text().toHtmlEscaped() : QStringLiteral("0.00")) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='money'>") + (ui->tblSalary->item(i, colFine) ? ui->tblSalary->item(i, colFine)->text().toHtmlEscaped() : QStringLiteral("0.00")) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='money'>") + (ui->tblSalary->item(i, colTotal) ? ui->tblSalary->item(i, colTotal)->text().toHtmlEscaped() : QStringLiteral("0.00")) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='money'>") + (ui->tblSalary->item(i, colToPay) ? ui->tblSalary->item(i, colToPay)->text().toHtmlEscaped() : QStringLiteral("0.00")) + QStringLiteral("</td>");
        html += QStringLiteral("<td class='money'>") + (ui->tblSalary->item(i, colPayment) ? ui->tblSalary->item(i, colPayment)->text().toHtmlEscaped() : QStringLiteral("0.00")) + QStringLiteral("</td>");
        html += QStringLiteral("</tr>");
    }

    html += QStringLiteral("</tbody></table>");
    html += QStringLiteral("<p><b>") + tr("Total accrued: %1").arg(ui->leTotalAmount->text()).toHtmlEscaped() + QStringLiteral("</b></p>");
    html += QStringLiteral("<p><b>") + tr("Total payment: %1").arg(ui->lePaymentTotal->text()).toHtmlEscaped() + QStringLiteral("</b></p>");
    html += QStringLiteral("</body></html>");
    return html;
}
