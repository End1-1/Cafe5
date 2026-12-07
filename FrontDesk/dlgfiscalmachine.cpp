#include "dlgfiscalmachine.h"
#include "ui_dlgfiscalmachine.h"
#include "c5message.h"
#include "c5user.h"
#include "ninterface.h"
#include <QJsonObject>
#include <QTime>

DlgFiscalMachine::DlgFiscalMachine(C5User *user, int id, QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgFiscalMachine)
    , mUser(user)
    , mId(id)
{
    ui->setupUi(this);
    ui->btnDelete->setVisible(mId > 0);
    setWindowTitle(mId > 0 ? tr("Edit fiscal machine") : tr("New fiscal machine"));

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgFiscalMachine::trySave);
    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
    connect(ui->btnDelete, &QPushButton::clicked, this, &DlgFiscalMachine::tryDelete);
    connect(ui->chSimpleHdm, &QCheckBox::toggled, this, [this](bool on) {
        ui->labelDept->setEnabled(on);
        ui->sbDefaultDept->setEnabled(on);
    });
    connect(ui->chWorkHours, &QCheckBox::toggled, this, &DlgFiscalMachine::updateWorkHoursEnabled);

    loadData();
}

DlgFiscalMachine::~DlgFiscalMachine()
{
    delete ui;
}

void DlgFiscalMachine::updateWorkHoursEnabled(bool on)
{
    ui->labelWorkFrom->setEnabled(on);
    ui->teWorkFrom->setEnabled(on);
    ui->labelWorkTo->setEnabled(on);
    ui->teWorkTo->setEnabled(on);
}

void DlgFiscalMachine::applyRow(const QJsonObject &row)
{
    mId = row.value(QStringLiteral("f_id")).toInt(mId);
    ui->leName->setText(row.value(QStringLiteral("f_name")).toString());
    ui->leIp->setText(row.value(QStringLiteral("f_ip")).toString());
    ui->sbPort->setValue(row.value(QStringLiteral("f_port")).toInt());
    ui->lePassword->setText(row.value(QStringLiteral("f_password")).toString());
    ui->leOpPin->setText(row.value(QStringLiteral("f_op_pin")).toString());
    ui->leOpPass->setText(row.value(QStringLiteral("f_op_pass")).toString());
    ui->chExternalPos->setChecked(row.value(QStringLiteral("f_external_pos")).toInt() == 1);
    ui->chIdramExternalPos->setChecked(row.value(QStringLiteral("f_idram_ext_pos")).toInt() == 1);
    ui->chAutoFiscal->setChecked(row.value(QStringLiteral("f_auto_fiscal")).toInt() == 1);
    ui->chSimpleHdm->setChecked(row.value(QStringLiteral("f_simple_fiscal")).toInt() == 1);
    ui->sbDefaultDept->setValue(row.value(QStringLiteral("f_default_dept")).toInt(1));
    ui->labelDept->setEnabled(ui->chSimpleHdm->isChecked());
    ui->sbDefaultDept->setEnabled(ui->chSimpleHdm->isChecked());

    ui->chWorkHours->setChecked(row.value(QStringLiteral("f_work_hours")).toInt() == 1);
    auto parseTime = [](const QJsonValue &v, const QTime &fallback) {
        const QString s = v.toString().trimmed();
        if (s.isEmpty()) {
            return fallback;
        }
        QTime t = QTime::fromString(s, QStringLiteral("HH:mm:ss"));
        if (!t.isValid()) {
            t = QTime::fromString(s, QStringLiteral("HH:mm"));
        }
        return t.isValid() ? t : fallback;
    };
    ui->teWorkFrom->setTime(parseTime(row.value(QStringLiteral("f_work_from")), QTime(9, 0)));
    ui->teWorkTo->setTime(parseTime(row.value(QStringLiteral("f_work_to")), QTime(23, 0)));
    updateWorkHoursEnabled(ui->chWorkHours->isChecked());
}

void DlgFiscalMachine::loadData()
{
    if (mId <= 0) {
        applyRow(QJsonObject{
            {QStringLiteral("f_id"), 0},
            {QStringLiteral("f_default_dept"), 1},
            {QStringLiteral("f_simple_fiscal"), 0},
            {QStringLiteral("f_work_hours"), 0},
            {QStringLiteral("f_work_from"), QStringLiteral("09:00:00")},
            {QStringLiteral("f_work_to"), QStringLiteral("23:00:00")},
        });
        return;
    }

    NInterface::query1(QStringLiteral("/engine/v2/officen/editors/get-item"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("editor"), QStringLiteral("form_fiscal_machines")},
                        {QStringLiteral("id"), mId}},
                       [this](const QJsonObject &jdoc) {
                           applyRow(jdoc.value(QStringLiteral("row")).toObject());
                       });
}

void DlgFiscalMachine::trySave()
{
    const QString name = ui->leName->text().trimmed();
    if (name.isEmpty()) {
        C5Message::error(tr("Name is required"));
        return;
    }

    if (ui->chSimpleHdm->isChecked() && ui->sbDefaultDept->value() <= 0) {
        C5Message::error(tr("Բաժին (dep) must be greater than zero"));
        return;
    }

    const bool workHours = ui->chWorkHours->isChecked();
    const QString workFrom = ui->teWorkFrom->time().toString(QStringLiteral("HH:mm:ss"));
    const QString workTo = ui->teWorkTo->time().toString(QStringLiteral("HH:mm:ss"));

    NInterface::query(QStringLiteral("/engine/v2/officen/editors/save"),
                      mUser->mSessionKey,
                      this,
                      {
                          {QStringLiteral("editor"), QStringLiteral("form_fiscal_machines")},
                          {QStringLiteral("f_id"), mId},
                          {QStringLiteral("f_name"), name},
                          {QStringLiteral("f_ip"), ui->leIp->text().trimmed()},
                          {QStringLiteral("f_port"), ui->sbPort->value()},
                          {QStringLiteral("f_password"), ui->lePassword->text()},
                          {QStringLiteral("f_op_pin"), ui->leOpPin->text().trimmed()},
                          {QStringLiteral("f_op_pass"), ui->leOpPass->text()},
                          {QStringLiteral("f_external_pos"), ui->chExternalPos->isChecked() ? 1 : 0},
                          {QStringLiteral("f_idram_ext_pos"), ui->chIdramExternalPos->isChecked() ? 1 : 0},
                          {QStringLiteral("f_auto_fiscal"), ui->chAutoFiscal->isChecked() ? 1 : 0},
                          {QStringLiteral("f_default_dept"), ui->sbDefaultDept->value()},
                          {QStringLiteral("f_simple_fiscal"), ui->chSimpleHdm->isChecked() ? 1 : 0},
                          {QStringLiteral("f_work_hours"), workHours ? 1 : 0},
                          {QStringLiteral("f_work_from"), workHours ? workFrom : QString()},
                          {QStringLiteral("f_work_to"), workHours ? workTo : QString()},
                      },
                      [this](const QJsonObject &jdoc) {
                          mId = jdoc.value(QStringLiteral("f_id")).toInt(mId);
                          accept();
                      },
                      [](const QJsonObject &) { return false; },
                      true);
}

void DlgFiscalMachine::tryDelete()
{
    if (mId <= 0) {
        return;
    }

    if (C5Message::question(tr("Delete selected fiscal machine?")) != QDialog::Accepted) {
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/editors/remove"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("editor"), QStringLiteral("form_fiscal_machines")},
                       {QStringLiteral("f_id"), mId}},
                      [this](const QJsonObject &) { accept(); },
                      [](const QJsonObject &) { return false; },
                      true);
}
