#pragma once
#include <initializer_list>
#include <QAction>
#include <QCoreApplication>
#include <QMenu>
#include "c5codenameselector.h"
#include "c5database.h"
#include "c5structtableview.h"
#include "dict_payment_type.h"
#include "store_doc_status.h"
#include "store_doc_type.h"
#include "struct_cashbox.h"
#include "struct_currency.h"
#include "struct_goods_group.h"
#include "struct_goods_item.h"
#include "struct_partner.h"
#include "struct_storage_item.h"
#include "struct_employee.h"
#include "struct_employee_group.h"
#include "dict_goods_types.h"

inline auto hallItemSelector = [](C5CodeNameSelector *s) {
    C5Database db;
    QMenu menu;
    if (db.exec("select f_id, f_name from h_halls order by f_name")) {
        while (db.nextRow()) {
            QAction *const a = menu.addAction(db.getString(1));
            a->setData(db.getInt(0));
        }
    }
    if (menu.actions().isEmpty()) {
        QAction *const empty = menu.addAction(QCoreApplication::translate("Hall", "No halls"));
        empty->setEnabled(false);
    }
    QAction *const picked = menu.exec(s->getPosition());
    if (!picked || !picked->isEnabled()) {
        return;
    }
    s->setCodeAndName(picked->data().toInt(), picked->text());
};

template<typename T>
[[nodiscard]] inline QVector<T> selectItem(bool loadFirst = false, bool multiSelect = false,
                                           const QPoint &position = {-1, -1},
                                           C5StructTableView::RowFilter filter = {})
{
    return C5StructTableView::get<T>(SelectorName<T>::value, loadFirst, multiSelect, position, std::move(filter));
}

[[nodiscard]] inline QVector<GoodsItem> selectStoreDocGoods(bool multiSelect = false, const QPoint &position = {-1, -1})
{
    return C5StructTableView::get<GoodsItem>(SelectorName<GoodsItem>::value, false, multiSelect, position,
                                             [](const QJsonObject &jo) {
                                                 return jo.value(QStringLiteral("f_type")).toInt() == GOODS_TYPE_GOODS
                                                     || jo.value(QStringLiteral("f_store_doc")).toBool(true);
                                             });
}

template<typename T>
auto makeSelector(std::function<void(T)> callback = nullptr)
{
    return [callback](C5CodeNameSelector * s) {
        const auto r = selectItem<T>(false, false, s->getPosition());

        if(r.isEmpty())
            return;

        const auto &g = r.first();
        s->setCodeAndName(g.id, g.name);

        if(callback)
            callback(g);
    };
}

inline auto goodsItemSelector = [](C5CodeNameSelector *s)
{
    const auto r = selectItem<GoodsItem>(false, false, s->getPosition());

    if(r.isEmpty())
        return;

    const auto &g = r.first();
    s->setCodeAndName(g.id, g.name);
};

inline auto goodsGroupSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<GoodsGroupItem>(false, false, s->getPosition());

    if (r.isEmpty())
        return;

    const auto &g = r.first();
    s->setCodeAndName(g.id, g.name);
};

inline auto storeItemSelector = [](C5CodeNameSelector *s)
{
    const auto r = selectItem<StorageItem>(true, false, s->getPosition());

    if(r.isEmpty())
        return;

    const auto &g = r.first();
    s->setCodeAndName(g.id, g.name);
};

inline auto storeDocStatusItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<StoreDocStatusItem>(true, false, s->getPosition());

    if (r.isEmpty())
        return;

    const auto &g = r.first();
    s->setCodeAndName(g.id, g.name);
};

inline auto storeDocTypeItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<StoreDocTypeItem>(true, false, s->getPosition());

    if (r.isEmpty())
        return;

    const auto &g = r.first();
    s->setCodeAndName(g.id, g.name);
};

inline void applyPartnerSelection(C5CodeNameSelector *s, const PartnerItem &g)
{
    QStringList name;
    if (!g.taxName.isEmpty()) {
        name.append(g.taxName);
    }
    if (!g.contactName.isEmpty()) {
        name.append(g.contactName);
    }
    s->setCodeAndName(g.id, name.join(","));
}

/** c_partners.f_category: 1 general, 2 supplier, 3 customer. 0/null treated as general. */
inline bool partnerCategoryIn(const QJsonObject &jo, std::initializer_list<int> allowed)
{
    int cat = jo.value(QStringLiteral("f_category")).toInt();
    if (cat <= 0) {
        cat = 1;
    }
    for (int a : allowed) {
        if (cat == a) {
            return true;
        }
    }
    return false;
}

inline auto partnerItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<PartnerItem>(true, false, s->getPosition());
    if (r.isEmpty()) {
        return;
    }
    applyPartnerSelection(s, r.first());
};

