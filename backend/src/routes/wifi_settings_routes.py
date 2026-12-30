
from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy.orm import Session

from database import get_db
from dependencies.auth_dependency import get_current_admin
from services import wifi_settings_service
from .common import to_dict


router = APIRouter(
    prefix="/wifi_settings",
    tags=["Wi-Fi Settings"],
    dependencies=[Depends(get_current_admin)]
)


class WifiSettingsRequest(BaseModel):
    authorized_wifi_ssid: str = Field(..., min_length=1, max_length=100)
    gateway_ip: str = Field(..., min_length=1, max_length=45)
    subnet_mask: str = Field(..., min_length=1, max_length=45)


# Get saved global Wi-Fi settings
@router.get("/")
def get_wifi_settings(db: Session = Depends(get_db)):
    settings = wifi_settings_service.get_settings(db)

    if settings is None:
        return {
            "configured": False,
            "message": "College Wi-Fi settings are not configured yet"
        }

    return {
        "configured": True,
        "settings": to_dict(settings)
    }


# Create or update global Wi-Fi settings
@router.put("/")
def save_wifi_settings(
    data: WifiSettingsRequest,
    db: Session = Depends(get_db),
    current_admin=Depends(get_current_admin)
):
    try:
        settings = wifi_settings_service.save_settings(
            db,
            data.model_dump(),
            current_admin.user_id
        )

        return {
            "message": "College Wi-Fi settings saved successfully",
            "settings": to_dict(settings)
        }

    except ValueError as error:
        raise HTTPException(
            status_code=400,
            detail=str(error)
        )

    except Exception as error:
        db.rollback()
        print("WIFI SETTINGS ERROR:", error)

        raise HTTPException(
            status_code=500,
            detail="Could not save Wi-Fi settings"
        )
