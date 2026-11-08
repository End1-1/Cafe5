#include "paymenttypenames.h"
#include "dict_payment_type.h"
#include "ninterface.h"
#include <QCoreApplication>
#include <QHash>
#include <QJsonArray>
#include <QJsonObject>
#include <QtGlobal>

namespace {

QHash<int, QString> &customNames()
{
    static QHash<int, QString> names;
    return names;
}

QHash<int, bool> &waiterFlags()
{
    static QHash<int, bool> flags;
    return flags;
}

QHash<int, bool> &partnerFlags()
{
    static QHash<int, bool> flags;
    return flags;
}

QHash<int, bool> &cashFlags()
{
    static QHash<int, bool> flags;
    return flags;
}

QHash<int, int> &fiscalTenderFlags()
{
    static QHash<int, int> flags;
    return flags;
}

QHash<int, int> &queueFlags()
{
    static QHash<int, int> flags;
    return flags;
}

} // namespace

namespace PaymentTypeNames
{

QString title(int paymentTypeId)
{
    const QString custom = customNames().value(paymentTypeId).trimmed();
    if (!custom.isEmpty()) {
        return custom;
    }
    const char *nm = payment_names.value(paymentTypeId);
    return nm ? QCoreApplication::translate("PaymentType", nm) : QString::number(paymentTypeId);
}

void setCustomName(int paymentTypeId, const QString &name)
{
    if (name.trimmed().isEmpty()) {
        customNames().remove(paymentTypeId);
    } else {
        customNames().insert(paymentTypeId, name.trimmed());
    }
}

bool waiterEnabled(int paymentTypeId)
{
    // Missing key → allowed (until server payload arrives / type not in editor list).
    return waiterFlags().value(paymentTypeId, true);
}

void setWaiterEnabled(int paymentTypeId, bool enabled)
{
    waiterFlags().insert(paymentTypeId, enabled);
}

bool isCash(int paymentTypeId)
{
    if (cashFlags().contains(paymentTypeId)) {
        return cashFlags().value(paymentTypeId);
    }
    return paymentTypeId == PAYMENT_TYPE_CASH;
}

void setIsCash(int paymentTypeId, bool cash)
{
    cashFlags().insert(paymentTypeId, cash);
}

int fiscalTender(int paymentTypeId)
{
    if (isCash(paymentTypeId)) {
        return PAYMENT_TYPE_CASH;
    }
    if (fiscalTenderFlags().contains(paymentTypeId)) {
        return fiscalTenderFlags().value(paymentTypeId);
    }
    switch (paymentTypeId) {
    case PAYMENT_TYPE_CASH:
    case PAYMENT_TYPE_CARD:
    case PAYMENT_TYPE_IDRAM:
    case PAYMENT_TYPE_TELCELL:
    case PAYMENT_TYPE_PREPAID:
        return paymentTypeId;
    default:
        return 0;
    }
}

void setFiscalTender(int paymentTypeId, int tender)
{
    fiscalTenderFlags().insert(paymentTypeId, tender);
}

int queue(int paymentTypeId)
{
    return qMax(0, queueFlags().value(paymentTypeId, 0));
}

void setQueue(int paymentTypeId, int queue)
{
    queueFlags().insert(paymentTypeId, qMax(0, queue));
}

FiscalTenderSplit fiscalTenderSplit(const QJsonObject &orderData, double change)
{
    double cash = 0;
    double card = 0;
    double idram = 0;
    double telcell = 0;
    double prepaid = 0;
    auto add = [&](int paymentTypeId, double amount) {
        if (amount <= 0.001) {
            return;
        }
        switch (fiscalTender(paymentTypeId)) {
        case PAYMENT_TYPE_CASH:
            cash += amount;
            break;
        case PAYMENT_TYPE_CARD:
            card += amount;
            break;
        case PAYMENT_TYPE_IDRAM:
            idram += amount;
            break;
        case PAYMENT_TYPE_TELCELL:
            telcell += amount;
            break;
        case PAYMENT_TYPE_PREPAID:
            prepaid += amount;
            break;
        default:
            break;
        }
    };
    for (int pt : payment_types) {
        add(pt, orderData.value(paymentAmountField(pt)).toDouble());
    }
    for (auto it = orderData.constBegin(); it != orderData.constEnd(); ++it) {
        if (!it.key().startsWith(QLatin1String("f_cb_"))) {
            continue;
        }
        bool ok = false;
        const int id = it.key().mid(5).toInt(&ok);
        if (ok && id > PAYMENT_TYPE_BANK3) {
            add(id, it.value().toDouble());
        }
    }
    if (change > 0.001) {
        auto take = [&change](double &bucket) {
            if (change <= 0.001) {
                return;
            }
            const double d = qMin(change, bucket);
            bucket -= d;
            change -= d;
        };
        take(cash);
        take(card);
        take(idram);
        take(telcell);
        take(prepaid);
    }

    FiscalTenderSplit split;
    split.cash = cash;
    split.card = card;
    split.idram = idram;
    split.telcell = telcell;
    split.prepaid = prepaid;
    if (card >= idram && card >= telcell && card > 0.001) {
        split.paymentSystem = 1;
    } else if (idram >= telcell && idram > 0.001) {
        split.paymentSystem = 13;
        split.forceInternalPos = true;
    } else if (telcell > 0.001) {
        split.paymentSystem = 10;
        split.forceInternalPos = true;
    }
    return split;
}

bool partnerRequired(int paymentTypeId)
{
    return partnerFlags().value(paymentTypeId, true);
}

void setPartnerRequired(int paymentTypeId, bool required)
{
    partnerFlags().insert(paymentTypeId, required);
}

void applyCashboxCatalog(const QJsonObject &jdoc)
{
    const QJsonArray rows = jdoc.value(QStringLiteral("rows")).toArray();
    for (const QJsonValue &v : rows) {
        const QJsonArray r = v.toArray();
        if (r.size() < 2) {
            continue;
        }
        setCustomName(r.at(0).toVariant().toInt(), r.at(1).toString());
    }
    const QJsonObject waiter = jdoc.value(QStringLiteral("waiter_by_id")).toObject();
    for (auto it = waiter.begin(); it != waiter.end(); ++it) {
        setWaiterEnabled(it.key().toInt(), it.value().toVariant().toInt() != 0);
    }
    const QJsonObject cash = jdoc.value(QStringLiteral("is_cash_by_id")).toObject();
    for (auto it = cash.begin(); it != cash.end(); ++it) {
        setIsCash(it.key().toInt(), it.value().toVariant().toInt() != 0);
    }
    const QJsonObject fiscal = jdoc.value(QStringLiteral("fiscal_tender_by_id")).toObject();
    for (auto it = fiscal.begin(); it != fiscal.end(); ++it) {
        setFiscalTender(it.key().toInt(), it.value().toVariant().toInt());
    }
    const QJsonObject queue = jdoc.value(QStringLiteral("queue_by_id")).toObject();
    for (auto it = queue.begin(); it != queue.end(); ++it) {
        setQueue(it.key().toInt(), it.value().toVariant().toInt());
    }
}

void load(const QString &sessionKey, QObject *context, std::function<void()> done)
{
    NInterface::query(QStringLiteral("/engine/v2/officen/editors/get-all"),
                      sessionKey,
                      context,
                      {{QStringLiteral("editor"), QStringLiteral("form_payment_types")}},
                      [sessionKey, context, done](const QJsonObject &jdoc) {
                          customNames().clear();
                          waiterFlags().clear();
                          partnerFlags().clear();
                          cashFlags().clear();
                          fiscalTenderFlags().clear();
                          queueFlags().clear();
                          const QJsonArray rows = jdoc.value(QStringLiteral("rows")).toArray();
                          for (const QJsonValue &v : rows) {
                              const QJsonArray r = v.toArray();
                              setCustomName(r.at(0).toVariant().toInt(), r.at(2).toString());
                          }
                          const QJsonObject flags = jdoc.value(QStringLiteral("waiter_by_id")).toObject();
                          for (auto it = flags.begin(); it != flags.end(); ++it) {
                              setWaiterEnabled(it.key().toInt(), it.value().toVariant().toInt() != 0);
                          }
                          const QJsonObject partners = jdoc.value(QStringLiteral("partner_required_by_id")).toObject();
                          for (auto it = partners.begin(); it != partners.end(); ++it) {
                              setPartnerRequired(it.key().toInt(), it.value().toVariant().toInt() != 0);
                          }
                          NInterface::query(QStringLiteral("/engine/v2/officen/editors/get-all"),
                                            sessionKey,
                                            context,
                                            {{QStringLiteral("editor"), QStringLiteral("form_cashboxes")}},
                                            [done](const QJsonObject &cashboxes) {
                                                applyCashboxCatalog(cashboxes);
                                                if (done) {
                                                    done();
                                                }
                                            },
                                            [done](const QJsonObject &) {
                                                if (done) {
                                                    done();
                                                }
                                                return true;
                                            },
                                            false);
                      },
                      [](const QJsonObject &) { return true; },
                      false);
}

} // namespace PaymentTypeNames