/** Purchase / supplier debts: general + suppliers. */
inline auto partnerSupplierItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<PartnerItem>(true, false, s->getPosition(),
                                           [](const QJsonObject &jo) {
                                               return partnerCategoryIn(jo, {1, 2});
                                           });
    if (r.isEmpty()) {
        return;
    }
    applyPartnerSelection(s, r.first());
};

/** Customer debts / sales: general + customers. */
inline auto partnerCustomerItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<PartnerItem>(true, false, s->getPosition(),
                                           [](const QJsonObject &jo) {
                                               return partnerCategoryIn(jo, {1, 3});
                                           });
    if (r.isEmpty()) {
        return;
    }
    applyPartnerSelection(s, r.first());
};

inline auto currencyItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<StructCurrency>(true, false, s->getPosition());
    if (r.isEmpty()) {
        return;
    }
    const auto &g = r.first();
    s->setCodeAndName(g.id, g.name);
};

inline auto cashboxItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<StructCashbox>(true, false, s->getPosition());
    if (r.isEmpty()) {
        return;
    }
    const auto &g = r.first();
    s->setCodeAndName(g.id, g.name);
};

inline auto paymentTypeItemSelector = [](C5CodeNameSelector *s) {
    QMenu menu;
    for (int pt : payment_types) {
        const char *const nm = payment_names.value(pt);
        if (!nm) {
            continue;
        }
        QAction *const a = menu.addAction(QCoreApplication::translate("PaymentType", nm));
        a->setData(pt);
    }
    QAction *const picked = menu.exec(s->getPosition());
    if (!picked) {
        return;
    }
    s->setCodeAndName(picked->data().toInt(), picked->text());
};

inline auto goodsTypeItemSelector = [](C5CodeNameSelector *s) {
    QMenu menu;
    for (int gt : goods_types) {
        const QString name = goodsTypeDisplayName(gt);
        if (name.isEmpty()) {
            continue;
        }
        QAction *const a = menu.addAction(name);
        a->setData(gt);
    }
    QAction *const picked = menu.exec(s->getPosition());
    if (!picked) {
        return;
    }
    s->setCodeAndName(picked->data().toInt(), picked->text());
};

inline auto employeeItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<StructEmployee>(true, false, s->getPosition());
    if (r.isEmpty()) {
        return;
    }
    const auto &g = r.first();
    QStringList name;
    if (!g.firstName.isEmpty() || !g.lastName.isEmpty()) {
        name.append(QString("%1 %2").arg(g.firstName, g.lastName).trimmed());
    }
    if (!g.login.isEmpty()) {
        name.append(g.login);
    }
    s->setCodeAndName(g.id, name.join(", "));
};

inline auto employeeGroupItemSelector = [](C5CodeNameSelector *s) {
    const auto r = selectItem<StructEmployeeGroup>(true, false, s->getPosition());
    if (r.isEmpty()) {
        return;
    }
    const auto &g = r.first();
    s->setCodeAndName(g.id, g.name);
};

inline auto ararixGroupItemSelector = [](C5CodeNameSelector *s) {
    C5Database db;
    QMenu menu;
    if (db.exec("select f_id, f_name from ararix_goods_groups order by f_sort, f_name")) {
        while (db.nextRow()) {
            QAction *const a = menu.addAction(db.getString(1));
            a->setData(db.getInt(0));
        }
    }
    if (menu.actions().isEmpty()) {
        QAction *const empty = menu.addAction(QCoreApplication::translate("Ararix", "No Ararix groups"));
        empty->setEnabled(false);
    }
    QAction *const picked = menu.exec(s->getPosition());
    if (!picked || !picked->isEnabled()) {
        return;
    }
    s->setCodeAndName(picked->data().toInt(), picked->text());
};

inline auto ararixCountryItemSelector = [](C5CodeNameSelector *s) {
    C5Database db;
    QMenu menu;
    if (db.exec("select f_id, f_name from ararix_goods_country order by f_sort, f_name")) {
        while (db.nextRow()) {
            QAction *const a = menu.addAction(db.getString(1));
            a->setData(db.getInt(0));
        }
    }
    if (menu.actions().isEmpty()) {
        QAction *const empty = menu.addAction(QCoreApplication::translate("Ararix", "No cuisine countries"));
        empty->setEnabled(false);
    }
    QAction *const picked = menu.exec(s->getPosition());
    if (!picked || !picked->isEnabled()) {
        return;
    }
    s->setCodeAndName(picked->data().toInt(), picked->text());
};

inline auto mapPointToGlobal(QWidget *w)
{
    return w->mapToGlobal(QPoint(0, w->height()));
}
