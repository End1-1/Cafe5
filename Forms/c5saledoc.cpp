#include "c5saledoc.h"
#include <QApplication>
#include <QClipboard>
#include <QComboBox>
#include <QDomDocument>
#include <QDoubleValidator>
#include <QFile>
#include <QFileDialog>
#include <QInputDialog>
#include <QJsonDocument>
#include <QMap>
#include <QPageSize>
#include <QPointer>
#include <QSet>
#include <QPrintPreviewDialog>
#include <QPrinter>
#include <QRegularExpression>
#include <QTextDocument>
#include <QTextStream>
#include <QUuid>
#include <cmath>
#include <xlsxdocument.h>
#include "appwebsocket.h"
#include "armsoftexportoptions.h"
#include "c5codenameselector.h"
#include "c5codenameselectorfunctions.h"
#include "c5config.h"
#include "c5database.h"
#include "c5editor.h"
#include "c5htmlprint.h"
#include "c5mainwindow.h"
#include "c5message.h"
#include "c5user.h"
#include "c5utils.h"
#include "calculator.h"
#include "ce5goods.h"
#include "ce5partner.h"
#include "dict_workstation.h"
#include "dlglist2.h"
#include "format_date.h"
#include "mainwindow.h"
#include "ninterface.h"
#include "printtaxn.h"
#include "store_barcode.h"
#include "struct_fiscal_machine.h"
#include "struct_workstationitem.h"
#include "ui_c5saledoc.h"

namespace
{
constexpr int kSaleReturn = 4;
constexpr int kPaymentCash = 1;
constexpr int kPaymentCard = 2;
constexpr int kPaymentBank = 3;
constexpr int kPaymentIdram = 4;
constexpr int kPaymentTelcell = 7;
constexpr int kPaymentDebt = 8;
constexpr int kPaymentPrepaid = 9;

constexpr int roleTaxDept = Qt::UserRole;
constexpr int roleService = Qt::UserRole + 1;
constexpr int roleWholeNumber = Qt::UserRole + 2;
constexpr int roleFiscalRow = Qt::UserRole + 3;
constexpr int roleQtyAvailable = Qt::UserRole + 4;
constexpr int roleSerials = Qt::UserRole + 5;

const QString kRoute = QStringLiteral("/engine/v2/officen/sale-doc/");

double round2(double v)
{
    return std::round(v * 100.0) / 100.0;
}

QString nameById(const QJsonArray &arr, int id)
{
    for (const QJsonValue &v : arr) {
        const QJsonObject o = v.toObject();
        if (o.value("f_id").toInt() == id) {
            return o.value("f_name").toString();
        }
    }
    return {};
}
}

C5SaleDoc::C5SaleDoc(C5User *user, int mode, QWidget *parent)
    : C5Widget(parent)
    , ui(new Ui::C5SaleDoc)
    , mMode(mode == ModeWholesale ? ModeWholesale : ModeRetail)
{
    ui->setupUi(this);
    mUser = user;
    fIcon = QIcon(mMode == ModeWholesale ? ":/whosale.png" : ":/trading.png");
    fLabel = mMode == ModeWholesale ? tr("Wholesale") : tr("Retail sale");
    mLoading = true;
    ui->cbSaleType->addItem(tr("Retail"), ModeRetail);
    ui->cbSaleType->addItem(tr("Wholesale"), ModeWholesale);
    ui->cbSaleType->setCurrentIndex(ui->cbSaleType->findData(mMode));
    mLoading = false;
    ui->tblGoods->setColumnWidths(ui->tblGoods->columnCount(), 0, 70, 120, 300, 80, 60, 90, 80, 90, 100, 150, 80, 80, 180, 90);
    ui->tblGoods->setColumnHidden(col_uuid, true);
    ui->tblGoods->setColumnHidden(col_return_qty, true);
    ui->tblPayments->setColumnWidths(ui->tblPayments->columnCount(), 0, 180, 140);
    ui->tblPayments->setColumnHidden(0, true);
    ui->wCashbox->hide();
    ui->wPartner->selectorCallback = [this](C5CodeNameSelector *s) {
        partnerItemSelector(s);
        if (s->value() != mPartner.value("f_id").toInt()) {
            loadPartner(s->value());
        }
    };
    ui->wSeller->selectorCallback = employeeItemSelector;
    ui->wDeliveryMan->selectorCallback = employeeItemSelector;
    ui->wHall->selectorCallback = [this](C5CodeNameSelector *s) {
        const int prev = s->value();
        hallItemSelector(s);
        if (!mLoading && s->value() != prev) {
            mModified = true;
        }
    };
    ui->wCashbox->selectorCallback = [this](C5CodeNameSelector *s) {
        const int prev = s->value();
        cashboxItemSelector(s);
        if (!mLoading && s->value() != prev) {
            mModified = true;
            applyCashboxCurrency();
        }
    };
    ui->wStorage->selectorCallback = [this](C5CodeNameSelector *s) {
        const int prev = s->value();
        storeItemSelector(s);
        if (!mLoading && s->value() != prev) {
            mModified = true;
        }
    };
    ui->wCurrency->selectorCallback = [this](C5CodeNameSelector *s) {
        const int prev = s->value();
        currencyItemSelector(s);
        if (!mLoading && s->value() != prev) {
            mModified = true;
        }
    };
    ui->deDate->setDate(QDate::currentDate());
    ui->deDelivery->setDate(QDate::currentDate());
    ui->wSeller->setCodeAndName(mUser ? mUser->id() : 0, mUser ? mUser->fullName() : QString());
    mLoading = true;
    on_chDelivery_toggled(false);
    mLoading = false;
    connect(ui->tblGoods, &QTableWidget::cellDoubleClicked, this, [this](int row, int column) {
        if (column == col_serials && row > -1) {
            ui->tblGoods->setCurrentCell(row, column);
            on_btnSerials_clicked();
        }
    });
    connect(ui->leComment, &QLineEdit::textEdited, this, [this]() { mModified = true; });
    connect(ui->leDeliveryAddress, &QLineEdit::textEdited, this, [this]() { mModified = true; });
    initData();
}

C5SaleDoc::~C5SaleDoc()
{
    delete ui;
}

C5SaleDoc *C5SaleDoc::openDoc(C5User *user, const QString &id)
{
    auto *doc = new C5SaleDoc(user);
    __mainWindow->addWidget(doc);
    doc->loadDoc(id);
    return doc;
}

QToolBar *C5SaleDoc::toolBar()
{
    if (!fToolBar) {
        fToolBar = createStandartToolbar(QList<ToolBarButtons>());
        mActionSave = fToolBar->addAction(QIcon(":/save.png"), tr("Save"), this, SLOT(saveDoc()));
        fToolBar->addAction(QIcon(":/new.png"), tr("New"), this, SLOT(newDoc()));
        mActionCopy = fToolBar->addAction(QIcon(":/copy.png"), tr("Copy"), this, SLOT(copyDoc()));
        mActionRemove = fToolBar->addAction(QIcon(":/delete.png"), tr("Remove"), this, SLOT(removeDoc()));
        fToolBar->addSeparator();
        fToolBar->addAction(QIcon(":/print.png"), tr("Print"), this, SLOT(printA4()));
        mActionFiscal = fToolBar->addAction(QIcon(":/fiscal.png"), tr("Fiscal"), this, SLOT(printFiscal()));
        mActionCancelFiscal = fToolBar->addAction(QIcon(":/fiscal.png"), tr("Cancel fiscal"), this, SLOT(cancelFiscal()));
        mActionReturn = fToolBar->addAction(QIcon(":/trading.png"), tr("Return"), this, SLOT(startReturn()));
        mActionSaveReturn = fToolBar->addAction(QIcon(":/save.png"), tr("Save return"), this, SLOT(saveReturn()));
        fToolBar->addSeparator();
        fToolBar->addAction(QIcon(":/excel.png"), tr("Export to Excel"), this, SLOT(exportToExcel()));
        fToolBar->addAction(QIcon(":/xml.png"), tr("Export to XML"), this, SLOT(exportToXml()));
        fToolBar->addAction(QIcon(":/AS.png"), tr("Export to AS\r\ninvoice"), this, SLOT(exportInvoiceAs()));
        fToolBar->addAction(QIcon(":/AS.png"), tr("Export to AS\r\nretail"), this, SLOT(exportRetailAs()));
        fToolBar->addAction(QIcon(":/configure.png"), tr("AS accounts"), this, SLOT(armSoftOptions()));
        fToolBar->addSeparator();
        fToolBar->addAction(QIcon(":/search.png"), tr("Find serial"), this, SLOT(findSerial()));
        updateState();
    }

    return fToolBar;
}

bool C5SaleDoc::confirmTabClose()
{
    if (!mModified || !mEditable) {
        return true;
    }

    return C5Message::question(tr("Document has unsaved changes. Close anyway?")) == QDialog::Accepted;
}

bool C5SaleDoc::allowChangeDatabase()
{
    return false;
}

void C5SaleDoc::hotKey(const QString &key)
{
    if (key.toLower() == "ctrl+b") {
        ui->tw->setCurrentWidget(ui->pageGoods);
        ui->leBarcode->setFocus();
        ui->leBarcode->selectAll();
    } else {
        C5Widget::hotKey(key);
    }
}

