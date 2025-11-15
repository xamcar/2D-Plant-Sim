# PlantData.gd
extends Resource
class_name PlantData

@export var plant_name: String = "Yeni Bitki"
@export var growth_time: float = 10.0 # Büyüme süresi (saniye)
@export var water_need: float = 0.8   # 0.0 ile 1.0 arası ideal su seviyesi
@export var ideal_temp: float = 25.0  # İdeal sıcaklık (Celcius)
@export var current_stage: int = 0    # 0: Tohum, 1: Fide, 2: Olgun
@export var texture_seed: Texture2D    # Tohum/Fide görseli (Stage 1: 0-33%)
@export var harvest_value: int = 10 # Bu bitkiden kazanılacak puan/para
@export var texture_mature: Texture2D  # Gelişim görseli (Stage 2: 34-66%)
@export var texture_fruit: Texture2D   # Meyve görseli (Stage 3: 67-100%)
