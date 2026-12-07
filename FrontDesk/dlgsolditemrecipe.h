#pragma once

#include <QDialog>
#include <QJsonObject>
#include <QString>

class C5User;

namespace Ui
{
class DlgSoldItemRecipe;
}

class DlgSoldItemRecipe : public QDialog
{
    Q_OBJECT

public:
    explicit DlgSoldItemRecipe(C5User *user,
                               int goodsId,
                               const QString &goodsName,
                               QWidget *parent = nullptr);
    ~DlgSoldItemRecipe() override;

private:
    void loadData();
    void fillTable(const QJsonObject &response);

    Ui::DlgSoldItemRecipe *ui = nullptr;
    C5User *mUser = nullptr;
    int mGoodsId = 0;
    QString mGoodsName;
};
