import base64
import os


def get_file_content_as_base64(file_path):
    """Reads a file and returns its content as a base64-encoded string."""
    if not os.path.exists(file_path):
        raise FileNotFoundError(f"File not found: {file_path}")

    with open(file_path, "rb") as f:
        return base64.b64encode(f.read()).decode("utf-8")
