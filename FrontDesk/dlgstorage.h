#pragma once

#include <QDialog>
#include <QJsonArray>
#include <QJsonObject>

class C5User;

namespace Ui
{
class DlgStorage;
}

class DlgStorage : public QDialog
{
    Q_OBJECT

public:
    explicit DlgStorage(C5User *user, int id, QWidget *parent = nullptr);
    ~DlgStorage() override;

    int recordId() const { return mId; }

private slots:
    void loadData();
    void trySave();
    void tryDelete();

private:
    void applyRow(const QJsonObject &row);
    void fillStates(const QJsonArray &states, int selectedId);
    QString deleteWarningMessage(const QString &storageName, bool hasPurchaseDebt,
                                 int purchaseDebtCount, double purchaseDebtSum) const;
    void confirmAndRemove(const QString &storageName, bool hasPurchaseDebt,
                          int purchaseDebtCount, double purchaseDebtSum);

    Ui::DlgStorage *ui = nullptr;
    C5User *mUser = nullptr;
    int mId = 0;
    bool mHasPurchaseDebt = false;
    int mPurchaseDebtCount = 0;
    double mPurchaseDebtSum = 0.0;
};
