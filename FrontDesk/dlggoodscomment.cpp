#include "dlggoodscomment.h"
#include "ui_dlggoodscomment.h"
#include "c5message.h"
#include "c5user.h"
#include "ninterface.h"

DlgGoodsComment::DlgGoodsComment(C5User *user, int id, QWidget *parent)
    : QDialog(parent)
    , ui(new Ui::DlgGoodsComment)
    , mUser(user)
    , mId(id)
{
    ui->setupUi(this);
    ui->btnDelete->setVisible(mId > 0);
    setWindowTitle(mId > 0 ? tr("Edit goods comment") : tr("New goods comment"));

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgGoodsComment::trySave);
    connect(ui->buttonBox, &QDialogButtonBox::rejected, this, &QDialog::reject);
    connect(ui->btnDelete, &QPushButton::clicked, this, &DlgGoodsComment::tryDelete);

    loadData();
}

DlgGoodsComment::~DlgGoodsComment()
{
    delete ui;
}

void DlgGoodsComment::loadData()
{
    if(mId <= 0) {
        ui->leName->clear();
        ui->leName->setFocus();
        return;
    }

    NInterface::query1(QStringLiteral("/engine/v2/officen/goodscomments/get"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("f_id"), mId}},
                       [this](const QJsonObject &jdoc) {
                           const QJsonObject row = jdoc.value(QStringLiteral("row")).toObject();
                           mId = row.value(QStringLiteral("f_id")).toInt(mId);
                           ui->leName->setText(row.value(QStringLiteral("f_name")).toString());
                           ui->leName->setFocus();
                       });
}

void DlgGoodsComment::trySave()
{
    const QString name = ui->leName->text().trimmed();
    if(name.isEmpty()) {
        C5Message::error(tr("Name is required"));
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/goodscomments/save"),
                      mUser->mSessionKey,
                      this,
                      {
                          {QStringLiteral("f_id"), mId},
                          {QStringLiteral("f_name"), name},
                      },
                      [this](const QJsonObject &jdoc) {
                          mId = jdoc.value(QStringLiteral("f_id")).toInt(mId);
                          accept();
                      },
                      [](const QJsonObject &) { return false; },
                      true);
}

void DlgGoodsComment::tryDelete()
{
    if(mId <= 0) {
        return;
    }

    if(C5Message::question(tr("Delete selected goods comment?")) != QDialog::Accepted) {
        return;
    }

    NInterface::query(QStringLiteral("/engine/v2/officen/goodscomments/remove"),
                      mUser->mSessionKey,
                      this,
                      {{QStringLiteral("f_id"), mId}},
                      [this](const QJsonObject &) { accept(); },
                      [](const QJsonObject &) { return false; },
                      true);
}