void C5SaleDoc::initData()
{
    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "init", mUser->mSessionKey, this, {}, [self](const QJsonObject &jo) {
        if (!self) {
            return;
        }
        self->mLoading = true;
        self->mStores = jo.value("stores").toArray();
        self->mCashboxes = jo.value("cashboxes").toArray();
        self->mCurrencies = jo.value("currencies").toArray();
        self->mPayments = jo.value("payment_types").toArray();

        auto restore = [](C5CodeNameSelector *w, const QString &idKey, const QString &nameKey, const QJsonArray &names) {
            const int id = __c5config.getRegValue(idKey, 0).toInt();
            if (id <= 0) {
                return;
            }
            QString name = __c5config.getRegValue(nameKey, QString()).toString();
            if (name.isEmpty()) {
                name = nameById(names, id);
            }
            w->setCodeAndName(id, name);
        };
        restore(self->ui->wHall, "saledoc_hall", "saledoc_hall_name", jo.value("halls").toArray());
        restore(self->ui->wCashbox, "saledoc_cashbox", "saledoc_cashbox_name", self->mCashboxes);
        restore(self->ui->wStorage, "saledoc_store", "saledoc_store_name", self->mStores);
        restore(self->ui->wCurrency, "saledoc_currency", "saledoc_currency_name", self->mCurrencies);

        self->ui->tblPayments->setRowCount(0);
        const QSet<int> shown{kPaymentCash, kPaymentCard, kPaymentBank};
        for (const QJsonValue &v : std::as_const(self->mPayments)) {
            const QJsonObject p = v.toObject();
            if (!shown.contains(p.value("f_id").toInt())) {
                continue;
            }
            const int row = self->ui->tblPayments->addEmptyRow();
            self->ui->tblPayments->setInteger(row, 0, p.value("f_id").toInt());
            self->ui->tblPayments->setString(row, 1, p.value("f_name").toString());
            C5LineEdit *le = self->ui->tblPayments->createLineEdit(row, 2);
            le->setValidator(new QDoubleValidator(0, 999999999, 2, le));
            connect(le, &QLineEdit::textEdited, self.data(), [self]() {
                self->mModified = true;
                self->countTotals();
            });
        }

        self->mInitDone = true;
        self->mLoading = false;
        self->countTotals();
        self->updateState();

        if (!self->mPendingDocId.isEmpty()) {
            const QString id = self->mPendingDocId;
            self->mPendingDocId.clear();
            self->loadDoc(id);
        }
    });
}

void C5SaleDoc::loadDoc(const QString &id)
{
    if (!mInitDone) {
        mPendingDocId = id;
        return;
    }

    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "get", mUser->mSessionKey, this, {{"id", id}}, [self](const QJsonObject &jo) {
        if (self) {
            self->applyDoc(jo);
        }
    });
}

void C5SaleDoc::clearDoc()
{
    mLoading = true;
    ui->leUuid->clear();
    ui->leDocNumber->clear();
    ui->leFiscal->clear();
    ui->leComment->clear();
    ui->leDeliveryAddress->clear();
    ui->deDate->setDate(QDate::currentDate());
    ui->deDelivery->setDate(QDate::currentDate());
    ui->chDelivery->setChecked(false);
    ui->wDeliveryMan->setCodeAndName(0, "");
    ui->wSeller->setCodeAndName(mUser->id(), mUser->fullName());
    ui->tblGoods->setRowCount(0);
    for (int i = 0; i < ui->tblPayments->rowCount(); i++) {
        ui->tblPayments->lineEdit(i, 2)->clear();
    }
    ui->cbSaleType->setCurrentIndex(ui->cbSaleType->findData(mMode));
    setPartner(QJsonObject());
    mEmarks.clear();
    mFiscal = QJsonObject();
    mEditable = true;
    mReturnable = false;
    mReturnMode = false;
    mModified = false;
    ui->tblGoods->setColumnHidden(col_return_qty, true);
    ui->lbMode->clear();
    mLoading = false;
    countTotals();
    updateState();
}

QJsonObject C5SaleDoc::mainCompany() const
{
    auto read = [](const QString &sql) {
        C5Database db;
        db[":f_name"] = QStringLiteral("main");
        db.exec(sql);
        if (!db.nextRow()) {
            return QJsonObject();
        }
        return QJsonDocument::fromJson(db.getString("f_config").toUtf8()).object();
    };
    QJsonObject cfg = read(
        "select j.f_config from s_settings_names n "
        "left join sys_json_config j on j.f_id=n.f_id "
        "where lower(trim(n.f_name))=:f_name limit 1");
    const auto field = [](const QJsonObject &o, const char *key) {
        return o.value(QLatin1String(key)).toString().trimmed();
    };
    if (field(cfg, "companyname").isEmpty() && field(cfg, "companytin").isEmpty()) {
        const QJsonObject byName = read(
            "select f_config from sys_json_config "
            "where lower(trim(f_name))=:f_name "
            "order by (f_config is not null and trim(f_config) not in ('', '{}')) desc, f_id "
            "limit 1");
        if (!byName.isEmpty()) {
            cfg = byName;
        }
    }
    return cfg;
}

void C5SaleDoc::setPartner(const QJsonObject &p)
{
    mPartner = p;
    QStringList name;
    if (!p.value("f_taxname").toString().isEmpty()) {
        name.append(p.value("f_taxname").toString());
    }
    if (!p.value("f_contact").toString().isEmpty()) {
        name.append(p.value("f_contact").toString());
    }
    if (!p.value("f_phone").toString().isEmpty()) {
        name.append(p.value("f_phone").toString());
    }
    ui->wPartner->setCodeAndName(p.value("f_id").toInt(), name.join(", "));
    ui->leTaxpayerId->setText(p.value("f_taxcode").toString());
    ui->lePartnerDebt->setText(p.isEmpty() ? QString() : float_str(p.value("f_debt").toDouble(), 2));

    if (!mLoading && !p.isEmpty() && ui->chDelivery->isChecked() && ui->leDeliveryAddress->text().isEmpty()) {
        ui->leDeliveryAddress->setText(p.value("f_address").toString());
    }
}

void C5SaleDoc::loadPartner(int id)
{
    if (id <= 0) {
        setPartner(QJsonObject());
        return;
    }

    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "partner", mUser->mSessionKey, this, {{"id", id}}, [self](const QJsonObject &jo) {
        if (!self) {
            return;
        }
        self->mModified = true;
        self->setPartner(jo.value("partner").toObject());
        const double discount = self->mPartner.value("f_permanent_discount").toDouble();
        if (discount > 0.001 && self->mEditable) {
            for (int i = 0; i < self->ui->tblGoods->rowCount(); i++) {
                if (self->rowDiscountPercent(i) < 0.001) {
                    self->ui->tblGoods->lineEdit(i, col_discount_percent)->setDouble(discount);
                }
            }
        }
        self->countTotals();
    });
}

void C5SaleDoc::applyDoc(const QJsonObject &jo)
{
    mLoading = true;
    const QJsonObject h = jo.value("header").toObject();
    ui->tblGoods->setRowCount(0);
    ui->leUuid->setText(h.value("f_id").toString());
    ui->leDocNumber->setText(h.value("f_number").toString());
    ui->deDate->setDate(QDate::fromString(h.value("f_date").toString(), FORMAT_DATE_TO_STR_MYSQL));
    const int saleType = h.value("f_saletype").toInt();
    if (saleType == kSaleReturn) {
        ui->lbMode->setText(tr("Return document"));
    } else {
        ui->lbMode->clear();
        const int idx = ui->cbSaleType->findData(saleType);
        if (idx > -1) {
            ui->cbSaleType->setCurrentIndex(idx);
        }
    }
    ui->wHall->setCodeAndName(h.value("f_hall").toInt(), h.value("f_hall_name").toString());
    ui->wCashbox->setCodeAndName(h.value("f_cashbox_id").toInt(), h.value("f_cashbox_name").toString());
    ui->wCurrency->setCodeAndName(h.value("f_currency_id").toInt(),
                                 h.value("f_currency_name").toString().isEmpty()
                                     ? nameById(mCurrencies, h.value("f_currency_id").toInt())
                                     : h.value("f_currency_name").toString());
    if (h.value("f_store").toInt() > 0) {
        const QString storeName = h.value("f_store_name").toString().isEmpty()
                                      ? nameById(mStores, h.value("f_store").toInt())
                                      : h.value("f_store_name").toString();
        ui->wStorage->setCodeAndName(h.value("f_store").toInt(), storeName);
    }
    ui->wSeller->setCodeAndName(h.value("f_staff").toInt(), h.value("f_staff_name").toString());
    ui->leComment->setText(h.value("f_comment").toString());

    const QString deliveryDate = h.value("f_delivery_date").toString();
    const bool hasDelivery = !deliveryDate.isEmpty() || !h.value("f_delivery_address").toString().isEmpty()
                             || h.value("f_delivery_man").toInt() > 0;
    ui->chDelivery->setChecked(hasDelivery);
    on_chDelivery_toggled(hasDelivery);
    ui->deDelivery->setDate(deliveryDate.isEmpty() ? QDate::currentDate()
                                                   : QDate::fromString(deliveryDate, FORMAT_DATE_TO_STR_MYSQL));
    ui->leDeliveryAddress->setText(h.value("f_delivery_address").toString());
    ui->wDeliveryMan->setCodeAndName(h.value("f_delivery_man").toInt(), h.value("f_delivery_man_name").toString());

    setPartner(jo.value("partner").toObject());

    QMap<int, double> amounts;
    for (const QJsonValue &v : jo.value("payments").toArray()) {
        const QJsonObject p = v.toObject();
        amounts[p.value("f_id").toInt()] = p.value("f_amount").toDouble();
    }
    for (int i = 0; i < ui->tblPayments->rowCount(); i++) {
        const double a = amounts.value(ui->tblPayments->getInteger(i, 0));
        ui->tblPayments->lineEdit(i, 2)->setText(a > 0.001 ? float_str(a, 2) : QString());
    }

    for (const QJsonValue &v : jo.value("goods").toArray()) {
        const QJsonObject g = v.toObject();
        QJsonObject row{{"row_id", g.value("f_id").toString()},
                        {"goods", g.value("f_goods").toInt()},
                        {"name", g.value("f_name").toString()},
                        {"barcode", g.value("f_scancode").toString()},
                        {"unit", g.value("f_unit_name").toString()},
                        {"price", g.value("f_price").toDouble()},
                        {"discount", g.value("f_discount").toDouble()},
                        {"store", g.value("f_store").toInt()},
                        {"adgt", g.value("f_adgt").toString()},
                        {"taxdept", g.value("f_taxdept").toInt()},
                        {"service", g.value("f_service").toInt()},
                        {"wholenumber", g.value("f_wholenumber").toInt()},
                        {"fiscal_row", g.value("f_fiscal_row").toInt()},
                        {"qty_available", g.value("f_qty_available").toDouble()},
                        {"serials", g.value("f_serials").toArray()}};
        addGoodsRow(row, g.value("f_qty").toDouble());
    }

    mEmarks.clear();
    for (const QJsonValue &v : jo.value("emarks").toArray()) {
        mEmarks.append(v.toString());
    }

    mFiscal = jo.value("fiscal").toObject();
    const int rseq = mFiscal.value("rseq").toInt();
    ui->leFiscal->setText(rseq > 0 ? QString::number(rseq) : QString());
    mEditable = jo.value("editable").toBool();
    mReturnable = jo.value("returnable").toBool();
    mReturnMode = false;
    ui->tblGoods->setColumnHidden(col_return_qty, true);
    mLoading = false;
    mModified = false;
    countTotals();
    updateState();
}

