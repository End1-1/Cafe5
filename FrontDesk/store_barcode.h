#ifndef STORE_BARCODE_H
#define STORE_BARCODE_H

#include "c5database.h"
#include "struct_goods_item.h"
#include <QString>

inline QString normalizeStoreBarcode(QString code)
{
    code = code.trimmed();
    if (code.startsWith(QLatin1Char(';'))) {
        code.remove(0, 1);
    }
    if (code.endsWith(QLatin1Char('?'))) {
        code.chop(1);
    }
    return code.trimmed();
}

inline bool lookupStoreGoodsByBarcode(const QString &barcode, GoodsItem &g)
{
    if (barcode.isEmpty()) {
        return false;
    }

    C5Database db;
    db[":barcode"] = barcode;
    db.exec("select g.f_id, g.f_name, u.f_name as f_unit_name, g.f_lastinputprice, "
            "if(length(coalesce(g.f_adg, '')) > 0, g.f_adg, gr.f_adgcode) as f_adgt "
            "from c_goods g "
            "left join c_units u on u.f_id = g.f_unit "
            "left join c_groups gr on gr.f_id = g.f_group "
            "left join c_goods_multiscancode m on m.f_goods = g.f_id "
            "where g.f_scancode = :barcode or m.f_id = :barcode "
            "limit 1");
    if (!db.nextRow()) {
        return false;
    }

    g = GoodsItem();
    g.id = db.getInt("f_id");
    g.name = db.getString("f_name");
    g.unitName = db.getString("f_unit_name");
    g.lastInputPrice = db.getDouble("f_lastinputprice");
    g.adgt = db.getString("f_adgt");
    g.barcode = barcode;
    return g.id > 0;
}

#endif // STORE_BARCODE_H
