#include "dlgdebtopening.h"
#include "ui_dlgdebtopening.h"
#include "c5codenameselectorfunctions.h"
#include "c5message.h"
#include "c5user.h"
#include "format_date.h"
#include "ninterface.h"
#include <QDate>
#include <QDialogButtonBox>
#include <QJsonObject>
#include <QPointer>
#include <QPushButton>

DlgDebtOpening::DlgDebtOpening(C5User *user, QWidget *parent, int docType, int currencyId, const QDate &defaultDate)
    : QDialog(parent)
    , ui(new Ui::DlgDebtOpening)
    , mUser(user)
    , mDocType(docType == 2 ? 2 : 1)
    , mCurrencyId(currencyId > 0 ? currencyId : 1)
    , mDefaultDate(defaultDate.isValid() ? defaultDate : QDate(2000, 1, 1))
{
    ui->setupUi(this);
    ui->wPartner->setNameWordWrap(true);
    ui->deDate->setDate(mDefaultDate);
    ui->spAmount->setDouble(0);
    ui->btnDelete->setVisible(false);
    ui->btnDelete->setStyleSheet(QStringLiteral("QPushButton { color: #b00020; }"));
    const QString partnerLabel = mDocType == 2 ? tr("Customer") : tr("Supplier");
    setWindowTitle(tr("Initial balance") + QStringLiteral(" — ") + partnerLabel);
    ui->lbHint->setText(mDocType == 1
        ? tr("Positive amount is what we owe this supplier. Put the date before the report period so the amount is included in the opening balance.")
        : tr("Positive amount is what this customer owes us. Put the date before the report period so the amount is included in the opening balance."));
    ui->wPartner->setSelectorName(partnerLabel);
    ui->wPartner->selectorCallback = [this](C5CodeNameSelector *s) {
        if(mDocType == 2) {
            partnerCustomerItemSelector(s);
        } else {
            partnerSupplierItemSelector(s);
        }
        reloadOpening();
    };

    connect(ui->buttonBox, &QDialogButtonBox::accepted, this, &DlgDebtOpening::tryAccept);
    connect(ui->btnDelete, &QPushButton::clicked, this, &DlgDebtOpening::onDeleteClicked);
}

DlgDebtOpening::~DlgDebtOpening()
{
    delete ui;
}

void DlgDebtOpening::setPartner(int partnerId, const QString &partnerName)
{
    if(partnerId <= 0) {
        return;
    }
    ui->wPartner->setCodeAndName(partnerId, partnerName);
    reloadOpening();
}

void DlgDebtOpening::reloadOpening()
{
    const int partnerId = ui->wPartner->value();
    const int seq = ++mLoadSeq;
    if(partnerId <= 0) {
        mHasRow = false;
        ui->btnDelete->setVisible(false);
        ui->spAmount->setDouble(0);
        ui->deDate->setDate(mDefaultDate);
        ui->leComment->clear();
        return;
    }

    QPointer<DlgDebtOpening> self(this);
    QJsonObject params;
    params.insert(QStringLiteral("partner_id"), partnerId);
    params.insert(QStringLiteral("doc_type"), mDocType);
    params.insert(QStringLiteral("currency_id"), mCurrencyId);
    NInterface::query1(QStringLiteral("/engine/v2/waiter/cashbox/get-opening-balance"),
                       mUser->mSessionKey,
                       this,
                       params,
                       [self, seq, partnerId](const QJsonObject &jo) {
                           if(!self || seq != self->mLoadSeq || self->ui->wPartner->value() != partnerId) {
                               return;
                           }
                           const QJsonObject opening = jo.value(QStringLiteral("opening")).toObject();
                           self->mHasRow = opening.value(QStringLiteral("debt_id")).toInt() > 0;
                           self->ui->btnDelete->setVisible(self->mHasRow);
                           if(!self->mHasRow) {
                               self->ui->spAmount->setDouble(0);
                               self->ui->deDate->setDate(self->mDefaultDate);
                               self->ui->leComment->clear();
                               return;
                           }
                           self->ui->spAmount->setDouble(opening.value(QStringLiteral("amount")).toDouble());
                           const QDate d = QDate::fromString(opening.value(QStringLiteral("date")).toString(),
                                                             QStringLiteral("yyyy-MM-dd"));
                           self->ui->deDate->setDate(d.isValid() ? d : self->mDefaultDate);
                           self->ui->leComment->setText(opening.value(QStringLiteral("comment")).toString());
                       });
}

void DlgDebtOpening::tryAccept()
{
    if(ui->wPartner->value() <= 0) {
        C5Message::error(mDocType == 2 ? tr("Select customer") : tr("Select supplier"));
        return;
    }
    if(!ui->deDate->date().isValid()) {
        C5Message::error(tr("Invalid date"));
        return;
    }
    if(qAbs(ui->spAmount->getDouble()) < 0.00001) {
        C5Message::error(tr("Enter a non-zero amount, or delete the initial balance."));
        return;
    }
    postSave(false);
}

void DlgDebtOpening::onDeleteClicked()
{
    if(!mHasRow) {
        return;
    }
    if(C5Message::question(tr("Delete the initial balance?")) != QDialog::Accepted) {
        return;
    }
    postSave(true);
}

void DlgDebtOpening::postSave(bool removeRow)
{
    if(mSaving) {
        return;
    }
    if(ui->wPartner->value() <= 0) {
        C5Message::error(mDocType == 2 ? tr("Select customer") : tr("Select supplier"));
        return;
    }
    mSaving = true;

    QPointer<DlgDebtOpening> self(this);
    QJsonObject params;
    params.insert(QStringLiteral("partner_id"), ui->wPartner->value());
    params.insert(QStringLiteral("doc_type"), mDocType);
    params.insert(QStringLiteral("currency_id"), mCurrencyId);
    params.insert(QStringLiteral("date"), ui->deDate->date().toString(FORMAT_DATE_TO_STR_MYSQL));
    params.insert(QStringLiteral("amount"), removeRow ? 0 : ui->spAmount->getDouble());
    params.insert(QStringLiteral("comment"), ui->leComment->text().trimmed());
    params.insert(QStringLiteral("delete"), removeRow ? 1 : 0);
    NInterface::query(QStringLiteral("/engine/v2/waiter/cashbox/save-opening-balance"),
                      mUser->mSessionKey,
                      this,
                      params,
                      [self](const QJsonObject &) {
                          if(!self) {
                              return;
                          }
                          self->mSaving = false;
                          self->accept();
                      },
                      [self](const QJsonObject &) {
                          if(self) {
                              self->mSaving = false;
                          }
                          return false;
                      });
}
