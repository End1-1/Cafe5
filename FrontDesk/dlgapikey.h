#pragma once

#include <QDialog>
#include <QJsonArray>
#include <QJsonObject>

class C5User;

namespace Ui
{
class DlgApiKey;
}

class DlgApiKey : public QDialog
{
    Q_OBJECT

public:
    explicit DlgApiKey(C5User *user, int id, QWidget *parent = nullptr);
    ~DlgApiKey() override;

    int recordId() const { return mId; }

private slots:
    void loadData();
    void trySave();
    void tryDelete();
    void onPartnerChanged(int index);

private:
    void applyRow(const QJsonObject &row);
    void applyPartnerMeta(const QString &partner);
    void updateWebsaleFieldsVisible();
    void fillPartners(const QString &selectedPartner);
    void fillTables(const QJsonArray &tables, int selectedId);
    void fillCashboxes(const QJsonArray &cashboxes, const QJsonObject &row);
    void fillStores(const QJsonArray &stores, int selectedId);
    void fillNamedCombo(class QComboBox *combo, const QJsonArray &rows, int selectedId,
                        const QString &emptyLabel);
    QString currentPartner() const;

    Ui::DlgApiKey *ui = nullptr;
    C5User *mUser = nullptr;
    int mId = 0;
    QJsonArray mPartners;
};
