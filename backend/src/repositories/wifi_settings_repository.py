
from models import WifiSetting
from datetime import datetime


def get_settings(db):
    """Get the global college Wi-Fi settings."""
    return db.query(WifiSetting).filter(
        WifiSetting.settings_id == 1
    ).first()


def save_settings(db, data, admin_user_id):
    """Create or update the global Wi-Fi settings."""

    settings = get_settings(db)
    current_time = datetime.now()

    if settings is None:
        settings = WifiSetting(
            settings_id=1,
            authorized_wifi_ssid=data["authorized_wifi_ssid"],
            gateway_ip=data["gateway_ip"],
            subnet_mask=data["subnet_mask"],
            configured_by=admin_user_id,
            configured_at=current_time,
            updated_at=current_time
        )

        db.add(settings)

    else:
        settings.authorized_wifi_ssid = data["authorized_wifi_ssid"]
        settings.gateway_ip = data["gateway_ip"]
        settings.subnet_mask = data["subnet_mask"]
        settings.configured_by = admin_user_id
        settings.updated_at = current_time

    db.commit()
    db.refresh(settings)

    return settings
