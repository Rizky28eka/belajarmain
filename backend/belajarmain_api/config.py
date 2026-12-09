from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "Belajarmain API"
    environment: str = "development"


def get_settings() -> Settings:
    return Settings()
