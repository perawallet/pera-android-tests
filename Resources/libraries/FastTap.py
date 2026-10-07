"""Rapid repeated taps delivered in ONE Appium round trip.

Why this exists
---------------
Some app behaviour is gated on taps arriving within a time window. The debug-tools unlock in
Settings is the live example: `AppVersion.tsx` sets

    const REQUIRED_TAPS = 10
    const TAP_TIMEOUT   = 1000   // ms; a longer gap RESETS the counter to 1

A Robot loop of `Click Element` or `Tap With Positions` cannot satisfy that against a remote grid,
because every keyword is its own HTTP round trip to the device. Measured on BrowserStack
(Samsung Galaxy S24, 2026-10-07): each tap took 0.73s-1.94s, and 2 of 10 gaps exceeded a second.
Two resets are enough that the counter never reaches 10, so the unlock could never fire no matter
how many times the suite retried. The same sequence works first time on a local emulator, where the
round trip is ~50ms -- which is exactly the trap: this is a harness-latency problem that looks like
an app problem and passes locally.

W3C Actions let a whole gesture sequence be described once and executed on the device, so the
inter-tap interval is set by the DEVICE, not by the network.

Usage:
|  Library  ../libraries/FastTap.py
|  Rapid Tap  ${x}  ${y}  taps=10  interval_ms=120
"""

from AppiumLibrary import AppiumLibrary
from robot.api.deco import keyword
from robot.libraries.BuiltIn import BuiltIn
from selenium.webdriver.common.actions.action_builder import ActionBuilder
from selenium.webdriver.common.actions.pointer_input import PointerInput
from selenium.webdriver.common.actions import interaction


class FastTap:
    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def _driver(self):
        # AppiumLibrary keeps the live driver on its cache; reaching for it is the only way to
        # issue a raw W3C action, which the library does not expose as a keyword.
        lib = BuiltIn().get_library_instance("AppiumLibrary")
        if not isinstance(lib, AppiumLibrary):  # pragma: no cover - defensive
            raise RuntimeError("AppiumLibrary instance not available")
        return lib._current_application()

    @keyword("Rapid Tap")
    def rapid_tap(self, x, y, taps=10, interval_ms=120):
        """Tap (x, y) `taps` times with `interval_ms` between taps, in a single round trip.

        interval_ms is the ON-DEVICE gap. Keep it comfortably under whatever window the app
        enforces; 120ms against a 1000ms window leaves room for scheduler jitter without being so
        fast that the view coalesces the touches.
        """
        x, y = int(x), int(y)
        taps, interval_ms = int(taps), int(interval_ms)
        driver = self._driver()
        finger = PointerInput(interaction.POINTER_TOUCH, "finger")
        actions = ActionBuilder(driver, mouse=finger)
        actions.pointer_action.move_to_location(x, y)
        for _ in range(taps):
            actions.pointer_action.pointer_down()
            actions.pointer_action.pause(0.04)
            actions.pointer_action.pointer_up()
            actions.pointer_action.pause(interval_ms / 1000.0)
        actions.perform()
        return taps
