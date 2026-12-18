#pragma once

#include "c5widget.h"
#include <QJsonArray>
#include <QJsonObject>
#include <QPixmap>
#include <QVector>
#include <functional>

class C5User;
class QListWidgetItem;
class QNetworkAccessManager;
class QNetworkReply;

namespace Ui
{
class RQrMenuEditor;
}

class RQrMenuEditor : public C5Widget
{
    Q_OBJECT

public:
    explicit RQrMenuEditor(C5User *user, const QString &label, QIcon icon, QWidget *parent = nullptr);
    ~RQrMenuEditor() override;

private slots:
    void reloadAll();
    void reloadSections();
    void reloadBlocks();
    void reloadGroups();
    void reloadSource();
    void reloadPublished();
    void reloadSettings();
    void saveSettings();
    void addSelected();
    void removeSelected();
    void changePhoto();
    void clearPhoto();
    void viewPhoto();
    void openSelectedGoods();
    void createNewGoods();
    void addSection();
    void removeSection();
    void onSectionNumEditingFinished();
    void onSectionNameHyEditingFinished();
    void onSectionNameRuEditingFinished();
    void onSectionNameEnEditingFinished();
    void onSectionOrderEditingFinished();
    void onSectionEnabledToggled(bool checked);
    void onSectionShowInMenuToggled(bool checked);
    void saveSectionRow(int sectionId);
    void addBlock();
    void removeBlock();
    void moveSelectedBlocksToSection();
    void onBlockSectionFilterChanged(int index);
    void onBlocksSelectionChanged();
    void onBlockTypeChanged(int index);
    void onBlockNameHyEditingFinished();
    void onBlockNameRuEditingFinished();
    void onBlockNameEnEditingFinished();
    void onBlockSectionChanged(int index);
    void onBlockOrderEditingFinished();
    void onBlockColumnsEditingFinished();
    void onBlockShowBulletsToggled(bool checked);
    void onBlockPriceModeChanged(int index);
    void saveBlockRow(int blockId);
    void addBlockDish();
    void addBlockHeader();
    void addBlockText();
    void addBlockPrice();
    void removeBlockItem();
    void moveBlockItemUp();
    void moveBlockItemDown();
    void onBlockItemNameHyEditingFinished();
    void onBlockItemQueueEditingFinished();
    void onBlockItemPriceModeChanged(int index);
    void onBlockItemPriceEditingFinished();
    void onBlockItemPriceEditingFinishedFor(int itemId);
    void saveBlockItemRow(int itemId);
    void onPublishedSelectionChanged();
    void onPublishedContextMenu(const QPoint &pos);
    void onMenuChanged(int index);
    void onGroupLayoutToggled(bool checked);
    void onGroupOrderEditingFinished();
    void onGroupSectionChanged(int index);
    void onDishOrderEditingFinished();
    void onSourceGroupFilterChanged(int index);
    void onPublishedGroupFilterChanged(int index);
    void onSourceSearchChanged(const QString &text);
    void onPublishedSearchChanged(const QString &text);
    void onPublishedCellDoubleClicked(int row, int column);
    void onBlockItemCellDoubleClicked(int row, int column);
    void reloadWebsalePreview();
    void onWebsaleLangChanged(int index);
    void onWebsaleGroupChanged(int index);
    void onWebsaleSearchChanged(const QString &text);
    void onWebsaleScroll(int value);
    void onWebsaleItemClicked(QListWidgetItem *item);
    void onMainTabChanged(int index);
    void onWebsaleImageFinished();
    void onWebsaleCartClear();
    void onWebsaleCartRemove();
    void onWebsalePlaceOrder();
    void onWebsaleCartCellChanged(int row, int column);
    void onWebsaleLoadClicked();

private:
    void buildUi();
    int currentMenuId() const;
    int sourceGroupFilter() const;
    int publishedGroupFilter() const;
    int blockSectionFilter() const;
    int selectedBlockId() const;
    QList<int> selectedBlockIds() const;
    void applyBlockSectionFilter(int sectionId);
    bool pickTargetSection(int *sectionIdOut, QString *sectionLabelOut = nullptr);
    void moveBlocksToSection(const QList<int> &blockIds, int sectionId);
    QString sourceSearchText() const;
    QString publishedSearchText() const;
    QString groupLayout(int groupId) const;
    static bool textMatchesSearch(const QString &haystack, const QString &needle);
    void fillGroupFilters();
    void fillBlockSectionFilter();
    void fillSourceList();
    void fillPublishedList();
    void fillSectionsTable();
    void fillBlocksTable();
    void fillBlockItemsTable(int blockId);
    void fillGroupsTable();
    void setStatus(const QString &text);
    void clearPreview();
    void showPreview(const QByteArray &jpegBytes);
    void loadPreviewForSelection(bool fullSizeDialog);
    QList<int> selectedSourceRows() const;
    QList<int> selectedPublishedRows() const;
    int publishedQrId(int row) const;
    int publishedDishId(int row) const;
    int nextSectionNum() const;
    QJsonObject blockById(int blockId) const;
    int selectedBlockItemId() const;
    void moveBlockItem(int delta);
    void selectBlockItemId(int itemId);
    void fillWebsaleGroupFilter();
    void fillWebsaleGrid();
    void appendWebsalePage();
    void updateWebsaleMeta();
    void loadVisibleWebsaleImages();
    void requestWebsaleImage(QListWidgetItem *item, bool fullSize);
    QString websaleGoodsName(const QJsonObject &g) const;
    QString websaleGroupName(int groupId) const;
    QString websaleLangCode() const;
    int websaleGroupFilter() const;
    QString websaleSearchText() const;
    QString websaleHostInput() const;
    QString websaleBearerInput() const;
    QString websaleOrigin() const;
    QString mediaAbsoluteUrl(const QString &path) const;
    void addWebsaleToCart(const QJsonObject &goods, double qty = 1.0);
    void refreshWebsaleCartUi();
    double websaleCartTotal() const;
    double websaleUnitPrice(const QJsonObject &g) const;
    void ensureWebsaleHostDefault();
    void ensureWebsaleBearerDefault();
    void requestWebsaleTokenForCurrentDb();
    bool websaleHostIsCurrentConnection() const;
    void websaleApiPost(const QString &path, const QJsonObject &body,
                        const std::function<void(const QJsonObject &)> &ok,
                        const std::function<void(const QString &)> &fail);

