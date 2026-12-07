#pragma once

#include <QHash>
#include <QStringList>
#include "c5jsonparser.h"
#include "struct_fiscal_machine.h"
#include "struct_parent.h"

struct WorkstationItem : public ParentItem {
    int id = 0;
    int type = 0;
    QString stationAccount;
    QString name;
    QString nameLower;
    /** d_print_aliases: station/alias name → Windows printer name */
    QHash<QString, QString> printAliases;

    virtual void validate() override
    {
        // Intentionally soft: missing keys mean misconfigured workstation (store/cashbox=0).
    }

    int cashboxId() const
    {
        return data.value("f_cashbox_id").toInt();
    }
    bool allowsPaymentType(int paymentTypeId) const
    {
        const QJsonArray types = data.value(QStringLiteral("f_payment_types")).toArray();
        if (types.isEmpty()) {
            return true;
        }
        for (const QJsonValue &v : types) {
            if (v.toInt() == paymentTypeId) {
                return true;
            }
        }
        return false;
    }
    int defaultHallId() const
    {
        return data.value("f_default_hall_id").toInt();
    }
    const QString defaultHallName() const { return data.value("f_default_hall_name").toString(); }
    int defaultTableId() const
    {
        int id = data.value("f_default_table_id").toInt();
        return id > 0 ? id : 1;
    }
    int defaultStoreId() const { return data.value("f_default_store_id").toInt(); }
    const QString defaultStoreName() const { return data.value("f_default_store_name").toString(); }
    const QString defaultPrinter() const
    {
        QString printerName = receiptPrinter();
        if(printerName.isEmpty()) {
            printerName = data.value(QStringLiteral("f_default_printer")).toString().trimmed();
        }
        return printerName;
    }
    /** Shop bill printer from RWorkstationConfigShop::leReceiptPrinter (exact Windows name). */
    QString receiptPrinter() const
    {
        return data.value(QStringLiteral("receipt_printer")).toString().trimmed();
    }
    /** Waiter precheck: Windows printer name or print-server URL (RWorkstationConfigWaiter::lePrecheckPrinter). */
    QString precheckPrinter() const
    {
        return data.value(QStringLiteral("precheck_printer")).toString().trimmed();
    }
    /** Waiter: print the precheck. Missing key means print (default on). */
    bool printPrecheckEnabled() const
    {
        return data.value(QStringLiteral("print_precheck")).toBool(true);
    }
    /** Waiter: print the paper receipt when the order is closed. Missing key means print. */
    bool printFinalReceiptEnabled() const
    {
        return data.value(QStringLiteral("print_final_receipt")).toBool(true);
    }
    /** Waiter reports / shift close: same printer as precheck, else default/receipt. */
    QString waiterReportPrinter() const
    {
        const QString precheck = precheckPrinter();
        if (!precheck.isEmpty() && !isPrintServerTarget(precheck)) {
            return precheck;
        }
        return defaultPrinter();
    }
    static bool isPrintServerTarget(const QString &target)
    {
        return target.startsWith(QStringLiteral("http://"), Qt::CaseInsensitive)
               || target.startsWith(QStringLiteral("https://"), Qt::CaseInsensitive);
    }
    bool hasReceiptPrinter() const { return !receiptPrinter().isEmpty(); }
    /** Non-empty print_server → print via HTTP. */
    bool usePrintServer() const
    {
        return !printServer().isEmpty();
    }
    /** Print if print_server and/or receipt_printer is set (both empty → no print). */
    bool isReceiptPrintingConfigured() const
    {
        return usePrintServer() || hasReceiptPrinter();
    }
    const QString scalePattern() const { return data.value("f_scale_pattern").toString(); }
    /** Common WS: folder for CAS/scale goods export (export.xml). */
    QString scaleDir() const
    {
        return data.value(QStringLiteral("f_scale_dir")).toString().trimmed();
    }
    const QString presentCardPattern() const
    {
        return data.value("f_present_card_pattern").toString();
    }
    const QString accumulateCardPatter() const
    {
        return data.value("f_accumulate_card_pattern").toString();
    }
    const QString discountCardPattern() const
    {
        return data.value("f_discount_card_pattern").toString();
    }
    const bool shopShowAll() const
    {
        if (!data.contains("f_showall")) {
            return true;
        }
        return data.value("f_showall").toBool();
    }
    const int fiscalMachineId() const { return data.value("f_fiscal_machine_id").toInt(); }
    const int quickDebtPartnerId() const { return data.value("f_quick_debt_partner_id").toInt(); }
    /** Common config: when true, reject sale if stock would go negative. Default false = allow minus. */
    bool dontAllowNegativeRemains() const
    {
        return data.value(QStringLiteral("dont_allow_negative_remains")).toBool(false);
    }
    /** Shop: ask which associate to assign the sale to before payment. Default false = current cashier. */
    bool assignSaleToAssociate() const
    {
        return data.value(QStringLiteral("assign_sale_to_associate")).toBool(false);
    }
    /** Waiter: write kitchen queue (o_goods_process) when customer notifications are enabled. */
    bool customerNotification() const
    {
        return data.value(QStringLiteral("customer_notification")).toBool(false);
    }
    /** Waiter: incompatible payment types may be combined. Fiscal print is then blocked. */
    bool allowMixAllPayments() const
    {
        return data.value(QStringLiteral("allow_mix_all_payments")).toBool(false);
    }
    /** Waiter: Guest info dialog may create/update c_partners by phone. Default on (legacy). */
    bool createGuestPartner() const
    {
        return data.value(QStringLiteral("create_guest_partner")).toBool(true);
    }
    /**
     * Waiter: when removing a printed dish, ask Mistake vs With store output.
     * Off → always Mistake (no store write-off). Missing key → ask (legacy).
     */
    bool askRemoveWithStoreOutput() const
    {
        return data.value(QStringLiteral("ask_remove_with_store_output")).toBool(true);
    }
    const QString printServer() const
    {
        QString url = data.value(QStringLiteral("print_server")).toString().trimmed();
        return url;
    }
    int printPaperWidthMm() const { return data.value(QStringLiteral("print_paper_width")).toInt(); }

