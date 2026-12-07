#ifndef CR5GOODS_H
#define CR5GOODS_H

#include "c5reportwidget.h"
#include <QJsonObject>

class QMenu;
class CR5GoodsFilter;

class CR5Goods : public C5ReportWidget
{
    Q_OBJECT

public:
    CR5Goods(QWidget *parent = nullptr);

    virtual QToolBar *toolBar();

    QMenu *buildTableViewContextMenu(const QPoint &point) override;

    void setGroupFilter(int groupId);

public slots:
    virtual bool on_tblView_doubleClicked(const QModelIndex &index);

private:
    CR5GoodsFilter *fFilter;

private slots:
    void pricing();

    void groupPrice();

    void exportToScales();

    void deleteGoods();

    void printBarCodes();

    void selectBarcodeLabelTemplate();

    void armSoftMap();

    void buildWeb();

    void buildWebResponse(const QJsonObject &obj);

    void semiReadyPriceUpdate();

    void semiReadyPriceUpdateResponse(const QJsonObject jdoc);

    void assignProperty();

    void undoPropertyAssignment();

    QList<int> selectedGoodsIds() const;
};

#endif // CR5GOODS_H