void C5SaleDoc::updateState()
{
    const bool saved = !ui->leUuid->text().isEmpty();
    const bool editable = mEditable && !mReturnMode;
    ui->wtoolbar->setEnabled(editable);
    ui->paymentFrame->setEnabled(editable);
    for (QWidget *w : QList<QWidget *>{ui->deDate, ui->cbSaleType, ui->wHall, ui->wCashbox, ui->wStorage,
                                       ui->wCurrency, ui->wPartnerBox, ui->wSeller, ui->leComment, ui->chDelivery}) {
        w->setEnabled(editable || (mReturnMode && (w == ui->wCashbox || w == ui->wStorage)));
    }
    const bool delivery = editable && ui->chDelivery->isChecked();
    ui->deDelivery->setEnabled(delivery);
    ui->wDeliveryMan->setEnabled(delivery);
    ui->leDeliveryAddress->setEnabled(delivery);

    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        for (int c : {col_qty, col_price, col_discount_percent}) {
            if (auto *le = ui->tblGoods->lineEdit(i, c)) {
                le->setReadOnly(!editable);
            }
        }
        if (QComboBox *cb = storeCombo(i)) {
            cb->setEnabled(editable);
        }
    }

    const bool hasFiscal = mFiscal.value("rseq").toInt() > 0;
    if (mActionSave) {
        mActionSave->setEnabled(editable);
        mActionCopy->setEnabled(saved && !mReturnMode);
        mActionRemove->setEnabled(saved && mEditable && !mReturnMode);
        mActionFiscal->setEnabled(saved && !hasFiscal && !mReturnMode);
        mActionCancelFiscal->setEnabled(saved && hasFiscal && mEditable);
        mActionReturn->setEnabled(saved && mReturnable && !mReturnMode);
        mActionSaveReturn->setVisible(mReturnMode);
    }
}

void C5SaleDoc::requestGoods(const QJsonObject &params, std::function<void(const QJsonObject &)> callback)
{
    QJsonObject p = params;
    p["sale_type"] = ui->cbSaleType->currentData().toInt();
    p["currency_id"] = ui->wCurrency->value();
    p["partner"] = mPartner.value("f_id").toInt();
    if (!p.contains("store")) {
        p["store"] = ui->wStorage->value();
    }
    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "goods-info", mUser->mSessionKey, this, p, [self, callback](const QJsonObject &jo) {
        if (self) {
            callback(jo.value("goods").toObject());
        }
    });
}

int C5SaleDoc::addGoodsRow(const QJsonObject &g, double qty)
{
    const bool wasLoading = mLoading;
    mLoading = true;
    const int row = ui->tblGoods->addEmptyRow();
    ui->tblGoods->setString(row, col_uuid, g.value("row_id").toString());
    QTableWidgetItem *meta = ui->tblGoods->item(row, col_uuid);
    meta->setData(roleTaxDept, g.value("taxdept").toInt());
    meta->setData(roleService, g.value("service").toInt());
    meta->setData(roleWholeNumber, g.value("wholenumber").toInt());
    meta->setData(roleFiscalRow, g.value("fiscal_row").toInt(row));
    meta->setData(roleQtyAvailable, g.value("qty_available").toDouble(qty));
    ui->tblGoods->setInteger(row, col_goods, g.value("goods").toInt());
    ui->tblGoods->setString(row, col_barcode, g.value("barcode").toString());
    ui->tblGoods->setString(row, col_name, g.value("name").toString());
    ui->tblGoods->setString(row, col_unit, g.value("unit").toString());
    ui->tblGoods->setString(row, col_adgt, g.value("adgt").toString());

    C5LineEdit *leQty = ui->tblGoods->createLineEdit(row, col_qty);
    leQty->setValidator(new QDoubleValidator(0, 999999999, 3, leQty));
    leQty->setDouble(qty);
    C5LineEdit *lePrice = ui->tblGoods->createLineEdit(row, col_price);
    lePrice->setValidator(new QDoubleValidator(0, 999999999, 2, lePrice));
    lePrice->setDouble(g.value("price").toDouble());
    C5LineEdit *leDiscount = ui->tblGoods->createLineEdit(row, col_discount_percent);
    leDiscount->setValidator(new QDoubleValidator(0, 100, 3, leDiscount));
    double discount = g.value("discount").toDouble();
    if (!g.contains("row_id") || g.value("row_id").toString().isEmpty()) {
        discount = mPartner.value("f_permanent_discount").toDouble();
    }
    if (discount > 0.0001) {
        leDiscount->setDouble(discount);
    }
    for (C5LineEdit *le : {leQty, lePrice, leDiscount}) {
        connect(le, &QLineEdit::textEdited, this, &C5SaleDoc::goodsCellChanged);
    }

    auto *cb = new QComboBox(ui->tblGoods);
    cb->setFrame(false);
    for (const QJsonValue &v : std::as_const(mStores)) {
        const QJsonObject s = v.toObject();
        cb->addItem(s.value("f_name").toString(), s.value("f_id").toInt());
    }
    int store = g.value("store").toInt();
    if (store <= 0) {
        store = ui->wStorage->value();
    }
    cb->setCurrentIndex(cb->findData(store));
    ui->tblGoods->setCellWidget(row, col_store, cb);
    connect(cb, &QComboBox::currentIndexChanged, this, [this, cb]() {
        int r = -1, c = col_store;
        if (!mLoading && ui->tblGoods->findWidget(cb, r, c)) {
            mModified = true;
            updateRowStock(r);
        }
    });
    if (g.contains("stock")) {
        ui->tblGoods->setDouble(row, col_stock, g.value("stock").toDouble());
    }

    QStringList serials;
    for (const QJsonValue &v : g.value("serials").toArray()) {
        serials.append(v.toString());
    }
    setRowSerials(row, serials);
    countRow(row);
    mLoading = wasLoading;
    return row;
}

void C5SaleDoc::updateRowStock(int row)
{
    QComboBox *cb = storeCombo(row);
    if (!cb || ui->tblGoods->getInteger(row, col_goods) == 0) {
        return;
    }
    const int goods = ui->tblGoods->getInteger(row, col_goods);
    const int store = cb->currentData().toInt();
    QPointer<C5SaleDoc> self(this);
    requestGoods({{"id", goods}, {"store", store}}, [self, goods, store](const QJsonObject &g) {
        if (!self) {
            return;
        }
        for (int i = 0; i < self->ui->tblGoods->rowCount(); i++) {
            QComboBox *c = self->storeCombo(i);
            if (self->ui->tblGoods->getInteger(i, col_goods) == goods && c && c->currentData().toInt() == store) {
                self->ui->tblGoods->setDouble(i, col_stock, g.value("f_stock").toDouble());
            }
        }
    });
}

QComboBox *C5SaleDoc::storeCombo(int row) const
{
    return qobject_cast<QComboBox *>(ui->tblGoods->cellWidget(row, col_store));
}

double C5SaleDoc::rowQty(int row) const
{
    return ui->tblGoods->lineEdit(row, col_qty)->getDouble();
}

double C5SaleDoc::rowPrice(int row) const
{
    return ui->tblGoods->lineEdit(row, col_price)->getDouble();
}

double C5SaleDoc::rowDiscountPercent(int row) const
{
    return ui->tblGoods->lineEdit(row, col_discount_percent)->getDouble();
}

QStringList C5SaleDoc::rowSerials(int row) const
{
    return ui->tblGoods->item(row, col_uuid)->data(roleSerials).toStringList();
}

void C5SaleDoc::setRowSerials(int row, const QStringList &serials)
{
    ui->tblGoods->item(row, col_uuid)->setData(roleSerials, serials);
    ui->tblGoods->setString(row, col_serials, serials.join(", "));
}

void C5SaleDoc::countRow(int row)
{
    const double gross = round2(rowQty(row) * rowPrice(row));
    const double discount = round2(gross * rowDiscountPercent(row) / 100.0);
    ui->tblGoods->setDouble(row, col_discount_amount, discount);
    ui->tblGoods->setDouble(row, col_total, round2(gross - discount));
}

void C5SaleDoc::countTotals()
{
    double qty = 0, discount = 0, total = 0;
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        countRow(i);
        qty += rowQty(i);
        discount += ui->tblGoods->getDouble(i, col_discount_amount);
        total += ui->tblGoods->getDouble(i, col_total);
    }
    total = round2(total);
    ui->leTotalQty->setText(float_str(qty, 3));
    ui->leDiscount->setText(float_str(discount, 2));
    ui->leGrandTotal->setText(float_str(total, 2));
    const double paid = paidTotal();
    ui->lePaid->setText(float_str(paid, 2));
    ui->leRemain->setText(float_str(round2(total - paid), 2));
}

double C5SaleDoc::paymentAmount(int paymentType) const
{
    for (int i = 0; i < ui->tblPayments->rowCount(); i++) {
        if (ui->tblPayments->getInteger(i, 0) == paymentType) {
            return round2(ui->tblPayments->lineEdit(i, 2)->getDouble());
        }
    }
    return 0;
}

void C5SaleDoc::setPaymentAmount(int paymentType, double amount)
{
    for (int i = 0; i < ui->tblPayments->rowCount(); i++) {
        if (ui->tblPayments->getInteger(i, 0) == paymentType) {
            ui->tblPayments->lineEdit(i, 2)->setText(amount > 0.001 ? float_str(amount, 2) : QString());
        }
    }
}

double C5SaleDoc::paidTotal() const
{
    double paid = 0;
    for (int i = 0; i < ui->tblPayments->rowCount(); i++) {
        paid += round2(ui->tblPayments->lineEdit(i, 2)->getDouble());
    }
    return round2(paid);
}

QString C5SaleDoc::docId() const
{
    return ui->leUuid->text();
}

bool C5SaleDoc::requireSaved()
{
    if (docId().isEmpty() || (mModified && mEditable)) {
        C5Message::error(tr("Save the document first"));
        return false;
    }
    return true;
}

