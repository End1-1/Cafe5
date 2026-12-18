#pragma once
#include <QJsonArray>
#include <QJsonObject>
#include <QString>
#include "c5jsonparser.h"
#include "c5utils.h"
#include "struct_parent.h"

struct StoreUser
{
    QString uuid;
    int item_id = 0;
    QString item_name;
    QString unit_name;
    QString adgt;
    double qty = 0;
    double price = 0;
    double total() { return qty * price; }
    QString expire_date;
    QString comment;
    int row = 0;
    int pack_item_id = 0;
    QString pack_item_name;
    QString pack_unit_name;
    QString pack_adgt;
    double pack_qty = 0;
    QJsonObject toJson()
    {
        QJsonObject o{{"id", uuid},
                      {"item_id", item_id},
                      {"qty", qty},
                      {"price", price},
                      {"expire_date", expire_date},
                      {"comment", comment},
                      {"row", row}};
        if (pack_item_id > 0) {
            o.insert(QStringLiteral("pack_item_id"), pack_item_id);
            o.insert(QStringLiteral("pack_qty"), pack_qty);
        }
        return o;
    }
};

struct StoreInputDocument : public ParentItem
{
    QString uuid;
    QString user_id;
    QString date;
    int status = 2; // STORE_DOC_STATUS_DRAFT
    int type = 0;
    int create_user = 0;
    int store_in = 0;
    int cashbox_id = 0;
    QString cashbox_name;
    int payment_type_id = 0;
    QString payment_type_id_name;
    int currency_id = 0;
    QString currency_name;
    QString store_in_name;
    int store_out = 0;
    QString store_out_name;
    int version = 0;
    double sum = 0;
    double paid_amount = 0;
    int partner = 0;
    QList<StoreUser> items;

    QString partnerName() const { return data.value("f_partner_name").toString(); }
    QString comment() const { return data.value("comment").toString(); }

    QJsonObject toJson()
    {
        QJsonArray jitems;
        for (auto item : std::as_const(items)) {
            jitems.append(item.toJson());
        }
        return {{"doc_uuid", uuid},
                {"doc_user_id", user_id},
                {"doc_date", date},
                {"doc_status", status},
                {"doc_type", type},
                {"doc_store_in", store_in == 0 ? QJsonValue::Null : store_in},
                {"doc_store_out", store_out == 0 ? QJsonValue::Null : store_out},
                {"doc_sum", sum},
                {"doc_partner", partner == 0 ? QJsonValue::Null : partner},
                {"doc_create_user", create_user},
                {"doc_version", version},
                {"doc_data", data},
                {"payment_type_id", payment_type_id},
                {"cashbox_id", cashbox_id},
                {"currency_id", currency_id},
                {"paid_amount", paid_amount},
                {"items", jitems}};
    }
};

template<>
struct JsonParser<StoreUser>
{
    static StoreUser fromJson(const QJsonObject &jo)
    {
        StoreUser sid;
        sid.uuid = jo.value("f_id").toString();
        sid.adgt = jo.value("f_adg").toString();
        sid.item_id = jo.value("f_item_id").toInt();
        sid.item_name = jo.value("f_item_name").toString();
        sid.unit_name = jo.value("f_unit_name").toString();
        sid.expire_date = jo.value("f_expiry_date").toString();
        sid.qty = jo.value("f_qty").toDouble(str_table_amount(jo.value("f_qty").toString()));
        sid.price = jo.value("f_price").toDouble(str_table_amount(jo.value("f_price").toString()));
        sid.pack_item_id = jo.value("f_pack_item_id").toVariant().toInt();
        sid.pack_qty = jo.value("f_pack_qty").toVariant().toDouble();
        sid.pack_item_name = jo.value("f_pack_item_name").toString();
        sid.pack_unit_name = jo.value("f_pack_unit_name").toString();
        sid.pack_adgt = jo.value("f_pack_adg").toString();

        return sid;
    }

    static StoreUser *pointerFromJson(const QJsonObject &jo) { return new StoreUser(fromJson(jo)); }
};

template<>
struct JsonParser<StoreInputDocument>
{
    static StoreInputDocument fromJson(const QJsonObject &jo)
    {
        StoreInputDocument sid;
        sid.uuid = jo.value("f_id").toString();
        sid.user_id = jo.value("f_user_id").toString();
        sid.date = jo.value("f_doc_date").toString();
        sid.status = jo.value("f_status").toInt();
        sid.type = jo.value("f_doc_type").toInt();
        sid.store_in = jo.value("f_store_in").toInt();
        sid.store_in_name = jo.value("f_store_in_name").toString();
        sid.store_out = jo.value("f_store_out").toInt();
        sid.store_out_name = jo.value("f_store_out_name").toString();
        sid.sum = jo.value("f_sum").toDouble(str_table_amount(jo.value("f_sum").toString()));
        sid.version = jo.value("f_version").toInt();
        sid.partner = jo.value("f_partner").toInt();
        sid.cashbox_id = jo.value("f_cashbox_id").toInt();
        sid.payment_type_id = jo.value("f_payment_type_id").toInt();
        sid.payment_type_id_name = jo.value("f_payment_type_name").toString();
        sid.currency_id = jo.value("f_currency_id").toInt();
        sid.cashbox_name = jo.value("f_cashbox_name").toString();
        sid.currency_name = jo.value("f_currency_name").toString();
        if (jo.contains("paid_amount")) {
            sid.paid_amount = jo.value("paid_amount").toVariant().toDouble();
        }
        sid.parseData(jo);
        if (sid.cashbox_id <= 0) {
            sid.cashbox_id = sid.data.value("cashbox_id").toInt();
        }
        if (sid.payment_type_id <= 0) {
            sid.payment_type_id = sid.data.value("payment_type_id").toInt();
        }
        if (sid.currency_id <= 0) {
            sid.currency_id = sid.data.value("currency_id").toInt();
        }
        if (!jo.contains("paid_amount") && sid.data.contains("paid_amount")) {
            sid.paid_amount = sid.data.value("paid_amount").toVariant().toDouble();
        }
        if (sid.cashbox_name.isEmpty()) {
            sid.cashbox_name = sid.data.value("cashbox_name").toString();
        }
        if (sid.payment_type_id_name.isEmpty()) {
            sid.payment_type_id_name = sid.data.value("payment_type_name").toString();
        }
        if (sid.currency_name.isEmpty()) {
            sid.currency_name = sid.data.value("currency_name").toString();
        }
        QJsonArray ji = jo.value("items").toArray();
        for (int i = 0; i < ji.size(); i++) {
            StoreUser su = JsonParser<StoreUser>::fromJson(ji.at(i).toObject());
            sid.items.append(su);
        }
        return sid;
    }

    static StoreInputDocument *pointerFromJson(const QJsonObject &jo) { return new StoreInputDocument(fromJson(jo)); }
};
