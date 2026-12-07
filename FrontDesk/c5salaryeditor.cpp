#include "c5salaryeditor.h"
#include "ui_c5salaryeditor.h"

#include "dlgsalarydishsales.h"
#include <QBrush>
#include <QColor>
#include <QDate>
#include <QHash>
#include <QHeaderView>
#include <QInputDialog>
#include <QJsonArray>
#include <QJsonObject>
#include <QMap>
#include <QPrintDialog>
#include <QPrinter>
#include <QSet>
#include <QSignalBlocker>
#include <QTextDocument>
#include <QVector>

#include "c5cache.h"
#include "c5codenameselectorfunctions.h"
#include "c5config.h"
#include "c5message.h"
#include "c5permissions.h"
#include "c5user.h"
#include "c5utils.h"
#include "dict_payment_type.h"
#include "ninterface.h"
#include "paymenttypenames.h"

namespace {

constexpr int kSalaryTypeAccrual = 1;
constexpr int kPriorDebtRole = Qt::UserRole;
constexpr int kPaymentPostedRole = Qt::UserRole + 1;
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

    connect(ui->tblSalary, &QTableWidget::cellClicked, this, [this](int row, int column) {
        if (column == colCancelPayment) {
            cancelPaymentForRow(row);
        }
    });

    connect(ui->tblSalary, &QTableWidget::cellDoubleClicked, this, [this](int row, int column) {
        if (column == colCancelPayment) {
            return;
        }
        if (isPaymentPosted(row)) {
            C5Message::info(tr("Cancel the salary payment first."));
            return;
        }

        if (column == colPosition) {
            ui->tblSalary->setCurrentCell(row, column);
            on_btnChangePosition_clicked();
            return;
        }

        if (column == colCashbox) {
            ui->tblSalary->setCurrentCell(row, column);
            pickCashboxForRow(row);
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
                               const double paid = it.value(QStringLiteral("f_paid")).toVariant().toDouble();
                               const bool paymentPosted = it.value(QStringLiteral("f_payment_posted")).toVariant().toInt() != 0
                                                          || paid > 0.001;
                               int cashboxId = it.value(QStringLiteral("f_cashbox_id")).toVariant().toInt();
                               QString cashboxName = it.value(QStringLiteral("f_cashbox_name")).toString();
                               // No payout yet — take document default cashbox.
                               if (!paymentPosted && cashboxId <= 0) {
                                   cashboxId = defaultCashboxId();
                                   cashboxName = defaultCashboxName();
                               }
                               fillRow(row,
                                       it.value(QStringLiteral("f_id")).toVariant().toInt(),
                                       it.value(QStringLiteral("f_staff")).toVariant().toInt(),
                                       it.value(QStringLiteral("f_staff_name")).toString(),
                                       it.value(QStringLiteral("f_position")).toVariant().toInt(),
                                       it.value(QStringLiteral("f_position_name")).toString(),
                                       it.value(QStringLiteral("f_time_in")).toString(),
                                       it.value(QStringLiteral("f_time_out")).toString(),
                                       it.value(QStringLiteral("f_fixed")).toVariant().toDouble(),
                                       it.value(QStringLiteral("f_dish_taxable_base")).toVariant().toDouble(),
                                       it.value(QStringLiteral("f_calculated")).toVariant().toDouble(),
                                       it.value(QStringLiteral("f_bonus")).toVariant().toDouble(),
                                       it.value(QStringLiteral("f_fine")).toVariant().toDouble(),
                                       priorDebt,
                                       paid,
                                       cashboxId,
                                       cashboxName,
                                       paymentPosted);
                           }

                           recalcTotal();
                       });
}

