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
    void onPartnerEdited(const QString &text);

private:
    void applyRow(const QJsonObject &row);
    void applyPartnerMeta(const QString &partner);
    void fillTables(const QJsonArray &tables, int selectedId);

    Ui::DlgApiKey *ui = nullptr;
    C5User *mUser = nullptr;
    int mId = 0;
    QJsonArray mPartners;
};
