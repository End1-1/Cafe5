#include "c5widget.h"
#include "c5message.h"
#include <QCoreApplication>
#include <QEvent>
#include <QKeyEvent>
#include <QTimer>
#include <QUuid>

C5Widget::C5Widget(QWidget *parent) :
    QWidget(parent)
{
    fToolBar = nullptr;
    fFocusNextChild = true;
    fWindowUuid = QUuid::createUuid().toString();
    fHttp = new NInterface(this);
}

C5Widget::~C5Widget()
{
    fHttp->deleteLater();
}

QIcon C5Widget::icon()
{
    if(!fIconName.isEmpty()) {
        fIcon = QIcon(fIconName);
    }

    return fIcon;
}

QString C5Widget::label()
{
    return fLabel;
}

void C5Widget::postProcess()
{
}

QToolBar* C5Widget::toolBar()
{
    createToolBar();
    return fToolBar;
}

bool C5Widget::createToolBar()
{
    if(!fToolBar) {
        fToolBar = new QToolBar();
        fToolBar->setToolButtonStyle(Qt::ToolButtonTextUnderIcon);
        return true;
    }

    return true;
}

QToolBar* C5Widget::createStandartToolbar(const QList<ToolBarButtons>& btn)
{
    if(createToolBar()) {
        if(btn.contains(ToolBarButtons::tbNew)) {
            fToolBar->addAction(QIcon(":/new.png"), tr("New"), this, SLOT(newRow()));
        }

        if(btn.contains(ToolBarButtons::tbEdit)) {
            fToolBar->addAction(QIcon(":/edit.png"), tr("Edit"), this, SLOT(editRow()));
        }

        if(btn.contains(ToolBarButtons::tbDelete)) {
            fToolBar->addAction(QIcon(":/delete.png"), tr("Remove"), this, SLOT(removeRow()));
        }

        if(btn.contains(ToolBarButtons::tbSave)) {
            fToolBar->addAction(QIcon(":/save.png"), tr("Save\nchanges"), this, SLOT(saveDataChanges()));
        }

        if(btn.contains(ToolBarButtons::tbFilter)) {
            auto *a = fToolBar->addAction(QIcon(":/filter_set.png"), tr("Search by\nparameters"), this,
                                          SLOT(setSearchParameters()));
            a->setProperty("filter", true);
        }

        if(btn.contains(ToolBarButtons::tbClearFilter)) {
            fToolBar->addAction(QIcon(":/filter_clear.png"), tr("Clear\nfilter"), this, SLOT(clearFilter()));
        }

        if(btn.contains(ToolBarButtons::tbRefresh)) {
            fToolBar->addAction(QIcon(":/refresh.png"), tr("Refresh"), this, SLOT(refreshData()));
        }

        if(btn.contains(ToolBarButtons::tbPrint)) {
            fToolBar->addAction(QIcon(":/print.png"), tr("Print"), this, SLOT(print()));
        }

        if(btn.contains(ToolBarButtons::tbExcel)) {
            fToolBar->addAction(QIcon(":/excel.png"), tr("Export to\nMS Excel"), this, SLOT(exportToExcel()));
        }
    }

    return fToolBar;
}

void C5Widget::nextChild()
{
}

void C5Widget::print()
{
}

QWidget* C5Widget::widget()
{
    return nullptr;
}

void C5Widget::hotKey(const QString &key)
{
    Q_UNUSED(key);
}

void C5Widget::selectorCallback(int row, const QJsonArray &values)
{
    Q_UNUSED(values);
    Q_UNUSED(row);
}

bool C5Widget::event(QEvent *event)
{
    if(event->type() == QEvent::KeyRelease) {
        QKeyEvent *ke = static_cast<QKeyEvent*>(event);

        switch(ke->key()) {
        case Qt::Key_Enter:
        case Qt::Key_Return:
            if(ke->modifiers() &Qt::ControlModifier) {
                break;
            } else {
                if(fFocusNextChild) {
                    focusNextChild();
                } else {
                    nextChild();
                }

                return true;
            }
        }
    }

    return QWidget::event(event);
}

bool C5Widget::allowChangeDatabase()
{
    return true;
}

bool C5Widget::confirmTabClose()
{
    return true;
}

bool C5Widget::confirmApplicationClose()
{
    return true;
}

bool C5Widget::parseBroadcastMessage(int what, const QString &msg, QString &replystr)
{
    Q_UNUSED(what);
    Q_UNUSED(msg);
    Q_UNUSED(replystr);
    return true;
}

bool C5Widget::reportHandler(const QString &handleId, const QVariant &data)
{
    Q_UNUSED(handleId);
    Q_UNUSED(data);
    return true;
}

void C5Widget::updateRequired(const QString &msg, const QString &appName, const QString &newVersion)
{
    const QString question = (msg.isEmpty()
                                  ? tr("A new version of the application is required.")
                                  : msg)
                             + QStringLiteral("<br><br>")
                             + tr("To continue you must update. Update now?");
    if (C5Message::question(question) != QDialog::Accepted) {
        QTimer::singleShot(0, qApp, [] { QCoreApplication::exit(0); });
        return;
    }
    if (!C5Message::tryStartUpdater(appName, newVersion)) {
        C5Message::info(tr("Could not start the updater. Reinstall the application or run the setup from picasso.am."));
        QTimer::singleShot(0, qApp, [] { QCoreApplication::exit(0); });
        return;
    }
    // Give the detached host time to leave the process job before we tear down.
    QTimer::singleShot(800, qApp, [] { QCoreApplication::exit(0); });
}
