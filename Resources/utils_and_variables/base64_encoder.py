import base64
import os

# --- DEBUGGING LINE ---
print("DEBUG: base64_encoder.py is loaded and running!")

def encode_file_to_base64_string(file_path):
    """
    Reads the content of a file and returns it as a base64 encoded string.
    """
    if not os.path.exists(file_path):
        raise FileNotFoundError(f"File not found at: {file_path}")

    with open(file_path, 'rb') as f:
        file_bytes = f.read()

    base64_bytes = base64.b64encode(file_bytes)
    base64_string_decoded = base64_bytes.decode('utf-8')

    # --- ULTIMATE TYPE CONVERSION DEBUG ---
    final_string_output = str(base64_string_decoded)
    
    # --- DEBUGGING LINES ---
    print(f"DEBUG: Inside encoder: type(base64_bytes) = {type(base64_bytes)}")
    print(f"DEBUG: Inside encoder: type(base64_string_decoded) = {type(base64_string_decoded)}")
    print(f"DEBUG: Inside encoder: type(final_string_output) = {type(final_string_output)}")
    print(f"DEBUG: Inside encoder: Content (first 50) = {final_string_output[:50]}")
    
    return final_string_output