QJsonObject C5SaleDoc::makeSaveParams() const
{
    QJsonArray items;
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        QJsonArray serials;
        for (const QString &s : rowSerials(i)) {
            serials.append(s);
        }
        QComboBox *cb = storeCombo(i);
        items.append(QJsonObject{{"goods", ui->tblGoods->getInteger(i, col_goods)},
                                 {"qty", rowQty(i)},
                                 {"price", rowPrice(i)},
                                 {"discount", rowDiscountPercent(i)},
                                 {"store", cb ? cb->currentData().toInt() : 0},
                                 {"serials", serials}});
    }
    QJsonArray payments;
    for (int i = 0; i < ui->tblPayments->rowCount(); i++) {
        const double a = round2(ui->tblPayments->lineEdit(i, 2)->getDouble());
        if (a > 0.001) {
            payments.append(QJsonObject{{"id", ui->tblPayments->getInteger(i, 0)}, {"amount", a}});
        }
    }
    QJsonArray emarks;
    for (const QString &e : mEmarks) {
        emarks.append(e);
    }
    QJsonObject p{{"id", docId()},
                  {"sale_type", ui->cbSaleType->currentData().toInt()},
                  {"hall", ui->wHall->value()},
                  {"cashbox_id", ui->wCashbox->value()},
                  {"currency_id", ui->wCurrency->value()},
                  {"partner", mPartner.value("f_id").toInt()},
                  {"staff", ui->wSeller->value()},
                  {"store", ui->wStorage->value()},
                  {"comment", ui->leComment->text().trimmed()},
                  {"date", ui->deDate->date().toString(FORMAT_DATE_TO_STR_MYSQL)},
                  {"items", items},
                  {"payments", payments},
                  {"emarks", emarks}};
    if (ui->chDelivery->isChecked()) {
        p["delivery"] = QJsonObject{{"date", ui->deDelivery->date().toString(FORMAT_DATE_TO_STR_MYSQL)},
                                    {"address", ui->leDeliveryAddress->text().trimmed()},
                                    {"man", ui->wDeliveryMan->value()}};
    }
    return p;
}

void C5SaleDoc::save(bool asCopy)
{
    if (!mEditable && !asCopy) {
        C5Message::error(tr("Document cannot be changed"));
        return;
    }
    if (ui->tblGoods->rowCount() == 0) {
        C5Message::error(tr("Empty document"));
        return;
    }
    if (!ui->deDate->date().isValid()) {
        C5Message::error(tr("Date is not valid"));
        return;
    }
    QStringList errors;
    if (ui->wHall->value() <= 0) {
        errors.append(tr("Hall is not defined"));
    }
    if (ui->wStorage->value() <= 0) {
        errors.append(tr("Store is not defined"));
    }
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        if (rowQty(i) < 0.0001) {
            errors.append(tr("Quantity not defined on row") + ": " + QString::number(i + 1));
        }
        const int serials = rowSerials(i).size();
        if (serials > 0 && std::abs(serials - rowQty(i)) > 0.0001) {
            errors.append(tr("Serial numbers count must equal quantity") + ": " + ui->tblGoods->getString(i, col_name));
        }
    }
    countTotals();
    if (std::abs(paidTotal() - ui->leGrandTotal->getDouble()) > 0.009) {
        errors.append(tr("Incomplete payment"));
    }
    if (!errors.isEmpty()) {
        C5Message::error(errors.join("\r\n"));
        return;
    }

    QJsonObject params = makeSaveParams();
    if (asCopy) {
        params.remove("id");
    }
    __c5config.setRegValue("saledoc_hall", ui->wHall->value());
    __c5config.setRegValue("saledoc_hall_name", ui->wHall->name());
    __c5config.setRegValue("saledoc_cashbox", ui->wCashbox->value());
    __c5config.setRegValue("saledoc_cashbox_name", ui->wCashbox->name());
    __c5config.setRegValue("saledoc_store", ui->wStorage->value());
    __c5config.setRegValue("saledoc_store_name", ui->wStorage->name());
    __c5config.setRegValue("saledoc_currency", ui->wCurrency->value());
    __c5config.setRegValue("saledoc_currency_name", ui->wCurrency->name());

    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "save", mUser->mSessionKey, this, params, [self](const QJsonObject &jo) {
        if (!self) {
            return;
        }
        if (jo.value("cash_session_id").toInt() == 0) {
            C5Message::info(tr("Saved. The cashbox has no open shift, payments are recorded without a shift."));
        } else {
            C5Message::info(tr("Saved"));
        }
        self->loadDoc(jo.value("id").toString());
    });
}

void C5SaleDoc::saveDoc()
{
    save(false);
}

void C5SaleDoc::newDoc()
{
    if (!confirmTabClose()) {
        return;
    }
    clearDoc();
}

void C5SaleDoc::copyDoc()
{
    if (docId().isEmpty()) {
        return;
    }
    if (C5Message::question(tr("Create a new document as a copy of this one?")) != QDialog::Accepted) {
        return;
    }
    mLoading = true;
    ui->leUuid->clear();
    ui->leDocNumber->clear();
    ui->leFiscal->clear();
    ui->lbMode->clear();
    ui->deDate->setDate(QDate::currentDate());
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        ui->tblGoods->setString(i, col_uuid, "");
        setRowSerials(i, {});
    }
    mEmarks.clear();
    mFiscal = QJsonObject();
    mEditable = true;
    mReturnable = false;
    mModified = true;
    mLoading = false;
    countTotals();
    updateState();
}

void C5SaleDoc::removeDoc()
{
    if (docId().isEmpty()) {
        return;
    }
    if (C5Message::question(tr("Confirm to remove the document")) != QDialog::Accepted) {
        return;
    }
    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "remove", mUser->mSessionKey, this, {{"id", docId()}}, [self](const QJsonObject &) {
        if (!self) {
            return;
        }
        self->mModified = false;
        C5Message::info(tr("Removed"));
        __mainWindow->removeTab(self);
    });
}

QString C5SaleDoc::buildPrintHtml() const
{
    QString h;
    h += QString("<h2>%1 N%2</h2>").arg(htmlEscape(tr("Sale")), htmlEscape(ui->leDocNumber->text()));
    h += "<table class='noborder'>";
    h += QString("<tr><td><b>%1</b>: %2</td><td><b>%3</b>: %4</td></tr>")
             .arg(htmlEscape(tr("Date")), ui->deDate->date().toString(FORMAT_DATE_TO_STR),
                  htmlEscape(tr("Seller")), htmlEscape(ui->wSeller->name()));
    const QJsonObject company = mainCompany();
    h += QString("<tr><td><b>%1</b>: %2</td><td><b>%3</b>: %4</td></tr>")
             .arg(htmlEscape(tr("Supplier")), htmlEscape(company.value("companyname").toString()),
                  htmlEscape(tr("Taxpayer ID")), htmlEscape(company.value("companytin").toString()));
    h += QString("<tr><td><b>%1</b>: %2</td><td><b>%3</b>: %4</td></tr>")
             .arg(htmlEscape(tr("Buyer")), htmlEscape(ui->wPartner->name()),
                  htmlEscape(tr("Taxpayer ID")), htmlEscape(ui->leTaxpayerId->text()));
    if (ui->chDelivery->isChecked()) {
        h += QString("<tr><td><b>%1</b>: %2</td><td><b>%3</b>: %4</td></tr>")
                 .arg(htmlEscape(tr("Delivery")), ui->deDelivery->date().toString(FORMAT_DATE_TO_STR),
                      htmlEscape(tr("Address")), htmlEscape(ui->leDeliveryAddress->text()));
    }
    if (!ui->leComment->text().isEmpty()) {
        h += QString("<tr><td colspan='2'><b>%1</b>: %2</td></tr>")
                 .arg(htmlEscape(tr("Comment")), htmlEscape(ui->leComment->text()));
    }
    h += "</table><br>";
    h += QString("<table><tr><th>N</th><th>%1</th><th>%2</th><th>%3</th><th>%4</th><th>%5</th><th>%6</th><th>%7</th></tr>")
             .arg(htmlEscape(tr("Name")), htmlEscape(tr("Serial numbers")), htmlEscape(tr("Qty")),
                  htmlEscape(tr("Unit")), htmlEscape(tr("Price")), htmlEscape(tr("Discount")),
                  htmlEscape(tr("Total")));
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        h += QString("<tr><td>%1</td><td>%2</td><td>%3</td><td class='r'>%4</td><td>%5</td>"
                     "<td class='r'>%6</td><td class='r'>%7</td><td class='r'>%8</td></tr>")
                 .arg(QString::number(i + 1), htmlEscape(ui->tblGoods->getString(i, col_name)),
                      htmlEscape(rowSerials(i).join(", ")), float_str(rowQty(i), 3),
                      htmlEscape(ui->tblGoods->getString(i, col_unit)), float_str(rowPrice(i), 2),
                      float_str(ui->tblGoods->getDouble(i, col_discount_amount), 2),
                      float_str(ui->tblGoods->getDouble(i, col_total), 2));
    }
    h += QString("<tr><td colspan='6' class='r'><b>%1</b></td><td class='r'>%2</td><td class='r'><b>%3</b></td></tr>")
             .arg(htmlEscape(tr("Total")), ui->leDiscount->text(), ui->leGrandTotal->text());
    h += "</table><br><table class='noborder'>";
    for (int i = 0; i < ui->tblPayments->rowCount(); i++) {
        const double a = ui->tblPayments->lineEdit(i, 2)->getDouble();
        if (a > 0.001) {
            h += QString("<tr><td>%1</td><td class='r'>%2</td></tr>")
                     .arg(htmlEscape(ui->tblPayments->getString(i, 1)), float_str(a, 2));
        }
    }
    h += "</table><br><br><table class='noborder'>";
    h += QString("<tr><td>%1 ____________________</td><td>%2 ____________________</td></tr>")
             .arg(htmlEscape(tr("Supplied")), htmlEscape(tr("Received")));
    h += "</table>";
    return h;
}

void C5SaleDoc::printA4()
{
    if (ui->tblGoods->rowCount() == 0) {
        return;
    }
    QString tpl = loadTemplate(QStringLiteral("sale_doc_a4.html"));
    if (tpl.isEmpty()) {
        C5Message::error(tr("Template not found: sale_doc_a4.html"));
        return;
    }
    QMap<QString, QString> vars;
    vars[QStringLiteral("body")] = buildPrintHtml();
    QTextDocument doc;
    doc.setHtml(applyTemplate(tpl, vars));
    QPrinter printer(QPrinter::HighResolution);
    printer.setPageSize(QPageSize(QPageSize::A4));
    printer.setFullPage(false);
    QPrintPreviewDialog preview(&printer, this);
    connect(&preview, &QPrintPreviewDialog::paintRequested, this, [&doc](QPrinter *p) { doc.print(p); });
    preview.exec();
}

