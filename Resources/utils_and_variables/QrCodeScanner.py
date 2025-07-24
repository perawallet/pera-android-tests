# import os
# from pyzbar.pyzbar import decode
# from PIL import Image
# import cv2

# # Ensure M1/M2 library path is set
# os.environ['DYLD_LIBRARY_PATH'] = '/opt/homebrew/lib'

# class QrCodeScanner:
#     """QR Code Scanner Keywords for Robot Framework"""
    
#     ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
#     def scan_qr_from_file(self, image_path):
#         """Scan QR code from image file
        
#         Example:
#         | ${result}= | Scan Qr From File | /path/to/qr.png |
#         """
#         try:
#             # Try with PIL first
#             img = Image.open(image_path)
#             decoded = decode(img)
            
#             if not decoded:
#                 # Fallback to OpenCV if PIL doesn't work
#                 img = cv2.imread(image_path)
#                 decoded = decode(img)
            
#             if decoded:
#                 return decoded[0].data.decode('utf-8')
#             raise Exception("No QR code found in image")
#         except Exception as e:
#             raise Exception(f"QR scan failed: {str(e)}")
import os
from pyzbar.pyzbar import decode
from PIL import Image
import cv2
import base64
import io
import base64

os.environ['DYLD_LIBRARY_PATH'] = '/opt/homebrew/lib'

class QrCodeScanner:
    ROBOT_LIBRARY_SCOPE = 'GLOBAL'
    
    def scan_qr_from_file(self, image_path):
        """Scan QR code from image file with multiple fallbacks"""
        try:
            # Try with PIL first
            img = Image.open(image_path)
            decoded = decode(img)
            
            if not decoded:
                # Fallback to OpenCV if PIL fails
                img = cv2.imread(image_path)
                decoded = decode(img)
            
            if decoded:
                return decoded[0].data.decode('utf-8')
            raise Exception("No QR code found in image")
        except Exception as e:
            raise Exception(f"QR scan failed: {str(e)}")
    
    def scan_qr_from_base64(self, base64_image):
        """Scan QR code from base64 encoded image"""
        try:
            img_data = base64.b64decode(base64_image)
            img = Image.open(io.BytesIO(img_data))
            decoded = decode(img)
            return decoded[0].data.decode('utf-8') if decoded else None
        except Exception as e:
            raise Exception(f"Base64 QR scan failed: {str(e)}")
        
    def get_image_base64(image_path):
        """Get base64 encoded image data"""
        with open(image_path, "rb") as image_file:
            return base64.b64encode(image_file.read()).decode('ascii')    


        