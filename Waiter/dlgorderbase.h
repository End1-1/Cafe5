#ifndef DLGORDERBASE_H
#define DLGORDERBASE_H

#include "c5waiterdialog.h"
#include "struct_goods_group.h"
#include "struct_dish.h"
#include "struct_waiter_order.h"
#include "struct_hall.h"
#include "struct_table.h"
#include <QElapsedTimer>
#include <QJsonArray>
#include <QTableWidgetItem>
#include <QTimer>
#include <QStack>
#include <functional>

struct OrderUi;

class C5User;
class C5OrderDriver;
class WOrder;
class C5LineEdit;
class WaiterOrderItemWidget;
class QDishButton;
class QLabel;
class DlgCustDisplay;

class DlgOrderBase : public C5WaiterDialog
{
    Q_OBJECT

public:
    ~DlgOrderBase() override;

    void setOrderId(const QString &id, bool reopenIfClosed = false);

    void setCreateAsPreorder(bool value);

    void setStoplistmode();

    bool stoplistMode();

    void updateStopList(const QJsonArray &objs);

    void viewStoplist();

    virtual void accept() override;

    virtual void reject() override;

protected:
    explicit DlgOrderBase(C5User *user, HallItem h, TableItem t,
                          const QVector<GoodsGroupItem*>* groups,
                          const QVector<DishAItem*>* dishes);

    /** Call after subclass setupUi + bindOrderUi(ui, form). */
    void initOrderUi();

    OrderUi *ui = nullptr;

    virtual bool eventFilter(QObject *o, QEvent *e) override;

    virtual void showEvent(QShowEvent *e) override;

    virtual void resizeEvent(QResizeEvent *e) override;

    WaiterOrder mOrder;

    QStack<int> mPreviouseParent;

    QToolButton* mBtnGroupsUp;

    QToolButton* mBtnGroupsDown;

    QToolButton* mBtnDishUp;

    QToolButton* mBtnDishDown;

    QToolButton* mBtnOrderUp;

    QToolButton* mBtnOrderDown;

    HallItem mHall;

    TableItem mTable;

    int fMenuID;

    int fPart2Parent;

    bool mShowRemoved = false;

    QTimer fTimer;

    QString mStringBuffer;

    QElapsedTimer mScanTimer;

    QString mSelectedPackage;
    bool mCreateAsPreorder = false;

    /** -1 unknown, 0 cash optional, 1 forced on, 2 forced off — keep cash fiscal toggle across refresh. */
    int mFiscalUiMode = -1;

    /** Opening existing header by UUID (preorders list / reports): skip open-table — it only resolves state=1 and would clear f_id. */
    bool mSkipOpenTableOnShow = false;

    const QVector<GoodsGroupItem*>* mGroups;

    const QVector<DishAItem*>* mDishes;

    int fTimerCounter;

    bool fStoplistMode;

    bool mNewLook = false;

    /** 0 = all seats; >0 = selected guest seat. */
    int mNewLookGuest = 0;

    int mNewLookDishGroup = 0;

    int mNewLookDishFavorite = 0;

    int mNewLookDishAreaWidth = -1;

    bool mNewLookRelayout = false;

    QWidget *mGuestBar = nullptr;

    QLabel *mGuestSection = nullptr;

    QWidget *mNewLookParts = nullptr;

    QList<QToolButton *> mNewLookPartButtons;

    void applyNewLook();

    void openNewLookMore();

    void buildNewLookParts();

    void refreshNewLookGuests();

    void selectNewLookGuest(int guestNo);

    int dishGuestNo(const WaiterDish &d) const;

    bool dishVisibleForGuestFilter(const WaiterDish &d) const;

    void groupDishesByGuestForDisplay();

    void syncGuestSectionHeaders();

    void markNewLookDept(int dept);

    void relayoutNewLookDishes();

    DlgCustDisplay *mCustomerDisplay = nullptr;

    void makeFavorites();

    void makeGroups(int parent, int dept);

    void makeDishes(int group, int favorite);

    void confirmStringBuffer();

    /** True while characters arrive at scanner speed: mark serials may contain +/- which must not act as shortcuts. */
    bool inScanMode() const;

    void disableForCheckall(bool v);

    void createScrollButtons();

    void updateScrollButtonPositions();

    void restoreStoplistQty(int dish, double qty);

    void setLangIcon();

    void calcAmount(C5LineEdit *l);

    void lineEditToHeader();

    void headerToLineEdit();

    void clearOther();

    void setCLComment();

    void setComplimentary();

    void setRoomComment();

    void setSelfcost();

    void setDiscountComment();

    void discountOrder(C5User *u, const QString &code);

    void createPaymentButtons();

    void configBtnNum();

    void configOtherButtons();

    int selectedWaiterDishIndex();

    WaiterOrderItemWidget* createOrderItemWidget(WaiterDish d);

    void scrollOrderToBottom();