void C5SaleDoc::loadFiscalMachine(std::function<void()> callback)
{
    if (mWorkStation.id > 0) {
        callback();
        return;
    }
    QPointer<C5SaleDoc> self(this);
    NInterface::query1(QStringLiteral("/engine/v2/common/workstation/get-config"),
                       mUser->mSessionKey,
                       this,
                       {{QStringLiteral("type"), WORKSTATION_COMMON},
                        {QStringLiteral("station_account"), hostusername()},
                        {QStringLiteral("workstation"), hostinfo}},
                       [self, callback](const QJsonObject &jdoc) {
                           if (!self) {
                               return;
                           }
                           mWorkStation = JsonParser<WorkstationItem>::fromJson(jdoc);
                           callback();
                       });
}

void C5SaleDoc::printFiscal()
{
    if (!requireSaved()) {
        return;
    }
    if (mFiscal.value("rseq").toInt() > 0) {
        C5Message::error(tr("Cannot print tax twice"));
        return;
    }
    if (paymentAmount(kPaymentBank) > 0.001 || paymentAmount(kPaymentDebt) > 0.001) {
        C5Message::error(tr("Fiscal receipt is available only for cash, card and prepaid payments"));
        return;
    }
    if (C5Message::question(tr("Confirm to print fiscal")) != QDialog::Accepted) {
        return;
    }
    QPointer<C5SaleDoc> self(this);
    loadFiscalMachine([self]() {
        if (self) {
            self->printFiscalForDoc();
        }
    });
}

void C5SaleDoc::printFiscalForDoc()
{
    FiscalMachine fm = getFiscalMachine(mWorkStation.fiscalMachineId());
    if (fm.id == 0) {
        C5Message::error(tr("Fiscal machine is not configured"));
        return;
    }
    const double cash = paymentAmount(kPaymentCash);
    const double card = paymentAmount(kPaymentCard);
    const double idram = paymentAmount(kPaymentIdram);
    const double telcell = paymentAmount(kPaymentTelcell);
    const double prepaid = paymentAmount(kPaymentPrepaid);
    QString extPos = fm.externalPosString();
    QString extPosOverride;
    int paymentSystem = -1;
    if (card >= idram && card >= telcell && card > 0.001) {
        paymentSystem = 1;
    } else if (idram >= telcell && idram > 0.001) {
        paymentSystem = 13;
        extPos = fm.idramExternalPosString();
        extPosOverride = extPos;
    } else if (telcell > 0.001) {
        paymentSystem = 10;
        extPos = QStringLiteral("false");
        extPosOverride = extPos;
    }

    auto *pt = new PrintTaxN(fm.ip, fm.port, fm.machinePassword, extPos, fm.opPin, fm.opPassword, this);
    pt->setPaymentSystem(paymentSystem);
    if (!extPosOverride.isEmpty()) {
        pt->setUseExtPosOverride(extPosOverride);
    }
    const QString tin = mPartner.value("f_taxcode").toString();
    if (tin.length() == 8) {
        pt->fPartnerTin = tin;
    }
    pt->fEmarks = mEmarks;
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        QTableWidgetItem *meta = ui->tblGoods->item(i, col_uuid);
        pt->addGoods(meta->data(roleTaxDept).toInt(),
                     ui->tblGoods->getString(i, col_adgt),
                     QString::number(ui->tblGoods->getInteger(i, col_goods)),
                     ui->tblGoods->getString(i, col_name),
                     rowPrice(i),
                     rowQty(i),
                     rowDiscountPercent(i));
    }

    const QString id = docId();
    const int machineId = mWorkStation.fiscalMachineId();
    QPointer<C5SaleDoc> self(this);
    connect(pt, &PrintTaxN::finished, this,
            [self, pt, id, machineId](const QString &jsonIn, const QString &jsonOut, const QString &err, int result) {
                pt->deleteLater();
                if (!self) {
                    return;
                }
                const QJsonObject out = QJsonDocument::fromJson(jsonOut.toUtf8()).object();
                QJsonObject log{{"f_id", QUuid::createUuid().toString(QUuid::WithoutBraces)},
                                {"f_order", id},
                                {"in", QJsonDocument::fromJson(jsonIn.toUtf8()).object()},
                                {"out", out},
                                {"error", err},
                                {"result", result},
                                {"f_fiscal_machine_id", machineId}};
                NInterface::query1("/engine/v2/common/fiscal/log", self->mUser->mSessionKey, self, log,
                                   [](const QJsonObject &) {});
                if (result == pt_err_ok) {
                    self->mFiscal = out;
                    self->mEditable = false;
                    self->ui->leFiscal->setText(QString::number(out.value("rseq").toInt()));
                    self->updateState();
                    C5Message::info(tr("Printed"));
                } else {
                    C5Message::error(err.isEmpty() ? tr("Fiscal error") : err);
                }
            });
    pt->makeJsonAndPrint(cash, card + idram + telcell, prepaid);
}

void C5SaleDoc::cancelFiscal()
{
    if (mFiscal.value("rseq").toInt() <= 0) {
        C5Message::error(tr("No fiscal exists for this order"));
        return;
    }
    if (C5Message::question(tr("Cancel the fiscal receipt?")) != QDialog::Accepted) {
        return;
    }
    QPointer<C5SaleDoc> self(this);
    loadFiscalMachine([self]() {
        if (self) {
            self->cancelFiscalForDoc();
        }
    });
}

void C5SaleDoc::cancelFiscalForDoc()
{
    FiscalMachine fm = getFiscalMachine(mWorkStation.fiscalMachineId());
    if (fm.id == 0) {
        C5Message::error(tr("Fiscal machine is not configured"));
        return;
    }
    PrintTaxN pt(fm.ip, fm.port, fm.machinePassword, fm.externalPosString(), fm.opPin, fm.opPassword, this);
    QString jsnin, jsnout, err;
    const int result = pt.printTaxback(mFiscal.value("rseq").toInt(), mFiscal.value("crn").toString(), jsnin, jsnout, err);
    QJsonObject log{{"f_id", QUuid::createUuid().toString(QUuid::WithoutBraces)},
                    {"f_order", docId()},
                    {"in", QJsonDocument::fromJson(jsnin.toUtf8()).object()},
                    {"out", QJsonDocument::fromJson(jsnout.toUtf8()).object()},
                    {"error", err},
                    {"result", result},
                    {"f_fiscal_machine_id", mWorkStation.fiscalMachineId()}};
    if (result == pt_err_ok) {
        log["clear_fiscal"] = true;
    }
    QPointer<C5SaleDoc> self(this);
    NInterface::query1("/engine/v2/common/fiscal/log", mUser->mSessionKey, this, log, [self, result](const QJsonObject &) {
        if (self && result == pt_err_ok) {
            self->loadDoc(self->docId());
        }
    });
    if (result != pt_err_ok) {
        C5Message::error(err.isEmpty() ? tr("Fiscal error") : err);
        return;
    }
    C5Message::info(tr("Taxback complete"));
}

void C5SaleDoc::startReturn()
{
    if (!requireSaved() || !mReturnable) {
        return;
    }
    mReturnMode = true;
    mLoading = true;
    ui->tblGoods->setColumnHidden(col_return_qty, false);
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        const double available = ui->tblGoods->item(i, col_uuid)->data(roleQtyAvailable).toDouble();
        C5LineEdit *le = ui->tblGoods->createLineEdit(i, col_return_qty);
        le->setValidator(new QDoubleValidator(0, available, 3, le));
        le->setPlaceholderText(float_str(available, 3));
        le->setEnabled(available > 0.0001);
    }
    mLoading = false;
    ui->lbMode->setText(tr("Return mode: enter quantities to return"));
    updateState();
}

void C5SaleDoc::saveReturn()
{
    QJsonArray items;
    double returnAmount = 0;
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        C5LineEdit *le = ui->tblGoods->lineEdit(i, col_return_qty);
        const double qty = le ? le->getDouble() : 0;
        if (qty < 0.0001) {
            continue;
        }
        const double available = ui->tblGoods->item(i, col_uuid)->data(roleQtyAvailable).toDouble();
        if (qty > available + 0.0001) {
            C5Message::error(tr("Invalid qty") + ": " + ui->tblGoods->getString(i, col_name));
            return;
        }
        const double unit = rowQty(i) > 0.0001 ? ui->tblGoods->getDouble(i, col_total) / rowQty(i) : 0;
        returnAmount += qty * unit;
        items.append(QJsonObject{{"id", ui->tblGoods->getString(i, col_uuid)}, {"qty", qty}});
    }
    returnAmount = round2(returnAmount);
    if (items.isEmpty() || returnAmount < 0.01) {
        C5Message::error(tr("Nothing to return"));
        return;
    }
    if (ui->wStorage->value() <= 0) {
        C5Message::error(tr("Store is not defined"));
        return;
    }

    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "return-reasons", mUser->mSessionKey, this, {}, [self, items, returnAmount](const QJsonObject &jo) {
        if (!self) {
            return;
        }
        const QJsonArray reasons = jo.value("reasons").toArray();
        QStringList names;
        for (const QJsonValue &v : reasons) {
            names.append(v.toObject().value("f_name").toString());
        }
        if (names.isEmpty()) {
            C5Message::error(tr("The return reason must be specified."));
            return;
        }
        const int index = DlgList2::indexOfList(tr("Return reason"), names);
        if (index < 0) {
            return;
        }

        QJsonObject params{{"id", self->docId()},
                           {"reason_id", reasons.at(index).toObject().value("f_id").toInt()},
                           {"items", items},
                           {"cashbox_id", 0},
                           {"store_id", self->ui->wStorage->value()}};

        auto submit = [self](QJsonObject params) {
            if (!self) {
                return;
            }
            NInterface::query1(kRoute + "create-return", self->mUser->mSessionKey, self, params, [self](const QJsonObject &) {
                if (!self) {
                    return;
                }
                C5Message::info(tr("Return completed"));
                self->loadDoc(self->docId());
            });
        };

        const int rseq = self->mFiscal.value("rseq").toInt();
        const QString crn = self->mFiscal.value("crn").toString();
        const double cash = self->paymentAmount(kPaymentCash);
        const double card = self->paymentAmount(kPaymentCard) + self->paymentAmount(kPaymentIdram)
                            + self->paymentAmount(kPaymentTelcell);
        const double prepaid = self->paymentAmount(kPaymentPrepaid);
        if (rseq <= 0 || crn.isEmpty() || (cash < 0.01 && card < 0.01 && prepaid < 0.01)) {
            submit(params);
            return;
        }

        self->loadFiscalMachine([self, params, submit, rseq, crn, cash, card, prepaid, returnAmount]() mutable {
            if (!self) {
                return;
            }
            FiscalMachine fm = getFiscalMachine(mWorkStation.fiscalMachineId());
            if (fm.id == 0) {
                C5Message::error(tr("Fiscal machine is not configured"));
                return;
            }
            PrintTaxN pt(fm.ip, fm.port, fm.machinePassword, fm.externalPosString(), fm.opPin, fm.opPassword, self.data());
            if (cash > 0.01) {
                pt.fCashAmountForReturn = returnAmount;
            } else if (card > 0.01) {
                pt.fCardAmountForReturn = returnAmount;
            } else {
                pt.fPrepaymentAmountForReturn = returnAmount;
            }
            for (int i = 0; i < self->ui->tblGoods->rowCount(); i++) {
                C5LineEdit *le = self->ui->tblGoods->lineEdit(i, col_return_qty);
                const double qty = le ? le->getDouble() : 0;
                if (qty > 0.0001) {
                    pt.addReturnItem(self->ui->tblGoods->item(i, col_uuid)->data(roleFiscalRow).toInt(), qty);
                }
            }
            QString jsnin, jsnout, err;
            const int result = pt.printTaxback(rseq, crn, jsnin, jsnout, err);
            const QJsonObject fiscal{{"in", QJsonDocument::fromJson(jsnin.toUtf8()).object()},
                                     {"out", QJsonDocument::fromJson(jsnout.toUtf8()).object()},
                                     {"error", err},
                                     {"err", err},
                                     {"result", result},
                                     {"f_fiscal_machine_id", mWorkStation.fiscalMachineId()}};
            if (result != pt_err_ok) {
                NInterface::query1("/engine/v2/common/fiscal/log", self->mUser->mSessionKey, self,
                                   QJsonObject{{"f_id", QUuid::createUuid().toString(QUuid::WithoutBraces)},
                                               {"f_order", self->docId()},
                                               {"in", fiscal.value("in")},
                                               {"out", fiscal.value("out")},
                                               {"error", err},
                                               {"result", result},
                                               {"f_fiscal_machine_id", mWorkStation.fiscalMachineId()}},
                                   [](const QJsonObject &) {});
                C5Message::error(err.isEmpty() ? tr("Fiscal error") : err);
                return;
            }
            params["fiscal"] = fiscal;
            submit(params);
        });
    });
}

