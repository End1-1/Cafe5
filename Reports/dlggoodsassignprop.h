#ifndef DLGGOODSASSIGNPROP_H
#define DLGGOODSASSIGNPROP_H

#include <QDialog>
#include <QJsonObject>

namespace Ui {
class DlgGoodsAssignProp;
}

class DlgGoodsAssignProp : public QDialog
{
    Q_OBJECT

public:
    explicit DlgGoodsAssignProp(int goodsCount, QWidget *parent = nullptr);
    ~DlgGoodsAssignProp() override;

    QJsonObject fields() const;

private slots:
    void tryAccept();

private:
    void setEditorsEnabled();

    Ui::DlgGoodsAssignProp *ui;
};

#endif
