#pragma once

#include <QJsonObject>
#include <QObject>
#include <QString>
#include <functional>

/** Payment type display names: custom name from the server (cash_payment_types.f_name), else translated default. */
namespace PaymentTypeNames
{
QString title(int paymentTypeId);

void setCustomName(int paymentTypeId, const QString &name);

/** When false, Waiter must not show or accept this payment type (default true until loaded). */
bool waiterEnabled(int paymentTypeId);

/** Cash drawer tender. Built-in cash is cash until the server list arrives. */
bool isCash(int paymentTypeId);

void setIsCash(int paymentTypeId, bool cash);

/** How this cashbox is sent to the fiscal machine: 1 cash, 2 card, 4 idram, 7 telcell, 9 prepaid, 0 skip. Cash flag forces cash. */
int fiscalTender(int paymentTypeId);

void setFiscalTender(int paymentTypeId, int tender);

/** Waiter button order. 0 means after every numbered cashbox. */
int queue(int paymentTypeId);

void setQueue(int paymentTypeId, int queue);

struct FiscalTenderSplit {
    double cash = 0;
    double card = 0;
    double idram = 0;
    double telcell = 0;
    double prepaid = 0;
    int paymentSystem = -1;
    bool forceInternalPos = false;
    double nonCash() const { return card + idram + telcell; }
};

/** Sum order tenders into fiscal buckets. Change is taken from cash first. */
FiscalTenderSplit fiscalTenderSplit(const QJsonObject &orderData, double change);

void setWaiterEnabled(int paymentTypeId, bool enabled);

/** Transfer types: when false, payment does not ask for a partner. Default true until loaded. */
bool partnerRequired(int paymentTypeId);

void setPartnerRequired(int paymentTypeId, bool required);

/** Fetch custom names / Waiter flags from the server; done() runs after they are applied. */
void load(const QString &sessionKey, QObject *context, std::function<void()> done = {});
}