void C5SaleDoc::exportToExcel()
{
    if (ui->tblGoods->rowCount() == 0) {
        return;
    }
    const QString fileName = QFileDialog::getSaveFileName(this, tr("Export to Excel"),
                                                          QString("%1.xlsx").arg(ui->leDocNumber->text()), "*.xlsx");
    if (fileName.isEmpty()) {
        return;
    }
    QXlsx::Document d;
    QXlsx::Format hf;
    hf.setFontBold(true);
    hf.setBorderStyle(QXlsx::Format::BorderThin);
    QXlsx::Format bf;
    bf.setBorderStyle(QXlsx::Format::BorderThin);
    QXlsx::Format nf;
    nf.setBorderStyle(QXlsx::Format::BorderThin);
    nf.setNumberFormat("#,##0.00");

    d.write(1, 1, tr("Sale") + " N" + ui->leDocNumber->text(), hf);
    d.write(2, 1, tr("Date"));
    d.write(2, 2, ui->deDate->date().toString(FORMAT_DATE_TO_STR));
    d.write(3, 1, tr("Buyer"));
    d.write(3, 2, ui->wPartner->name());
    d.write(4, 1, tr("Taxpayer ID"));
    d.write(4, 2, ui->leTaxpayerId->text());

    const QStringList headers{tr("N"), tr("Code"), tr("Barcode"), tr("Name"), tr("Serial numbers"), tr("Qty"),
                              tr("Unit"), tr("Price"), tr("Discount, %"), tr("Discount"), tr("Total")};
    const int headerRow = 6;
    for (int c = 0; c < headers.size(); c++) {
        d.write(headerRow, c + 1, headers.at(c), hf);
    }
    const QList<int> widths{5, 10, 16, 45, 25, 10, 8, 12, 10, 12, 14};
    for (int c = 0; c < widths.size(); c++) {
        d.setColumnWidth(c + 1, widths.at(c));
    }
    int r = headerRow + 1;
    for (int i = 0; i < ui->tblGoods->rowCount(); i++, r++) {
        d.write(r, 1, i + 1, bf);
        d.write(r, 2, ui->tblGoods->getInteger(i, col_goods), bf);
        d.write(r, 3, ui->tblGoods->getString(i, col_barcode), bf);
        d.write(r, 4, ui->tblGoods->getString(i, col_name), bf);
        d.write(r, 5, rowSerials(i).join(", "), bf);
        d.write(r, 6, rowQty(i), bf);
        d.write(r, 7, ui->tblGoods->getString(i, col_unit), bf);
        d.write(r, 8, rowPrice(i), nf);
        d.write(r, 9, rowDiscountPercent(i), bf);
        d.write(r, 10, ui->tblGoods->getDouble(i, col_discount_amount), nf);
        d.write(r, 11, ui->tblGoods->getDouble(i, col_total), nf);
    }
    d.write(r, 10, tr("Total"), hf);
    d.write(r, 11, ui->leGrandTotal->getDouble(), nf);
    if (!d.saveAs(fileName)) {
        C5Message::error(tr("Could not export to the file"));
        return;
    }
    C5Message::info(tr("Exported"));
}

