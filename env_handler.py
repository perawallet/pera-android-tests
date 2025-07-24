import os
from pathlib import Path

def get_variables():
    env_path = Path(__file__).parent / '.env'
    if env_path.exists():
        from dotenv import load_dotenv
        load_dotenv(env_path)
    
    # Get ALL variables with these prefixes
    return {
        k: v for k, v in os.environ.items()
        if k.startswith(('MNEMONIC_', 'ACCOUNT_', 'REKEYED_', 'RESCAN_'))
    }

# import os
# import sys
# from pathlib import Path

# def get_robot_vars():
#     """Dynamically loads ALL .env variables for Robot Framework"""
#     env_path = Path(__file__).parent / '.env'
    
#     if env_path.exists():
#         from dotenv import load_dotenv
#         load_dotenv(env_path, override=True)
    
#     # Get ALL environment variables prefixed with MNEMONIC/ACCOUNT
#     return {k: v for k, v in os.environ.items() 
#             if k.startswith(('MNEMONIC_', 'ACCOUNT_', 'RESCAN_', 'REKEYED_'))}

# if __name__ == "__main__":
#     # Debug output
#     print("Loaded variables:", json.dumps(get_robot_vars(), indent=2))

# #!/usr/bin/env python3
# import os
# from pathlib import Path

# # 1. Automatically find .env in parent directories
# env_path = Path(__file__).parent.parent / '.env'
# if env_path.exists():
#     from dotenv import load_dotenv
#     load_dotenv(env_path)

# # 2. Get ALL variables starting with these prefixes
# variables = {
#     k: v for k, v in os.environ.items() 
#     if k.startswith(('MNEMONIC_', 'ACCOUNT_', 'REKEYED_', 'RESCAN_'))
# }

# # 3. Debug output
# print("✅ Loaded variables:", list(variables.keys()))