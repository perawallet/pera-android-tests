from robot.api.deco import keyword
from AppiumLibrary import AppiumLibrary

@keyword
def implicit_wait(seconds):
    """Sets the implicit wait duration for finding elements."""
    appium_lib = AppiumLibrary()
    appium_lib.set_appium_implicit_wait(f'{seconds}s')


# try:
#     from robot.libraries.BuiltIn import BuiltIn
#     from robot.libraries.BuiltIn import _Misc
#     import robot.api.logger as logger
#     from robot.api.deco import keyword
#     ROBOT = False
# except Exception:
#     ROBOT = False

# @keyword("IMPLICIT WAIT")
# def implicitWait(duration):
#      driver = BuiltIn().get_library_instance('AppiumLibrary')._current_application()
#      driver.implicitly_wait(duration)  # waits 5 seconds