void C5SaleDoc::exportToXml()
{
    const QRegularExpression tinRe(QStringLiteral("^\\d{8}$"));
    const QRegularExpression vatRe(QStringLiteral("^(\\d{8})/(\\d{1,3})$"));
    const QRegularExpression accountRe(QStringLiteral("^\\d{12,16}$"));
    const QRegularExpression classifierRe(QStringLiteral("^\\d{2}(?:\\.\\d{1,2}){1,4}$|^\\d{4,10}$"));

    QStringList errors;
    if (ui->tblGoods->rowCount() == 0) {
        errors.append(tr("The document has no lines."));
    }

    const QJsonObject company = mainCompany();
    const QString companyName = company.value("companyname").toString().trimmed();
    const QString companyAddress = company.value("companyaddress").toString().trimmed();
    const QString companyTinRaw = company.value("companytin").toString().trimmed();
    QString supplierTin;
    const QRegularExpressionMatch vatMatch = vatRe.match(companyTinRaw);
    if (vatMatch.hasMatch()) {
        supplierTin = vatMatch.captured(1);
    } else if (tinRe.match(companyTinRaw).hasMatch()) {
        supplierTin = companyTinRaw;
    } else {
        errors.append(tr("Company TIN is missing or invalid. In settings fill Company TIN with 8 digits."));
    }
    if (companyName.isEmpty()) {
        errors.append(tr("Company name is empty. Fill it in settings."));
    }
    if (companyAddress.isEmpty()) {
        errors.append(tr("Company address is empty. Fill it in settings."));
    }
    const QString bankName = company.value("companybank").toString().trimmed();
    QString bankAccount = company.value("companybankaccount").toString().trimmed();
    bankAccount.remove(QLatin1Char(' '));
    if (bankName.isEmpty() || bankAccount.isEmpty()) {
        errors.append(tr("Company bank name and account are required. Fill both in settings."));
    } else if (!accountRe.match(bankAccount).hasMatch()) {
        errors.append(tr("Company bank account must contain 12 to 16 digits."));
    }
    QString buyerTin = ui->leTaxpayerId->text().trimmed();
    if (buyerTin.isEmpty()) {
        buyerTin = mPartner.value("f_taxcode").toString().trimmed();
    }
    const QRegularExpressionMatch buyerVatMatch = vatRe.match(buyerTin);
    if (buyerVatMatch.hasMatch()) {
        buyerTin = buyerVatMatch.captured(1);
    } else if (!tinRe.match(buyerTin).hasMatch()) {
        errors.append(tr("Buyer taxpayer ID must be 8 digits. Fill it on the partner."));
        buyerTin.clear();
    }
    QString buyerName = mPartner.value("f_taxname").toString().trimmed();
    if (buyerName.isEmpty()) {
        buyerName = mPartner.value("f_name").toString().trimmed();
    }
    if (buyerName.isEmpty()) {
        buyerName = ui->wPartner->name().trimmed();
    }
    if (buyerName.isEmpty()) {
        errors.append(tr("Buyer legal name is empty. Fill the partner tax name."));
    }
    QString buyerAddress = mPartner.value("f_legal_address").toString().trimmed();
    if (buyerAddress.isEmpty()) {
        buyerAddress = mPartner.value("f_address").toString().trimmed();
    }
    if (buyerAddress.isEmpty()) {
        errors.append(tr("Buyer address is empty. Fill the partner address."));
    }

    struct XmlLine {
        QString description;
        QString classifier;
        QString unit;
        double qty = 0;
        double pricePerUnit = 0;
        double price = 0;
        double vat = 0;
        double total = 0;
        bool service = false;
    };
    QList<XmlLine> lines;
    bool anyGoods = false;
    bool anyService = false;
    for (int i = 0; i < ui->tblGoods->rowCount(); ++i) {
        XmlLine line;
        line.description = ui->tblGoods->getString(i, col_name).trimmed();
        line.classifier = ui->tblGoods->getString(i, col_adgt).trimmed();
        line.unit = ui->tblGoods->getString(i, col_unit).trimmed();
        line.qty = rowQty(i);
        QTableWidgetItem *meta = ui->tblGoods->item(i, col_uuid);
        line.service = meta && meta->data(roleService).toInt() == 1;
        anyService = anyService || line.service;
        anyGoods = anyGoods || !line.service;

        const QString shownName = line.description.isEmpty() ? tr("(no name)") : line.description;
        if (line.description.isEmpty()) {
            errors.append(tr("Line %1: name is empty.").arg(i + 1));
        }
        if (line.unit.isEmpty()) {
            errors.append(tr("Line %1 \"%2\": unit is empty.").arg(i + 1).arg(shownName));
        }
        if (line.qty <= 0) {
            errors.append(tr("Line %1 \"%2\": quantity must be greater than zero.").arg(i + 1).arg(shownName));
        }
        if (line.classifier.isEmpty() || !classifierRe.match(line.classifier).hasMatch()) {
            errors.append(tr("Line %1 \"%2\": Adg code is missing or has the wrong format (for example 55.60).")
                              .arg(i + 1)
                              .arg(shownName));
        }
        const double unitGross = rowPrice(i) * (1.0 - rowDiscountPercent(i) / 100.0);
        const double unitNet = unitGross / 1.2;
        line.pricePerUnit = std::round(unitNet * 10000.0) / 10000.0;
        line.total = round2(unitGross * line.qty);
        line.price = round2(unitNet * line.qty);
        line.vat = round2(line.total - line.price);
        if (line.qty > 0 && line.total <= 0) {
            errors.append(tr("Line %1 \"%2\": amount must be greater than zero.").arg(i + 1).arg(shownName));
        }
        lines.append(line);
    }
    if (anyGoods && anyService) {
        errors.append(tr("The document mixes goods and services. A tax invoice can contain only goods or only services."));
    }

    if (!errors.isEmpty()) {
        C5Message::error(tr("The tax invoice cannot be exported. Fix the following and try again:\n\n%1")
                             .arg(errors.join(QStringLiteral("\n"))));
        return;
    }

    const QString fileName = QFileDialog::getSaveFileName(this, tr("Export to XML"), "", "*.xml");
    if (fileName.isEmpty()) {
        return;
    }

    const bool serviceInvoice = anyService && !anyGoods;
    const QString location = QStringLiteral("Հայաստան");
    QDomDocument doc;
    QDomElement root = doc.createElement("ExportedData");
    root.setAttribute("xmlns", "http://www.taxservice.am/tp3/invoice/definitions");
    doc.appendChild(root);

    auto element = [&doc](QDomElement parent, const QString &tag) {
        QDomElement e = doc.createElement(tag);
        parent.appendChild(e);
        return e;
    };
    auto text = [&doc](QDomElement parent, const QString &tag, const QString &value) {
        const QString v = value.trimmed();
        if (v.isEmpty()) {
            return;
        }
        QDomElement e = doc.createElement(tag);
        e.appendChild(doc.createTextNode(v));
        parent.appendChild(e);
    };

    QDomElement invoice = doc.createElement("Invoice");
    invoice.setAttribute("Version", "1.0");
    root.appendChild(invoice);

    text(invoice, "Type", serviceInvoice ? QStringLiteral("3") : QStringLiteral("1"));
    text(invoice, "Traceable", QStringLiteral("false"));

    QDomElement generalInfo = element(invoice, "GeneralInfo");
    text(generalInfo, "Procedure", QStringLiteral("2"));
    text(generalInfo, "AdjustmentAccount", QStringLiteral("false"));

    QDomElement supplierInfo = element(invoice, "SupplierInfo");
    QDomElement supplierTaxpayer = element(supplierInfo, "Taxpayer");
    text(supplierTaxpayer, "TIN", supplierTin);
    text(supplierTaxpayer, "Name", companyName);
    text(supplierTaxpayer, "Address", companyAddress);
    QDomElement supplierBank = element(supplierTaxpayer, "BankAccount");
    text(supplierBank, "BankName", bankName);
    text(supplierBank, "BankAccountNumber", bankAccount);
    text(supplierInfo, "SupplyLocation", location);
    text(supplierInfo, "SourceIsCar", QStringLiteral("false"));

    QDomElement behalfTaxpayer = element(element(invoice, "OnBehalfOfSupplierInfo"), "Taxpayer");
    text(behalfTaxpayer, "PrincipalTinNotRequired", QStringLiteral("false"));

    QDomElement buyerInfo = element(invoice, "BuyerInfo");
    QDomElement buyerTaxpayer = element(buyerInfo, "Taxpayer");
    text(buyerTaxpayer, "TIN", buyerTin);
    text(buyerTaxpayer, "Name", buyerName);
    text(buyerTaxpayer, "Address", buyerAddress);
    text(buyerTaxpayer, "TinNotRequired", QStringLiteral("false"));
    text(buyerTaxpayer, "IsNatural", QStringLiteral("false"));
    text(buyerInfo, "DeliveryLocation", location);

    QDomElement goodsInfo = element(invoice, "GoodsInfo");
    qint64 totalPriceCents = 0;
    qint64 totalVatCents = 0;
    qint64 totalWithVatCents = 0;
    for (const XmlLine &line : lines) {
        QDomElement good = element(goodsInfo, "Good");
        text(good, "Description", line.description);
        text(good, "ClassifierCode", line.classifier);
        text(good, "Unit", line.unit);
        text(good, "Amount", float_plain(line.qty, 3));
        text(good, "PricePerUnit", float_plain(line.pricePerUnit, 4));
        text(good, "Price", float_plain(line.price, 2));
        text(good, "VATRate", QStringLiteral("20.0"));
        text(good, "VAT", float_plain(line.vat, 2));
        text(good, "TotalPrice", float_plain(line.total, 2));
        totalPriceCents += std::llround(line.price * 100.0);
        totalVatCents += std::llround(line.vat * 100.0);
        totalWithVatCents += std::llround(line.total * 100.0);
    }
    QDomElement total = element(goodsInfo, "Total");
    text(total, "Price", float_plain(totalPriceCents / 100.0, 2));
    text(total, "VAT", float_plain(totalVatCents / 100.0, 2));
    text(total, "TotalPrice", float_plain(totalWithVatCents / 100.0, 2));

    QString xml;
    QTextStream buffer(&xml);
    doc.save(buffer, 2);
    buffer.flush();
    if (xml.startsWith(QLatin1String("<?xml"))) {
        const int lineEnd = xml.indexOf(QLatin1Char('\n'));
        if (lineEnd >= 0) {
            xml.remove(0, lineEnd + 1);
        }
    }
    QFile f(fileName);
    if (!f.open(QIODevice::WriteOnly)) {
        C5Message::error(tr("Could not export to the file"));
        return;
    }
    f.write(xml.toUtf8());
    f.close();
    C5Message::info(tr("Exported"));
}

void C5SaleDoc::exportInvoiceAs()
{
    exportToAs(6);
}

void C5SaleDoc::exportRetailAs()
{
    exportToAs(7);
}

void C5SaleDoc::exportToAs(int doctype)
{
    if (!requireSaved()) {
        return;
    }
    if (mPartner.value("f_id").toInt() <= 0) {
        C5Message::error(tr("Partner is required"));
        return;
    }
    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "as-databases", mUser->mSessionKey, this, {}, [self, doctype](const QJsonObject &jo) {
        if (!self) {
            return;
        }
        const QJsonArray dbs = jo.value("databases").toArray();
        if (dbs.isEmpty()) {
            C5Message::error(tr("ArmSoft is not configured"));
            return;
        }
        int index = 0;
        if (dbs.size() > 1) {
            QStringList names;
            for (const QJsonValue &v : dbs) {
                names.append(v.toObject().value("f_name").toString());
            }
            index = DlgList2::indexOfList(tr("Armsoft database"), names);
            if (index < 0) {
                return;
            }
        }
        const QJsonObject params{{"id", self->docId()},
                                 {"asdb", dbs.at(index).toObject().value("f_id").toInt()},
                                 {"doctype", doctype}};
        NInterface::query1(kRoute + "as-export", self->mUser->mSessionKey, self, params, [self](const QJsonObject &jx) {
            if (self) {
                self->sendToArmSoft(jx.value("payload").toObject());
            }
        });
    });
}

void C5SaleDoc::sendToArmSoft(const QJsonObject &payload)
{
    if (!AppWebSocket::instance || !AppWebSocket::instance->isConnected()) {
        C5Message::error(tr("No connection to the service"));
        return;
    }
    QJsonObject params = payload;
    params["lesexpenseacc"] = __c5config.getRegValue("lesexpenseacc", "").toString();
    params["lesincomeacc"] = __c5config.getRegValue("lesincomeacc", "").toString();
    params["lemexpenseacc"] = __c5config.getRegValue("lemexpenseacc", "").toString();
    params["lemincomeacc"] = __c5config.getRegValue("lemincomeacc", "").toString();

    const QString requestId = QUuid::createUuid().toString(QUuid::WithoutBraces);
    auto connection = std::make_shared<QMetaObject::Connection>();
    auto handle = [connection, requestId](const QJsonObject &jo) {
        if (jo.value("requestId").toString() != requestId) {
            return;
        }
        QObject::disconnect(*connection);
        if (jo.value("errorCode").toInt() != 0) {
            C5Message::error(jo.value("errorMessage").toString());
        } else {
            C5Message::info(tr("Exported to ArmSoft"));
        }
    };
    *connection = connect(AppWebSocket::instance, &AppWebSocket::bMessageReceived, this, handle);

    const QJsonObject jo{{"command", "armsoft"}, {"requestId", requestId}, {"params", params}};
    if (!AppWebSocket::instance->sendBinaryMessage(QJsonDocument(jo).toJson(QJsonDocument::Compact))) {
        QObject::disconnect(*connection);
        C5Message::error(tr("No connection to the service"));
    }
}

void C5SaleDoc::armSoftOptions()
{
    ArmSoftExportOptions d(mUser);
    d.exec();
}

void C5SaleDoc::findSerial()
{
    bool ok = false;
    const QString serial = QInputDialog::getText(this, tr("Find serial"), tr("Serial number"), QLineEdit::Normal, "", &ok).trimmed();
    if (!ok || serial.isEmpty()) {
        return;
    }
    QPointer<C5SaleDoc> self(this);
    NInterface::query1(kRoute + "find-serial", mUser->mSessionKey, this, {{"serial", serial}}, [self](const QJsonObject &jo) {
        if (!self) {
            return;
        }
        const QJsonArray rows = jo.value("rows").toArray();
        if (rows.isEmpty()) {
            C5Message::info(tr("Serial number not found"));
            return;
        }
        QStringList lines;
        QStringList ids;
        for (const QJsonValue &v : rows) {
            const QJsonObject r = v.toObject();
            QString line = QString("%1 | %2 | N%3 | %4 | %5")
                               .arg(r.value("f_serial").toString(),
                                    QDate::fromString(r.value("f_date").toString(), FORMAT_DATE_TO_STR_MYSQL).toString(FORMAT_DATE_TO_STR),
                                    r.value("f_number").toString(),
                                    r.value("f_goods_name").toString(),
                                    r.value("f_partner_name").toString());
            if (r.value("f_returned").toVariant().toInt() == 1) {
                line += " | " + tr("Returned");
            }
            lines.append(line);
            ids.append(r.value("f_header").toString());
        }
        const int index = DlgList2::indexOfList(tr("Sold serial numbers"), lines);
        if (index > -1) {
            C5SaleDoc::openDoc(self->mUser, ids.at(index));
        }
    });
}

