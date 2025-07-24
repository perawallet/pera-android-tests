from robot.api.deco import keyword
from robot.libraries.BuiltIn import BuiltIn

@keyword
def test_status(status, message):
    """Marks the current test status (PASSED/FAILED) with a message."""
    BuiltIn().set_test_status(status, message)


# @keyword("TEST STATUS")
# def testStatus(status, reason):
#      driver = BuiltIn().get_library_instance('AppiumLibrary')._current_application()
#      driver.execute_script('browserstack_executor: {"action": "setSessionStatus", "arguments": {"status":"'+status+'", "reason": "'+reason+'"}}')