    struct WebsaleCartLine {
        int id = 0;
        QString sku;
        QString name;
        double price = 0;
        double qty = 0;
    };

    Ui::RQrMenuEditor *ui = nullptr;
    C5User *mUser = nullptr;
    QJsonArray mSourceDishes;
    QJsonArray mPublished;
    QJsonArray mGroups;
    QJsonArray mSections;
    QJsonArray mBlocks;
    bool mGroupsBusy = false;
    bool mSectionsBusy = false;
    bool mBlocksBusy = false;
    bool mBlockItemsBusy = false;
    bool mPublishedBusy = false;
    int mPreviewRequestId = 0;
    int mSelectedBlockId = 0;
    QJsonArray mWebsaleGroups;
    QJsonArray mWebsaleGoods;
    QVector<QJsonObject> mWebsaleFiltered;
    int mWebsaleShown = 0;
    int mWebsalePhotoLinks = 0;
    int mWebsalePhotoOk = 0;
    int mWebsaleStore = 0;
    int mWebsaleGen = 0;
    int mWebsaleInflight = 0;
    bool mWebsaleLoaded = false;
    QNetworkAccessManager *mWebsaleNam = nullptr;
    QPixmap mWebsalePlaceholder;
    QVector<WebsaleCartLine> mWebsaleCart;
    bool mWebsaleCartBusy = false;
};
