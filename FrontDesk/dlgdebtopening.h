#pragma once

#include <QDate>
#include <QDialog>

class C5User;

namespace Ui
{
class DlgDebtOpening;
}

class DlgDebtOpening : public QDialog
{
    Q_OBJECT

public:
    explicit DlgDebtOpening(C5User *user, QWidget *parent, int docType, int currencyId, const QDate &defaultDate);
    ~DlgDebtOpening() override;

    void setPartner(int partnerId, const QString &partnerName);

private:
    void reloadOpening();
    void tryAccept();
    void onDeleteClicked();
    void postSave(bool removeRow);

    Ui::DlgDebtOpening *ui;
    C5User *mUser = nullptr;
    int mDocType = 1;
    int mCurrencyId = 1;
    QDate mDefaultDate;
    int mLoadSeq = 0;
    bool mHasRow = false;
    bool mSaving = false;
};
