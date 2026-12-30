
import ipaddress

from repositories import wifi_settings_repository


def get_settings(db):
    """Return the saved global Wi-Fi settings."""
    return wifi_settings_repository.get_settings(db)


def save_settings(db, data, admin_user_id):
    """Validate and save global college Wi-Fi settings."""

    # 1. Validate SSID
    ssid = data.get("authorized_wifi_ssid")

    if not isinstance(ssid, str) or not ssid.strip():
        raise ValueError("Valid Wi-Fi SSID is required")

    ssid = ssid.strip()

    if len(ssid) > 100:
        raise ValueError("Wi-Fi SSID cannot exceed 100 characters")

    # 2. Validate Gateway IP
    try:
        gateway = ipaddress.IPv4Address(data.get("gateway_ip"))
    except (ValueError, TypeError):
        raise ValueError("Invalid gateway IPv4 address")

    # 3. Validate Subnet Mask
    try:
        network = ipaddress.IPv4Network(
            f"0.0.0.0/{data.get('subnet_mask')}"
        )
    except (ValueError, TypeError):
        raise ValueError("Invalid subnet mask")

    # 4. Check gateway and subnet compatibility
    try:
        ipaddress.IPv4Network(
            f"{gateway}/{network.prefixlen}",
            strict=False
        )
    except ValueError:
        raise ValueError("Invalid gateway or subnet configuration")

    # 5. Prepare validated data
    settings_data = {
        "authorized_wifi_ssid": ssid,
        "gateway_ip": str(gateway),
        "subnet_mask": str(network.netmask)
    }

    # 6. Save settings
    return wifi_settings_repository.save_settings(
        db,
        settings_data,
        admin_user_id
    )
