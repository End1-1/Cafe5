#ifndef C5SALEDOC_H
#define C5SALEDOC_H

#include "c5widget.h"
#include <QJsonArray>
#include <QJsonObject>
#include <functional>

namespace Ui
{
class C5SaleDoc;
}

class C5LineEdit;
class QComboBox;

class C5SaleDoc : public C5Widget
{
    Q_OBJECT

public:
    enum Mode { ModeRetail = 1, ModeWholesale = 2 };

    explicit C5SaleDoc(C5User *user, int mode = ModeRetail, QWidget *parent = nullptr);

    ~C5SaleDoc();

    static C5SaleDoc *openDoc(C5User *user, const QString &id);

    void loadDoc(const QString &id);

    virtual QToolBar *toolBar() override;

    virtual bool confirmTabClose() override;

    virtual bool allowChangeDatabase() override;

    virtual void hotKey(const QString &key) override;

private:
    enum Columns {
        col_uuid = 0,
        col_goods,
        col_barcode,
        col_name,
        col_qty,
        col_unit,
        col_price,
        col_discount_percent,
        col_discount_amount,
        col_total,
        col_store,
        col_stock,
        col_adgt,
        col_serials,
        col_return_qty
    };

    Ui::C5SaleDoc *ui;

    int mMode;

    bool mInitDone = false;

    bool mEditable = true;

    bool mReturnable = false;

    bool mReturnMode = false;

    bool mModified = false;

    bool mLoading = false;

    QString mPendingDocId;

    QJsonArray mStores;

    QJsonArray mCashboxes;

    QJsonArray mCurrencies;

    QJsonObject mPartner;

    QJsonObject mFiscal;

    QJsonArray mPayments;

    QStringList mEmarks;

    QAction *mActionSave = nullptr;

    QAction *mActionCopy = nullptr;

    QAction *mActionRemove = nullptr;

    QAction *mActionFiscal = nullptr;

    QAction *mActionCancelFiscal = nullptr;

    QAction *mActionReturn = nullptr;

    QAction *mActionSaveReturn = nullptr;

    void initData();

    void clearDoc();

    void setPartner(const QJsonObject &p);

    QJsonObject mainCompany() const;

    void loadPartner(int id);

    void applyDoc(const QJsonObject &jo);

    void updateState();

    void requestGoods(const QJsonObject &params, std::function<void(const QJsonObject &)> callback);

    void appendGoodsFromInfo(const QJsonObject &goods, double qty);

    void applyCashboxCurrency();

    int addGoodsRow(const QJsonObject &g, double qty);

    void updateRowStock(int row);

    QComboBox *storeCombo(int row) const;

    double rowQty(int row) const;

    double rowPrice(int row) const;

    double rowDiscountPercent(int row) const;

    QStringList rowSerials(int row) const;

    void setRowSerials(int row, const QStringList &serials);

    void countRow(int row);

    void countTotals();

    double paymentAmount(int paymentType) const;

    void setPaymentAmount(int paymentType, double amount);

    double paidTotal() const;

    QString docId() const;

    bool requireSaved();

    QJsonObject makeSaveParams() const;

    void save(bool asCopy);

    void loadFiscalMachine(std::function<void()> callback);

    void printFiscalForDoc();

    void cancelFiscalForDoc();

    void exportToAs(int doctype);

    void sendToArmSoft(const QJsonObject &payload);

    QString buildPrintHtml() const;

private slots:
    void saveDoc();

    void newDoc();

    void copyDoc();

    void removeDoc();

    void printA4();

    void printFiscal();

    void cancelFiscal();

    void startReturn();

    void saveReturn();

    void exportToExcel();

    void exportToXml();

    void exportInvoiceAs();

    void exportRetailAs();

    void armSoftOptions();

    void findSerial();

    void goodsCellChanged();

    void on_btnCopyUUID_clicked();

    void on_btnNewPartner_clicked();

    void on_btnEditPartner_clicked();

    void on_btnAddGoods_clicked();

    void on_btnRemoveGoods_clicked();

    void on_btnEditGoods_clicked();

    void on_btnNewGoods_clicked();

    void on_btnSerials_clicked();

    void on_btnEmarks_clicked();

    void on_btnCalculator_clicked();

    void on_btnPayAll_clicked();

    void on_leBarcode_returnPressed();

    void on_cbSaleType_currentIndexChanged(int index);

    void on_chDelivery_toggled(bool checked);
};

#endif // C5SALEDOC_H
