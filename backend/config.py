from functools import lru_cache
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Runtime configuration loaded strictly from environment variables."""

    app_name: str = "KURAL API"
    app_env: str = "development"
    log_level: str = "INFO"

    supabase_url: str = ""
    supabase_publishable_key: str = ""
    supabase_secret_key: str = ""
    supabase_jwt_audience: str = "authenticated"
    database_url: str = ""

    asr_provider: str = "mock"
    tts_provider: str = "mock"
    llm_provider: str = "mock"

    gemini_api_key: str = ""
    sarvam_api_key: str = ""
    openai_api_key: str = ""
    bhashini_user_id: str = ""
    bhashini_ulca_api_key: str = ""

    cors_origins: str = "http://localhost:3000,http://localhost:3001"

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def cors_origin_list(self) -> list[str]:
        return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()
