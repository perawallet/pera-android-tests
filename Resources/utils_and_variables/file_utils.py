import base64
import os

def get_file_content_as_base64(file_path):
    """
    Reads the content of a file and returns it as a base64 encoded string.
    """
    if not os.path.exists(file_path):
        raise FileNotFoundError(f"File not found at: {file_path}")

    with open(file_path, 'rb') as f:
        file_bytes = f.read()

    base64_bytes = base64.b64encode(file_bytes)
    base64_string = base64_bytes.decode('utf-8')

    return str(base64_string)