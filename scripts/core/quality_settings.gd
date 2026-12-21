extends Node
class_name QualitySettings

const PROFILES := {
    "LOW": {"shadow": false, "view_distance": 70.0, "foliage": 0.35, "fx": false, "fps": 30},
    "MEDIUM": {"shadow": true, "view_distance": 110.0, "foliage": 0.55, "fx": false, "fps": 60},
    "HIGH": {"shadow": true, "view_distance": 170.0, "foliage": 0.75, "fx": true, "fps": 60},
    "ULTRA": {"shadow": true, "view_distance": 240.0, "foliage": 1.0, "fx": true, "fps": 60},
    "EXTREME": {"shadow": true, "view_distance": 320.0, "foliage": 1.0, "fx": true, "fps": 120}
}

static func apply_profile(name: String, device_score: float = 1.0) -> Dictionary:
    var chosen := name
    if name in ["ULTRA", "EXTREME"] and device_score < 0.65: chosen = "HIGH"
    var settings: Dictionary = PROFILES.get(chosen, PROFILES.ULTRA).duplicate(true)
    Engine.max_fps = int(settings.fps)
    return settings
