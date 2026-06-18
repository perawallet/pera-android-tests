from robot.api.deco import keyword
from robot.libraries.BuiltIn import BuiltIn


@keyword
def test_status(status, message):
    """Marks the current test status (PASSED/FAILED) with a message."""
    BuiltIn().set_test_status(status, message)