void C5SalaryEditor::fillRow(int row, int dbId, int staffId, const QString &staffName, int positionId,
                             const QString &positionName, const QString &timeIn, const QString &timeOut, double fixed,
                             double dishBase, double calculated, double bonus, double fine, double priorDebt,
                             double payment, int cashboxId, const QString &cashboxName, bool paymentPosted)
{
    auto readOnly = [this, row](int col, const QString &text) {
        auto *it = new QTableWidgetItem(text);
        it->setFlags(it->flags() & ~Qt::ItemIsEditable);
        ui->tblSalary->setItem(row, col, it);
        return it;
    };

    int resolvedCashboxId = cashboxId;
    QString resolvedCashboxName = cashboxName;
    if (resolvedCashboxId < 0) {
        resolvedCashboxId = defaultCashboxId();
        resolvedCashboxName = defaultCashboxName();
    }

    readOnly(colDbId, QString::number(dbId));
    readOnly(colPositionId, QString::number(positionId));
    readOnly(colStaffId, QString::number(staffId));
    readOnly(colNum, QString::number(row + 1))->setTextAlignment(Qt::AlignCenter);
    readOnly(colPosition, positionName);
    readOnly(colName, staffName);
    setTimeCell(row, colTimeIn, timeIn);
    setTimeCell(row, colTimeOut, timeOut);
    const bool canBonusFine = !paymentPosted && mUser->check(cp_t9_salary_bonus_fine);
    setMoneyCell(ui->tblSalary, row, colFixed, fixed, !paymentPosted);
    setMoneyCell(ui->tblSalary, row, colDishBase, dishBase, false);
    setMoneyCell(ui->tblSalary, row, colCalculated, calculated, !paymentPosted);
    setMoneyCell(ui->tblSalary, row, colBonus, bonus, canBonusFine);
    setMoneyCell(ui->tblSalary, row, colFine, fine, canBonusFine);
    setMoneyCell(ui->tblSalary, row, colTotal, rowTotal(row), false);
    setPriorDebt(row, priorDebt);
    updateRowToPay(row);
    setMoneyCell(ui->tblSalary, row, colPayment, payment, !paymentPosted);
    setCashboxCell(row, resolvedCashboxId, resolvedCashboxName);
    setPaymentPosted(row, paymentPosted);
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

void C5SalaryEditor::setCashboxCell(int row, int cashboxId, const QString &cashboxName)
{
    auto *itId = ui->tblSalary->item(row, colCashboxId);
    if (!itId) {
        itId = new QTableWidgetItem();
        itId->setFlags(itId->flags() & ~Qt::ItemIsEditable);
        ui->tblSalary->setItem(row, colCashboxId, itId);
    }
    itId->setText(QString::number(qMax(0, cashboxId)));

    QString name = cashboxName.trimmed();
    if (cashboxId <= 0) {
        name = tr("Not from cashbox");
    } else if (name.isEmpty()) {
        for (const auto &cb : loadCashboxList()) {
            if (cb.first == cashboxId) {
                name = cb.second;
                break;
            }
        }
        if (name.isEmpty()) {
            name = QString::number(cashboxId);
        }
    }

    auto *itName = ui->tblSalary->item(row, colCashbox);
    if (!itName) {
        itName = new QTableWidgetItem();
        itName->setFlags(itName->flags() & ~Qt::ItemIsEditable);
        ui->tblSalary->setItem(row, colCashbox, itName);
    }
    itName->setText(name);
}

int C5SalaryEditor::cashboxIdOf(int row) const
{
    const auto *it = ui->tblSalary->item(row, colCashboxId);
    return it ? it->text().toInt() : 0;
}

QString C5SalaryEditor::cashboxNameOf(int row) const
{
    const auto *it = ui->tblSalary->item(row, colCashbox);
    return it ? it->text() : QString();
}

QVector<StorePaymentPreset> C5SalaryEditor::paymentChoices() const
{
    QVector<StorePaymentPreset> out;
    const QVector<QPair<int, QString>> cashboxes = loadCashboxList();
    QHash<int, QString> cashboxNames;
    for (const auto &cb : cashboxes) {
        cashboxNames.insert(cb.first, cb.second);
    }

    if (mPaymentOptions.unpaidEnabled) {
        out.append(StorePaymentPreset());
    }

    QVector<int> cashIds = mPaymentOptions.enabledCashboxIds;
    if (!mPaymentOptions.cashboxesConfigured) {
        cashIds.clear();
        for (const auto &cb : cashboxes) {
            if (cb.first > 0) {
                cashIds.append(cb.first);
            }
        }
    }
    for (int id : cashIds) {
        if (id <= 0) {
            continue;
        }
        StorePaymentPreset p;
        p.cashboxId = id;
        p.cashboxName = cashboxNames.value(id, QString::number(id));
        p.paymentTypeId = PAYMENT_TYPE_CASH;
        p.paymentTypeName = PaymentTypeNames::title(PAYMENT_TYPE_CASH);
        p.currencyId = 1;
        out.append(p);
    }

    for (const StorePaymentPreset &p : mPaymentOptions.buildPresets(cashboxes)) {
        if (p.paymentTypeId == PAYMENT_TYPE_CASH || p.cashboxId <= 0) {
            continue;
        }
        bool exists = false;
        for (const StorePaymentPreset &x : out) {
            if (x.cashboxId == p.cashboxId && x.paymentTypeId == p.paymentTypeId) {
                exists = true;
                break;
            }
        }
        if (!exists) {
            out.append(p);
        }
    }
    return out;
}

void C5SalaryEditor::pickCashboxForRow(int row)
{
    if (row < 0 || row >= ui->tblSalary->rowCount()) {
        return;
    }
    if (isPaymentPosted(row)) {
        C5Message::info(tr("Cancel the salary payment first."));
        return;
    }

    const QVector<StorePaymentPreset> choices = paymentChoices();
    if (choices.isEmpty()) {
        C5Message::info(tr("No payment methods configured. Open payment settings."));
        return;
    }

    QStringList labels;
    for (const StorePaymentPreset &p : choices) {
        if (p.cashboxId <= 0) {
            labels << tr("Not from cashbox");
        } else if (p.paymentTypeId == PAYMENT_TYPE_CASH) {
            labels << p.cashboxName;
        } else {
            labels << p.label() + QStringLiteral(" — ") + p.cashboxName;
        }
    }

    int currentIndex = 0;
    const int currentId = cashboxIdOf(row);
    for (int i = 0; i < choices.size(); ++i) {
        if (choices.at(i).cashboxId == currentId) {
            currentIndex = i;
            break;
        }
    }

    bool ok = false;
    const QString chosen = QInputDialog::getItem(this,
                                                 tr("Cashbox"),
                                                 tr("Payment cashbox"),
                                                 labels,
                                                 currentIndex,
                                                 false,
                                                 &ok);
    if (!ok) {
        return;
    }

    const int idx = labels.indexOf(chosen);
    if (idx < 0 || idx >= choices.size()) {
        return;
    }
    const StorePaymentPreset &p = choices.at(idx);
    setCashboxCell(row, p.cashboxId, p.cashboxId <= 0 ? tr("Not from cashbox") : p.cashboxName);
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
    fillRow(row, 0, staffId, staffName, positionId, positionName, timeIn, timeOut, 0, 0, 0, 0, 0, priorDebt, 0, -1,
            QString());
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

    if (isPaymentPosted(row)) {
        C5Message::error(tr("Cancel the salary payment first, then remove the row."));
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
    if (isPaymentPosted(row)) {
        C5Message::info(tr("Cancel the salary payment first."));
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
    const QString dateStr = ui->deDate->date().toString(QStringLiteral("yyyy-MM-dd"));

    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/autofill-accrual"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("date"), dateStr}},
                       [this](const QJsonObject &jo) {
                           const QJsonArray items = jo.value(QStringLiteral("items")).toArray();
                           if (items.isEmpty()) {
                               C5Message::info(tr("No registered employees with attendance on this date."));
                               return;
                           }

                           QMap<int, int> staffRow;
                           for (int row = 0; row < ui->tblSalary->rowCount(); ++row) {
                               const auto *itStaff = ui->tblSalary->item(row, colStaffId);
                               if (!itStaff) {
                                   continue;
                               }
                               const int staffId = itStaff->text().toInt();
                               if (staffId > 0) {
                                   staffRow.insert(staffId, row);
                               }
                           }

                           QSignalBlocker sb(ui->tblSalary);
                           int added = 0;
                           int updated = 0;

                           for (const QJsonValue &v : items) {
                               const QJsonObject it = v.toObject();
                               const int staffId = it.value(QStringLiteral("f_staff")).toVariant().toInt();
                               if (staffId <= 0) {
                                   continue;
                               }

                               const QString timeIn = it.value(QStringLiteral("f_time_in")).toString();
                               const QString timeOut = it.value(QStringLiteral("f_time_out")).toString();
                               const int positionId = it.value(QStringLiteral("f_position")).toVariant().toInt();
                               const QString positionName = it.value(QStringLiteral("f_position_name")).toString().trimmed();

                               if (staffRow.contains(staffId)) {
                                   const int row = staffRow.value(staffId);
                                   if (isPaymentPosted(row)) {
                                       continue;
                                   }
                                   const QString oldIn = ui->tblSalary->item(row, colTimeIn)
                                                             ? ui->tblSalary->item(row, colTimeIn)->text()
                                                             : QString();
                                   const QString oldOut = ui->tblSalary->item(row, colTimeOut)
                                                              ? ui->tblSalary->item(row, colTimeOut)->text()
                                                              : QString();
                                   setTimeCell(row, colTimeIn, timeIn);
                                   setTimeCell(row, colTimeOut, timeOut);
                                   if (positionId > 0) {
                                       if (auto *itPos = ui->tblSalary->item(row, colPositionId)) {
                                           itPos->setText(QString::number(positionId));
                                       }
                                       if (!positionName.isEmpty()) {
                                           if (auto *itPosName = ui->tblSalary->item(row, colPosition)) {
                                               itPosName->setText(positionName);
                                           }
                                       }
                                   }
                                   if (oldIn != timeIn || oldOut != timeOut) {
                                       ++updated;
                                   }
                                   continue;
                               }

                               staffRow.insert(staffId, ui->tblSalary->rowCount());
                               appendStaffRow(staffId,
                                              it.value(QStringLiteral("f_staff_name")).toString().trimmed(),
                                              positionId,
                                              positionName,
                                              timeIn,
                                              timeOut,
                                              it.value(QStringLiteral("f_debt")).toVariant().toDouble());
                               ++added;
                           }

                           if (added == 0 && updated == 0) {
                               C5Message::info(tr("All employees from attendance are already in the document."));
                               return;
                           }

                           if (added == 0 && updated > 0) {
                               C5Message::info(tr("%n employee time(s) updated.", nullptr, updated));
                           }

                           recalcTotal();
                       });
}

void C5SalaryEditor::applyCalculatedRow(int row, double fixed, double dishBase, double calculated, double fine, double total)
{
    if (isPaymentPosted(row)) {
        return;
    }
    const bool canBonusFine = mUser->check(cp_t9_salary_bonus_fine);
    setMoneyCell(ui->tblSalary, row, colFixed, fixed, true);
    setMoneyCell(ui->tblSalary, row, colDishBase, dishBase, false);
    setMoneyCell(ui->tblSalary, row, colCalculated, calculated, true);
    setMoneyCell(ui->tblSalary, row, colFine, fine, canBonusFine);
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
        const auto *itOut = ui->tblSalary->item(row, colTimeOut);
        if (itPos && itPos->text().toInt() == positionId
            && itOut && !itOut->text().trimmed().isEmpty()) {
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
                           int skippedPaid = 0;
                           for (int i = 0; i < n; ++i) {
                               if (isPaymentPosted(i)) {
                                   ++skippedPaid;
                                   continue;
                               }
                               const QJsonObject it = items.at(i).toObject();
                               const bool shiftClosed = it.value(QStringLiteral("f_shift_closed")).toBool(
                                   !it.value(QStringLiteral("f_time_out")).toString().isEmpty());
                               setTimeCell(i, colTimeIn, it.value(QStringLiteral("f_time_in")).toString());
                               setTimeCell(i, colTimeOut, it.value(QStringLiteral("f_time_out")).toString());

                               // Open shifts: clear accrual fields only; keep bonus/payment as entered.
                               applyCalculatedRow(i,
                                                  it.value(QStringLiteral("f_fixed")).toVariant().toDouble(),
                                                  it.value(QStringLiteral("f_dish_taxable_base")).toVariant().toDouble(),
                                                  it.value(QStringLiteral("f_calculated")).toVariant().toDouble(),
                                                  it.value(QStringLiteral("f_fine")).toVariant().toDouble(),
                                                  shiftClosed
                                                      ? it.value(QStringLiteral("f_total")).toVariant().toDouble()
                                                      : 0.0);

                               const int lateMinutes = it.value(QStringLiteral("f_late_minutes")).toVariant().toInt();
                               const int earlyMinutes = it.value(QStringLiteral("f_early_minutes")).toVariant().toInt();
                               if (auto *itFine = ui->tblSalary->item(i, colFine)) {
                                   QStringList fineParts;
                                   if (lateMinutes > 0) {
                                       fineParts << tr("Late %1 min").arg(lateMinutes);
                                   }
                                   if (earlyMinutes > 0) {
                                       fineParts << tr("Early leave %1 min").arg(earlyMinutes);
                                   }
                                   itFine->setToolTip(fineParts.join(QStringLiteral("\n")));
                                   itFine->setForeground((lateMinutes > 0 || earlyMinutes > 0) ? QBrush(Qt::red) : QBrush());
                               }
                           }
                           recalcTotal();
                           if (skippedPaid > 0 && skippedPaid == n) {
                               C5Message::info(tr("Cancel the salary payment first."));
                           } else if (skippedPaid > 0) {
                               C5Message::info(tr("%n paid row(s) were skipped. Cancel payment to recalculate them.",
                                                  nullptr, skippedPaid));
                           }
                       });
}

void C5SalaryEditor::saveDocument()
{
    commit_table_edits(ui->tblSalary);

    QJsonArray items;
    int rowsNoStaff = 0;

    for (int row = 0; row < ui->tblSalary->rowCount(); ++row) {
        const auto *itStaff = ui->tblSalary->item(row, colStaffId);
        const auto *itPos = ui->tblSalary->item(row, colPositionId);

        const int staffId = itStaff ? itStaff->text().toInt() : 0;
        const int posId = itPos ? itPos->text().toInt() : 0;

        const double fixed = qAbs(cellAmount(ui->tblSalary, row, colFixed));
        const double dishBase = qAbs(cellAmount(ui->tblSalary, row, colDishBase));
        const double calculated = qAbs(cellAmount(ui->tblSalary, row, colCalculated));
        const double bonus = qAbs(cellAmount(ui->tblSalary, row, colBonus));
        const double fine = qAbs(cellAmount(ui->tblSalary, row, colFine));
        const double credit = qMax(0.0, fixed + calculated + bonus - fine);
        const double payment = qAbs(cellAmount(ui->tblSalary, row, colPayment));
        const int cashboxId = cashboxIdOf(row);
        const bool posted = isPaymentPosted(row);

        if (staffId <= 0) {
            ++rowsNoStaff;
            continue;
        }

        QJsonObject jitem;
        jitem[QStringLiteral("f_staff")] = staffId;
        jitem[QStringLiteral("f_position")] = posId;
        jitem[QStringLiteral("f_fixed")] = fixed;
        jitem[QStringLiteral("f_dish_taxable_base")] = dishBase;
        jitem[QStringLiteral("f_calculated")] = calculated;
        jitem[QStringLiteral("f_bonus")] = bonus;
        jitem[QStringLiteral("f_fine")] = fine;
        jitem[QStringLiteral("f_amount_credit")] = credit;
        // Posted payouts are never rewritten; send debit only for new payments.
        if (!posted && payment > 0.001) {
            jitem[QStringLiteral("f_amount_debit")] = payment;
            jitem[QStringLiteral("f_cashbox_id")] = cashboxId;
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

    const int cashboxId = defaultCashboxId();
    const int paymentTypeId = mCurrentPayment.isUnpaid() ? PAYMENT_TYPE_CASH : mCurrentPayment.paymentTypeId;

    QJsonObject params;
    params[QStringLiteral("date")] = ui->deDate->date().toString(QStringLiteral("yyyy-MM-dd"));
    params[QStringLiteral("f_type")] = kSalaryTypeAccrual;
    params[QStringLiteral("items")] = items;
    params[QStringLiteral("cashbox_id")] = cashboxId;
    params[QStringLiteral("payment_type_id")] = paymentTypeId;

    __c5config.setRegValue(kRegCashbox, cashboxId);
    __c5config.setRegValue(kRegCashboxName, mCurrentPayment.cashboxName);
    __c5config.setRegValue(kRegPaymentType, paymentTypeId);

    sendSave(params);
}

void C5SalaryEditor::sendSave(QJsonObject params)
{
    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/save"),
                       mUser->mSessionKey,
                       this,
                       params,
                       [this](const QJsonObject &) {
                           C5Message::info(tr("Saved"));
                           // Reload so newly posted payouts lock Payment / Cancel columns.
                           open(ui->deDate->date());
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
        QStringLiteral("CashboxId"),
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
        tr("Cashbox"),
        tr("Cancel payment"),
    });
    ui->tblSalary->setColumnHidden(colDbId, true);
    ui->tblSalary->setColumnHidden(colPositionId, true);
    ui->tblSalary->setColumnHidden(colStaffId, true);
    ui->tblSalary->setColumnHidden(colCashboxId, true);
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
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colCashbox, QHeaderView::ResizeToContents);
    ui->tblSalary->horizontalHeader()->setSectionResizeMode(colCancelPayment, QHeaderView::ResizeToContents);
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
    mPaymentPresets = paymentChoices();
    applyPaymentSource(QJsonObject());
}

int C5SalaryEditor::defaultCashboxId() const
{
    return mCurrentPayment.isUnpaid() ? 0 : mCurrentPayment.cashboxId;
}

QString C5SalaryEditor::defaultCashboxName() const
{
    if (mCurrentPayment.isUnpaid()) {
        return tr("Not from cashbox");
    }
    return mCurrentPayment.cashboxName;
}

void C5SalaryEditor::applyDefaultCashboxToRows(int oldCashboxId)
{
    const int newId = defaultCashboxId();
    const QString newName = defaultCashboxName();
    QSignalBlocker sb(ui->tblSalary);
    for (int row = 0; row < ui->tblSalary->rowCount(); ++row) {
        if (isPaymentPosted(row)) {
            continue;
        }
        if (cashboxIdOf(row) == oldCashboxId) {
            setCashboxCell(row, newId, newName);
        }
    }
}

bool C5SalaryEditor::isPaymentPosted(int row) const
{
    const auto *it = ui->tblSalary->item(row, colPayment);
    return it && it->data(kPaymentPostedRole).toBool();
}

void C5SalaryEditor::setPaymentPosted(int row, bool posted)
{
    auto *itPay = ui->tblSalary->item(row, colPayment);
    if (!itPay) {
        setMoneyCell(ui->tblSalary, row, colPayment, 0, !posted);
        itPay = ui->tblSalary->item(row, colPayment);
    }
    if (itPay) {
        itPay->setData(kPaymentPostedRole, posted);
    }

    // Accrual + payment fields stay locked while payout is posted.
    // Bonus/fine need a separate right for manual entry.
    const bool canBonusFine = !posted && mUser->check(cp_t9_salary_bonus_fine);
    const QList<int> editableCols = {colFixed, colCalculated, colPayment};
    for (int col : editableCols) {
        auto *it = ui->tblSalary->item(row, col);
        if (!it) {
            continue;
        }
        if (posted) {
            it->setFlags(it->flags() & ~Qt::ItemIsEditable);
        } else {
            it->setFlags(it->flags() | Qt::ItemIsEditable);
        }
    }
    for (int col : {colBonus, colFine}) {
        auto *it = ui->tblSalary->item(row, col);
        if (!it) {
            continue;
        }
        if (canBonusFine) {
            it->setFlags(it->flags() | Qt::ItemIsEditable);
        } else {
            it->setFlags(it->flags() & ~Qt::ItemIsEditable);
        }
    }
    updateCancelPaymentCell(row);
}

void C5SalaryEditor::updateCancelPaymentCell(int row)
{
    auto *it = ui->tblSalary->item(row, colCancelPayment);
    if (!it) {
        it = new QTableWidgetItem();
        it->setFlags(it->flags() & ~Qt::ItemIsEditable);
        it->setTextAlignment(Qt::AlignCenter);
        ui->tblSalary->setItem(row, colCancelPayment, it);
    }
    if (isPaymentPosted(row)) {
        it->setText(tr("Cancel"));
        it->setForeground(QBrush(QColor(QStringLiteral("#b00020"))));
    } else {
        it->setText(QString());
        it->setForeground(QBrush());
    }
}

void C5SalaryEditor::cancelPaymentForRow(int row)
{
    if (row < 0 || row >= ui->tblSalary->rowCount() || !isPaymentPosted(row)) {
        return;
    }
    if (!mUser->check(cp_t9_salary_cancel_payment)) {
        C5Message::error(tr("Access denied"));
        return;
    }

    const auto *itStaff = ui->tblSalary->item(row, colStaffId);
    const int staffId = itStaff ? itStaff->text().toInt() : 0;
    if (staffId <= 0) {
        return;
    }

    const QString name = ui->tblSalary->item(row, colName) ? ui->tblSalary->item(row, colName)->text() : QString();
    if (C5Message::question(tr("Cancel salary payment for %1?").arg(name.isEmpty() ? QString::number(staffId) : name))
            != QDialog::Accepted) {
        return;
    }

    const QString dateStr = ui->deDate->date().toString(QStringLiteral("yyyy-MM-dd"));
    NInterface::query1(QStringLiteral("/engine/v2/officen/salary/cancel-payment"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("date"), dateStr}, {QStringLiteral("staff"), staffId}},
                       [this](const QJsonObject &) {
                           open(ui->deDate->date());
                       });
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
    mPaymentPresets = paymentChoices();
    mCurrentPayment = StorePaymentPreset();
    if (!preset.isUnpaid()) {
        for (const StorePaymentPreset &p : mPaymentPresets) {
            if (p.cashboxId == preset.cashboxId && p.cashboxId > 0) {
                mCurrentPayment = p;
                break;
            }
        }
        if (mCurrentPayment.isUnpaid()) {
            // Saved document keeps its source visible even if it is no longer in the settings.
            mCurrentPayment = preset;
            if (mCurrentPayment.paymentTypeId <= 0) {
                mCurrentPayment.paymentTypeId = PAYMENT_TYPE_CASH;
            }
            mCurrentPayment.paymentTypeName = PaymentTypeNames::title(mCurrentPayment.paymentTypeId);
            mCurrentPayment.currencyId = 1;
            mPaymentPresets.append(mCurrentPayment);
        }
    }
    rebuildPaymentCombo();
}

