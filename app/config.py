import os
import dotenv

dotenv.load_dotenv()


def get_required_env(key: str) -> str:
    value = os.getenv(key)
    if not value or not value.strip():
        raise ValueError(f"Environment variable '{key}' is required but not set.")
    return value


DB_SERVER = get_required_env("DB_SERVER")
DB_NAME = get_required_env("DB_NAME")
DB_DRIVER = get_required_env("DB_DRIVER")
DB_TRUSTED_CONNECTION = get_required_env("DB_TRUSTED_CONNECTION")