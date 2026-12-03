#!/usr/bin/env python3
"""Ocupa el nombre DBus de KRunner para que escribir en el escritorio abra el buscador.

Plasma manda a org.kde.krunner lo que se teclea con el escritorio enfocado; aquí se
reemite como señal, que es lo que el widget puede escuchar desde QML.
"""
import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib

NAME = "org.kde.krunner"
APP = "org.kde.krunner.App"
SIGNALS = "hatsune.runner.Keys"


class App(dbus.service.Object):
    @dbus.service.method(APP, in_signature="s")
    def query(self, term):
        self.Typed(term)

    @dbus.service.method(APP)
    def display(self):
        self.Typed("")

    @dbus.service.method(APP)
    def toggleDisplay(self):
        self.Typed("")

    @dbus.service.signal(SIGNALS, signature="s")
    def Typed(self, term):
        pass


DBusGMainLoop(set_as_default=True)
bus = dbus.SessionBus()
name = dbus.service.BusName(NAME, bus, do_not_queue=True)
app = App(bus, "/App")
GLib.MainLoop().run()
