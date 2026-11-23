#pragma once

#include <QFrame>
#include <QResizeEvent>

namespace Ui
{
class C5CodeNameSelector;
}

class C5CodeNameSelector : public QFrame
{
    Q_OBJECT
    Q_PROPERTY(QString selectorName READ selectorName WRITE setSelectorName NOTIFY selectorNameChanged)
public:
    explicit C5CodeNameSelector(QWidget *parent = nullptr);

    ~C5CodeNameSelector();

    std::function<void(C5CodeNameSelector*)> selectorCallback;

    void setCodeAndName(int code, const QString &name);

    void setName(const QString &name);

    QString name() const;

    QString selectorName() const;

    void setSelectorName(const QString &s);

    void setNameWordWrap(bool wrap);

    void syncWrappedNameHeight();

    QPoint getPosition() const;

    int value();

protected:
    void resizeEvent(QResizeEvent *event) override;

private slots:
    void on_btnOpenSelector_clicked();

private:
    int wrappedNameWidth() const;

    Ui::C5CodeNameSelector* ui;

    QString mSelectorName;

    bool mNameWordWrap = false;

signals:
    void selectorNameChanged();
};
