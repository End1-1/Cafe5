#include "dlgmenuname.h"
#include "ui_dlgmenuname.h"
#include "c5message.h"
#include "c5user.h"
#include "dlgconfirmnumber.h"
#include "ninterface.h"
#include <QDate>

namespace {

QDate unsetDate()
{
    return QDate(2000, 1, 1);
}

void configureNullableDate(QDateEdit *edit)
{
    const QDate unset = unsetDate();
    edit->setMinimumDate(unset);
    edit->setSpecialValueText(QObject::tr("Not set"));
    edit->setDate(unset);
}

QString dateOrEmpty(QDateEdit *edit)
{
    if(edit->date() <= unsetDate()) {
        return QString();
    }
    return edit->date().toString(QStringLiteral("yyyy-MM-dd"));
}

void setNullableDate(QDateEdit *edit, const QString &iso)
{
    const QDate unset = unsetDate();
    const QDate d = QDate::fromString(iso.trimmed(), QStringLiteral("yyyy-MM-dd"));
    if(!d.isValid() || d <= unset) {
        edit->setDate(unset);
        return;
    }
    edit->setDate(d);
}

} // namespace

DlgMenuName::DlgMenuName(C5User *user, int id, QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgMenuName)
    , mUser(user)
    , mId(id)
{
    ui->setupUi(this);
    configureNullableDate(ui->deStart);
    configureNullableDate(ui->deEnd);
    ui->btnDelete->setVisible(mId > 0);
    setWindowTitle(mId > 0 ? tr("Edit menu name") : tr("New menu name"));

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgMenuName::trySave);
    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
    connect(ui->btnDelete, &QPushButton::clicked, this, &DlgMenuName::tryDelete);

    loadData();
}

DlgMenuName::~DlgMenuName()
{
    delete ui;
}

void DlgMenuName::loadData()
{
    if(mId <= 0) {
        ui->leName->clear();
        ui->leComment->clear();
        setNullableDate(ui->deStart, QString());
        setNullableDate(ui->deEnd, QString());
        ui->chEnabled->setChecked(true);
        ui->leName->setFocus();
        return;
    }

    NInterface::query1(QStringLiteral("/engine/v2/officen/menunames/get"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("f_id"), mId}},
                       [this](const QJsonObject &jdoc) {
                           const QJsonObject row = jdoc.value(QStringLiteral("row")).toObject();
                           mId = row.value(QStringLiteral("f_id")).toInt(mId);
                           ui->leName->setText(row.value(QStringLiteral("f_name")).toString());
                           setNullableDate(ui->deStart, row.value(QStringLiteral("f_dateStart")).toString());
                           setNullableDate(ui->deEnd, row.value(QStringLiteral("f_dateEnd")).toString());
                           ui->leComment->setText(row.value(QStringLiteral("f_comment")).toString());
                           ui->chEnabled->setChecked(row.value(QStringLiteral("f_enabled")).toInt(1) == 1);
                           ui->leName->setFocus();
                       });
}

void DlgMenuName::trySave()
{
    const QString name = ui->leName->text().trimmed();
    if(name.isEmpty()) {
        C5Message::error(tr("Name is required"));
        return;
    }

    const QString start = dateOrEmpty(ui->deStart);
    const QString end = dateOrEmpty(ui->deEnd);
    if(!start.isEmpty() && !end.isEmpty() && end < start) {
        C5Message::error(tr("End date must be after start date"));
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/menunames/save"),
                      mUser->mSessionKey,
                      this,
                      {
                          {QStringLiteral("f_id"), mId},
                          {QStringLiteral("f_name"), name},
                          {QStringLiteral("f_dateStart"), start},
                          {QStringLiteral("f_dateEnd"), end},
                          {QStringLiteral("f_comment"), ui->leComment->text().trimmed()},
                          {QStringLiteral("f_enabled"), ui->chEnabled->isChecked() ? 1 : 0},
                      },
                      [this](const QJsonObject &jdoc) {
                          mId = jdoc.value(QStringLiteral("f_id")).toInt(mId);
                          accept();
                      },
                      [](const QJsonObject &) { return false; },
                      true);
}

void DlgMenuName::tryDelete()
{
    if(mId <= 0) {
        return;
    }

    const QString menuName = ui->leName->text().trimmed();
    const QString message = tr("All dishes of menu \"%1\" (including QR menu) will be deleted. This cannot be undone.")
                                .arg(menuName.isEmpty() ? QString::number(mId) : menuName);
    if(!DlgConfirmNumber::ask(this, tr("Delete menu name"), message)) {
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/menunames/remove"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("f_id"), mId}},
                      [this](const QJsonObject &) { accept(); },
                      [](const QJsonObject &) { return false; },
                      true);
}