void C5SalaryEditor::rebuildPaymentCombo()
{
    mUpdatingPaymentCombo = true;
    const QSignalBlocker blocker(ui->cbPayment);
    ui->cbPayment->clear();
    for (const StorePaymentPreset &p : mPaymentPresets) {
        if (p.cashboxId <= 0) {
            ui->cbPayment->addItem(tr("Not from cashbox"));
        } else if (p.paymentTypeId == PAYMENT_TYPE_CASH) {
            ui->cbPayment->addItem(p.cashboxName);
        } else {
            ui->cbPayment->addItem(p.label() + QStringLiteral(" — ") + p.cashboxName);
        }
    }

    int idx = -1;
    if (mCurrentPayment.isUnpaid()) {
        for (int i = 0; i < mPaymentPresets.size(); ++i) {
            if (mPaymentPresets.at(i).cashboxId <= 0) {
                idx = i;
                break;
            }
        }
        if (idx < 0 && !mPaymentPresets.isEmpty()) {
            mCurrentPayment = mPaymentPresets.first();
            idx = 0;
        }
    } else {
        for (int i = 0; i < mPaymentPresets.size(); ++i) {
            if (mPaymentPresets.at(i).cashboxId == mCurrentPayment.cashboxId
                && mPaymentPresets.at(i).cashboxId > 0) {
                idx = i;
                break;
            }
        }
    }
    if (idx >= 0) {
        ui->cbPayment->setCurrentIndex(idx);
    }
    mUpdatingPaymentCombo = false;
}

void C5SalaryEditor::on_cbPayment_currentIndexChanged(int index)
{
    if (mUpdatingPaymentCombo || index < 0 || index >= mPaymentPresets.size()) {
        return;
    }
    const int oldId = defaultCashboxId();
    mCurrentPayment = mPaymentPresets.at(index);
    applyDefaultCashboxToRows(oldId);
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
    const int oldId = defaultCashboxId();
    selectPayment(mCurrentPayment);
    applyDefaultCashboxToRows(oldId);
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
            + QStringLiteral("</th><th>") + tr("Cashbox").toHtmlEscaped()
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
        html += QStringLiteral("<td>") + cashboxNameOf(i).toHtmlEscaped() + QStringLiteral("</td>");
        html += QStringLiteral("</tr>");
    }

    html += QStringLiteral("</tbody></table>");
    html += QStringLiteral("<p><b>") + tr("Total accrued: %1").arg(ui->leTotalAmount->text()).toHtmlEscaped() + QStringLiteral("</b></p>");
    html += QStringLiteral("<p><b>") + tr("Total payment: %1").arg(ui->lePaymentTotal->text()).toHtmlEscaped() + QStringLiteral("</b></p>");
    html += QStringLiteral("</body></html>");
    return html;
}