void C5SaleDoc::goodsCellChanged()
{
    if (mLoading) {
        return;
    }
    mModified = true;
    countTotals();
}

void C5SaleDoc::on_btnCopyUUID_clicked()
{
    qApp->clipboard()->setText(ui->leUuid->text());
}

void C5SaleDoc::on_btnNewPartner_clicked()
{
    auto *ep = new CE5Partner();
    C5Editor *e = C5Editor::createEditor(mUser, ep, 0);
    QList<QMap<QString, QVariant>> data;
    if (e->getResult(data) && !data.isEmpty()) {
        loadPartner(data.at(0).value("f_id").toInt());
    }
    delete e;
}

void C5SaleDoc::on_btnEditPartner_clicked()
{
    const int id = mPartner.value("f_id").toInt();
    if (id <= 0) {
        return;
    }
    auto *ep = new CE5Partner();
    C5Editor *e = C5Editor::createEditor(mUser, ep, 0);
    ep->setId(id);
    QList<QMap<QString, QVariant>> data;
    if (e->getResult(data)) {
        loadPartner(id);
    }
    delete e;
}

void C5SaleDoc::appendGoodsFromInfo(const QJsonObject &goods, double qty)
{
    ui->tw->setCurrentWidget(ui->pageGoods);
    const int row = addGoodsRow(QJsonObject{{"goods", goods.value("f_id").toInt()},
                                           {"name", goods.value("f_name").toString()},
                                           {"barcode", goods.value("f_scancode").toString()},
                                           {"unit", goods.value("f_unit_name").toString()},
                                           {"price", goods.value("f_price").toDouble()},
                                           {"stock", goods.value("f_stock").toDouble()},
                                           {"adgt", goods.value("f_adgt").toString()},
                                           {"taxdept", goods.value("f_taxdept").toInt()},
                                           {"service", goods.value("f_service").toInt()},
                                           {"wholenumber", goods.value("f_wholenumber").toInt()}},
                               qty);
    mModified = true;
    countTotals();
    ui->tblGoods->setCurrentCell(row, col_qty);
    if (ui->chKeepBarcodeFocus->isChecked()) {
        ui->leBarcode->setFocus();
    } else if (auto *le = ui->tblGoods->lineEdit(row, col_qty)) {
        le->setFocus();
        le->selectAll();
    }
}

void C5SaleDoc::applyCashboxCurrency()
{
    const int cashbox = ui->wCashbox->value();
    for (const QJsonValue &v : std::as_const(mCashboxes)) {
        const QJsonObject c = v.toObject();
        if (c.value("f_id").toInt() == cashbox && c.value("f_currency_id").toInt() > 0) {
            const int currencyId = c.value("f_currency_id").toInt();
            ui->wCurrency->setCodeAndName(currencyId, nameById(mCurrencies, currencyId));
            break;
        }
    }
}

void C5SaleDoc::on_btnAddGoods_clicked()
{
    const auto r = selectItem<GoodsItem>(false, true, mapPointToGlobal(ui->btnAddGoods));
    for (const GoodsItem &g : r) {
        QPointer<C5SaleDoc> self(this);
        requestGoods({{"id", g.id}}, [self](const QJsonObject &goods) {
            if (self) {
                self->appendGoodsFromInfo(goods, 1);
            }
        });
    }
}

void C5SaleDoc::on_btnRemoveGoods_clicked()
{
    const int row = ui->tblGoods->currentRow();
    if (row < 0) {
        return;
    }
    if (C5Message::question(tr("Remove row") + ": " + ui->tblGoods->getString(row, col_name) + "?") != QDialog::Accepted) {
        return;
    }
    ui->tblGoods->removeRow(row);
    mModified = true;
    countTotals();
}

void C5SaleDoc::on_btnEditGoods_clicked()
{
    const int row = ui->tblGoods->currentRow();
    if (row < 0 || ui->tblGoods->getInteger(row, col_goods) == 0) {
        return;
    }
    auto *ep = new CE5Goods();
    C5Editor *e = C5Editor::createEditor(mUser, ep, 0);
    ep->setId(ui->tblGoods->getInteger(row, col_goods));
    QList<QMap<QString, QVariant>> data;
    if (e->getResult(data) && !data.isEmpty()) {
        ui->tblGoods->setString(row, col_name, data.at(0).value("f_name").toString());
    }
    delete e;
}

void C5SaleDoc::on_btnNewGoods_clicked()
{
    auto *ep = new CE5Goods();
    C5Editor *e = C5Editor::createEditor(mUser, ep, 0);
    QList<QMap<QString, QVariant>> data;
    int goodsId = 0;
    if (e->getResult(data) && !data.isEmpty()) {
        goodsId = data.at(0).value("f_id").toInt();
    }
    delete e;
    if (goodsId <= 0) {
        return;
    }
    QPointer<C5SaleDoc> self(this);
    requestGoods({{"id", goodsId}}, [self](const QJsonObject &goods) {
        if (self) {
            self->appendGoodsFromInfo(goods, 1);
        }
    });
}

void C5SaleDoc::on_btnSerials_clicked()
{
    const int row = ui->tblGoods->currentRow();
    if (row < 0) {
        C5Message::error(tr("Select a row"));
        return;
    }
    const double qty = rowQty(row);
    bool ok = false;
    const QString text = QInputDialog::getMultiLineText(
        this,
        tr("Serial numbers"),
        QString("%1\r\n%2: %3").arg(ui->tblGoods->getString(row, col_name), tr("One serial number per line, required count"),
                                    float_str(qty, 3)),
        rowSerials(row).join("\n"),
        &ok);
    if (!ok || !mEditable || mReturnMode) {
        return;
    }
    QStringList serials;
    for (const QString &s : text.split('\n')) {
        const QString t = s.trimmed();
        if (!t.isEmpty()) {
            serials.append(t);
        }
    }
    if (serials.removeDuplicates() > 0) {
        C5Message::info(tr("Duplicate serial numbers were removed"));
    }
    if (!serials.isEmpty() && std::abs(serials.size() - qty) > 0.0001) {
        if (C5Message::question(tr("Serial numbers count does not match quantity. Set quantity to %1?").arg(serials.size()))
            != QDialog::Accepted) {
            return;
        }
        ui->tblGoods->lineEdit(row, col_qty)->setDouble(serials.size());
    }
    setRowSerials(row, serials);
    mModified = true;
    countTotals();
}

void C5SaleDoc::on_btnEmarks_clicked()
{
    bool ok = false;
    const QString text = QInputDialog::getMultiLineText(this, tr("Excise marks (QR)"), tr("One mark per line"),
                                                        mEmarks.join("\n"), &ok);
    if (!ok || !mEditable || mReturnMode) {
        return;
    }
    mEmarks.clear();
    for (const QString &s : text.split('\n')) {
        const QString t = s.trimmed();
        if (!t.isEmpty() && !mEmarks.contains(t)) {
            mEmarks.append(t);
        }
    }
    mModified = true;
}

void C5SaleDoc::on_btnCalculator_clicked()
{
    double v = 0;
    Calculator::get(v, mUser);
}

void C5SaleDoc::on_btnPayAll_clicked()
{
    int row = ui->tblPayments->currentRow();
    if (row < 0) {
        for (int i = 0; i < ui->tblPayments->rowCount(); i++) {
            if (ui->tblPayments->lineEdit(i, 2)->hasFocus()) {
                row = i;
            }
        }
    }
    if (row < 0) {
        row = 0;
    }
    if (row >= ui->tblPayments->rowCount()) {
        return;
    }
    countTotals();
    const double remain = ui->leRemain->getDouble();
    const int pt = ui->tblPayments->getInteger(row, 0);
    setPaymentAmount(pt, round2(paymentAmount(pt) + remain));
    mModified = true;
    countTotals();
}

void C5SaleDoc::on_leBarcode_returnPressed()
{
    const QString barcode = normalizeStoreBarcode(ui->leBarcode->text());
    ui->leBarcode->clear();
    if (barcode.isEmpty() || !mEditable || mReturnMode) {
        return;
    }
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        if (ui->tblGoods->getString(i, col_barcode) == barcode && ui->tblGoods->getString(i, col_uuid).isEmpty()
            && rowSerials(i).isEmpty()) {
            ui->tblGoods->lineEdit(i, col_qty)->setDouble(rowQty(i) + 1);
            mModified = true;
            countTotals();
            return;
        }
    }
    QJsonObject params;
    GoodsItem g;
    if (lookupStoreGoodsByBarcode(barcode, g) && g.id > 0) {
        params["id"] = g.id;
    } else {
        params["barcode"] = barcode;
    }
    QPointer<C5SaleDoc> self(this);
    requestGoods(params, [self](const QJsonObject &goods) {
        if (self && goods.value("f_id").toInt() > 0) {
            self->appendGoodsFromInfo(goods, 1);
        }
    });
}

void C5SaleDoc::on_cbSaleType_currentIndexChanged(int index)
{
    Q_UNUSED(index);
    if (mLoading || !mInitDone || ui->tblGoods->rowCount() == 0 || !mEditable) {
        return;
    }
    mModified = true;
    if (C5Message::question(tr("Recalculate prices for the selected sale type?")) != QDialog::Accepted) {
        return;
    }
    for (int i = 0; i < ui->tblGoods->rowCount(); i++) {
        const int goods = ui->tblGoods->getInteger(i, col_goods);
        QPointer<C5SaleDoc> self(this);
        requestGoods({{"id", goods}}, [self, goods](const QJsonObject &g) {
            if (!self) {
                return;
            }
            for (int r = 0; r < self->ui->tblGoods->rowCount(); r++) {
                if (self->ui->tblGoods->getInteger(r, col_goods) == goods) {
                    self->ui->tblGoods->lineEdit(r, col_price)->setDouble(g.value("f_price").toDouble());
                }
            }
            self->countTotals();
        });
    }
}

void C5SaleDoc::on_chDelivery_toggled(bool checked)
{
    ui->deDelivery->setEnabled(checked);
    ui->wDeliveryMan->setEnabled(checked);
    ui->leDeliveryAddress->setEnabled(checked);
    if (!mLoading) {
        mModified = true;
        if (checked && ui->leDeliveryAddress->text().isEmpty()) {
            ui->leDeliveryAddress->setText(mPartner.value("f_address").toString());
        }
    }
}