    /** Resolve menu print station / alias to Windows printer. Unknown alias → name as-is. */
    QString resolvePrintAlias(const QString &stationOrAlias) const
    {
        const QString key = stationOrAlias.trimmed();
        if(key.isEmpty()) {
            return key;
        }
        QString mapped = printAliases.value(key).trimmed();
        if(mapped.isEmpty()) {
            for(auto it = printAliases.constBegin(); it != printAliases.constEnd(); ++it) {
                if(QString::compare(it.key(), key, Qt::CaseInsensitive) == 0) {
                    mapped = it.value().trimmed();
                    break;
                }
            }
        }
        return mapped.isEmpty() ? key : mapped;
    }
    /** Shop receipt / precheck left+right margins in mm (RWorkstationConfigShop::leReceiptPrinterLeftRightMargins). */
    int receiptMarginsMm() const
    {
        const QJsonValue v = data.value(QStringLiteral("f_precheck_margins"));
        int n = 0;
        if (v.isString()) {
            n = v.toString().trimmed().toInt();
        } else {
            n = v.toVariant().toInt();
        }
        return n > 0 ? n : 0;
    }

    bool isArcusConfigured() const
    {
        return arcusPort() > 0 && !arcusAddress().trimmed().isEmpty() && !arcusKey().trimmed().isEmpty();
    }

    int arcusPort() const { return data.value(QStringLiteral("arcus_port")).toInt(); }

    QString arcusAddress() const { return data.value(QStringLiteral("arcus_address")).toString(); }

    QString arcusKey() const { return data.value(QStringLiteral("arcus_key")).toString(); }

    bool newLook() const
    {
        const QJsonValue v = data.value(QStringLiteral("newlook"));
        if (v.isBool()) {
            return v.toBool();
        }
        if (v.isDouble()) {
            return v.toInt() != 0;
        }
        const QString s = v.toString().trimmed().toLower();
        return s == QLatin1String("1") || s == QLatin1String("true");
    }
};

template<>
struct JsonParser<WorkstationItem> {
    static WorkstationItem fromJson(const QJsonObject &jo)
    {
        WorkstationItem hi;
        hi.id = jo["f_id"].toInt();
        hi.type = jo["f_type"].toInt();
        hi.stationAccount = jo["f_station_account"].toString();
        hi.name = jo["f_name"].toString();
        hi.parseData(jo, "f_config");
        hi.validate();

        fiscalMachines.clear();
        const QJsonArray jfm = jo.value("fiscal").toArray();
        for (int i = 0; i < jfm.size(); i++) {
            const QJsonObject &jf = jfm.at(i).toObject();
            fiscalMachines.append(JsonParser<FiscalMachine>::fromJson(jf));
        }

        hi.printAliases.clear();
        const QJsonArray jta = jo.value(QStringLiteral("printaliases")).toArray();
        for(int i = 0; i < jta.size(); i++) {
            const QJsonObject a = jta.at(i).toObject();
            const QString alias = a.value(QStringLiteral("f_alias")).toString().trimmed();
            const QString printer = a.value(QStringLiteral("f_printer")).toString().trimmed();
            if(!alias.isEmpty() && !printer.isEmpty()) {
                hi.printAliases.insert(alias, printer);
            }
        }
        return hi;
    }
};

extern WorkstationItem mWorkStation;
