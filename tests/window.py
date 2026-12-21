"""Run from the checkout with QT_QPA_PLATFORM=offscreen and assets installed."""
import runpy
from PyQt6.QtWidgets import QApplication, QPushButton, QLabel


def check():
    app = QApplication.instance()
    app.processEvents()
    window, = [w for w in app.topLevelWidgets() if w.isVisible()]
    assert window.windowTitle() == "NEXORA Welcome Center"
    assert len(window.findChildren(QPushButton)) == 8
    assert not window.findChildren(QLabel)[0].pixmap().isNull()
    assert any("GiB RAM" in label.text() for label in window.findChildren(QLabel))
    print("Qt OK")
    return 0


QApplication.exec = staticmethod(check)
runpy.run_path("apps/nexora-welcome", run_name="__main__")