    void printPrecheck(const QString &currentStaff);

    void printService(const QJsonObject &jdoc);

    void printRemovedDish(const QJsonObject &jdoc);

    /** Mistake / With store output dialog when option is on; else Mistake. 0 = cancel. */
    int choosePrintedDishRemoveState();

    void updateCustomerDisplay();

    void openCustomerDisplay();

    void tryOpenCustomerDisplayIfEnabled();

    void closeCustomerDisplay(bool userTurnedOff = false);

    bool isBistroMode() const;

    double orderDisplayTotalDue() const;

    void applyBistroPrecheckAfterService();

    void startNewOrderOnTableAfterBistroClose();

    void removeStaleOrderDishRows();

    void syncOrderDishWidgetsVisibility();

    void resetBistroOrderUi();

    void syncQtyPanelButtonsEnabled(bool appMenuOn, bool qtyOn);

    QJsonObject withBillRound(QJsonObject o) const;

    void setDishQty(std::function<double (WaiterDish)> getQty);

    void addDishToOrder(DishAItem *g, QDishButton *btn, bool scanned = false);

    QJsonArray catalogModificatorsForDish(int dishId) const;

    static bool dishCatalogHasRequiredModificators(const QJsonArray &catalog);

    void promptDishModificators(const QString &lineId, const QString &dishName,
                                const QJsonArray &catalog, const QJsonArray &preselected,
                                bool removeOnCancel);

    void removeUnprintedDishLine(const QString &lineId);

    void syncPackageParentButtons();

    void updateDatamatrixButton();

    void updateCountTimeButton();

    bool shouldAutoStartHourlyOnOpen() const;

    void startCountTime();

    QList<int> cashTenderSuggestions(double due) const;

    double paymentRemainDue() const;

    void updateCashTenderButtons();

    void configCashTenderButtons();

    void updateDebtHolderUi();

    void funcWithAuth(int permission, const QString &title, std::function<void(C5User*)> function);

protected slots:
    void parseOrder(const QJsonObject &jdoc);

    void handleOrderDishClick(const QString &id);

    void onPackageFillParentToggled(const QString &waiterLineId, bool checked);

    void setPaymentButtonChecked(bool checked);

    void timeout();

    void qrListResponse(const QJsonObject &obj);

    void handleStopList(const QJsonObject &obj);

    void restoreStoplistQtyResponse(const QJsonObject &jdoc);

    void addStopListResponse(const QJsonObject &jdoc);

    void on_btnExit_clicked();

    void on_btnVoid_clicked();

    void on_btnComment_clicked();

    void on_btnChangeMenu_clicked();

    void on_btnSearchInMenu_clicked();

    void on_btnPackage_clicked();

    void on_btnPrintService_clicked();

    void on_btnSit_clicked();

    void on_btnPrepaid_clicked();

    void on_btnDeliveryAmount_clicked();

    void on_btnChangeStaff_clicked();

    void on_btnDiscount_clicked();

    void on_btnTotal_clicked();

    void on_btnReceiptLanguage_clicked();

    void on_btnCloseOrder_clicked();

    void on_btnService_clicked();

    void on_btnStopListMode_clicked();

    void on_btnOrderComment_clicked();

    void on_btnPlus1_clicked();

    void on_btnMinus1_clicked();

    void on_btnAnyqty_clicked();

    void on_btnCloseCheckAll_clicked();

    void on_btnCheckAll_clicked();

    void on_btnUncheckAll_clicked();

    void on_btnReprintSelected_clicked();

    void on_btnGroupSelect_clicked();

    void on_btnRemoveSelected_clicked();

    void on_btnSetPrecent_clicked();

    void on_btnPartFavorite_clicked();

    void on_btnMenuHome_clicked();

    void on_btnPart1_clicked();

    void on_btnPart2_clicked();

    void on_btnPart3_clicked();

    void on_btnBackGroup_clicked();

    void on_btnShowHideRemoved_clicked(bool checked);

    void on_btnSetWholeAmount_clicked();

    void on_btnNumClear_clicked();

    void on_btnTransferDishes_clicked();

    void on_btnTransferTable_clicked();

    void on_btnReopenTable_clicked();

    void on_btnPrintClosedFiscal_clicked();

    void on_btnCopyUUID_clicked();

    void on_btnGuest_clicked();

    void on_btnDebtHolderClear_clicked();

    void on_btnPreorderDateTime_clicked();

    void on_btnActivatePreorder_pressed();

    void on_btnShowCustomerDisplay_clicked();

    void on_btnDatamatrix_clicked();

    void on_btnLast40Min_clicked();

    void on_btnCountTime_clicked();

signals:
    void orderDishClicked(QString);
};

DlgOrderBase *createDlgOrder(C5User *user, HallItem h, TableItem t,
                             const QVector<GoodsGroupItem*>* groups,
                             const QVector<DishAItem*>* dishes);

#endif // DLGORDERBASE_H
