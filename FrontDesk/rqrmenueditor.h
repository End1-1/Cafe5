#pragma once

#include "c5widget.h"
#include <QJsonArray>

class C5User;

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
};
