# GrowingPlot.gd
extends PanelContainer
class_name GrowingPlot

# ====================================================================
# DEĞİŞKEN TANIMLARI
# ====================================================================

signal plot_clicked(plot_node)
signal harvested(value) # YENİ HASAT SİNYALİ

var is_occupied: bool = false
var current_plant_data: PlantData = null
var current_water_level: float = 0.5
var current_temp: float = 25.0
var current_growth_progress: float = 0.0
var growth_tick_interval: float = 1.0

# ====================================================================
# DÜĞÜM REFERANSLARI (@onready)
# ====================================================================

@onready var plant_visual: TextureRect = find_child("PlantVisual")
@onready var growth_timer: Timer = $GrowthTimer

# ====================================================================
# BAŞLATMA VE BÜYÜME DÖNGÜSÜ
# ====================================================================

func _ready():
    growth_timer.timeout.connect(_on_growth_timer_timeout)

func _can_drop_data(_at_position: Vector2, data):
    return not is_occupied and data.type == "plant_seed"

func _drop_data(_at_position: Vector2, data):
    if data.type == "plant_seed":
        current_plant_data = data.data
        var source_seed_item = data.source_node
        is_occupied = true
        
        if plant_visual:
            plant_visual.texture = current_plant_data.texture_seed
            plant_visual.visible = true
        
        current_growth_progress = 0.0
        start_growth_cycle()
        
        if is_instance_valid(source_seed_item) and source_seed_item.has_method("remove_from_parent"):
            source_seed_item.remove_from_parent()
        
        get_tree().call_group("main_manager", "spawn_new_offer", source_seed_item.get_parent())
        
        print("Bitki Eklendi: " + current_plant_data.plant_name)

# ====================================================================
# Tıklama Olayı (HUD'ı Açar / Hasat Eder)
# ====================================================================

func _gui_input(event):
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
            if is_occupied:
                if current_growth_progress >= 1.0:
                    # --- HASAT İŞLEMİ ---
                    perform_harvest()
                    get_viewport().set_input_as_handled()
                    return # Kod burada biter
                    
                else:
                    # --- AYAR PANELİ (HUD) AÇMA ---
                    emit_signal("plot_clicked", self)
                    get_viewport().set_input_as_handled() # Click event'ini tüket

# ====================================================================
# BÜYÜME VE SAĞLIK KONTROLÜ MANTIĞI
# ====================================================================

func start_growth_cycle():
    if is_occupied and growth_timer.is_stopped():
        growth_timer.wait_time = growth_tick_interval
        growth_timer.start()

func _on_growth_timer_timeout():
    if not is_occupied:
        growth_timer.stop()
        return

    var health_multiplier = calculate_health_multiplier()
    var growth_amount = (growth_tick_interval / current_plant_data.growth_time) * health_multiplier
    
    current_growth_progress += growth_amount
    
    update_visual_stage(health_multiplier)
    
    if current_growth_progress >= 1.0:
        current_growth_progress = 1.0
        growth_timer.stop()
        print("Bitki Olgunlaştı: " + current_plant_data.plant_name)
    else:
        growth_timer.start()

func calculate_health_multiplier() -> float:
    var water_diff = abs(current_water_level - current_plant_data.water_need)
    var water_penalty = water_diff * 1.5
    
    var temp_diff = abs(current_temp - current_plant_data.ideal_temp)
    var temp_penalty = max(0.0, (temp_diff - 10.0) * 0.05)
    
    var final_health = 1.0 - water_penalty - temp_penalty
    
    return max(0.1, final_health)

func update_visual_stage(health_multiplier: float):
    # Sağlık durumuna göre renk modülasyonu
    if health_multiplier < 0.3:
        plant_visual.modulate = Color(0.55, 0.27, 0.09) 
    else:
        plant_visual.modulate = Color.WHITE 
    
# Bitki %99'a ulaştığında 3. aşama (Meyve) görseline geçer
    if current_growth_progress >= 0.99: 
        if current_plant_data.texture_fruit:
            plant_visual.texture = current_plant_data.texture_fruit
        else:
            plant_visual.texture = current_plant_data.texture_mature
            
    # %34 - %98 arası Gelişim aşaması
    elif current_growth_progress >= 0.34:
        plant_visual.texture = current_plant_data.texture_mature
        
    # %0 - %33 arası Tohum/Fide aşaması
    else:
        plant_visual.texture = current_plant_data.texture_seed

    # NOT: Bitkinin tam %100'de değil, %99'da görünmesini sağladık, 
    # çünkü %100'e ulaştığı an Timer durur ve Hasat başlar.

# ====================================================================
# HASAT FONKSİYONU
# ====================================================================

func perform_harvest():
    if current_plant_data == null:
        return

    # 1. Main.gd'ye kazanılan parayı gönder
    emit_signal("harvested", current_plant_data.harvest_value)

    # 2. Tarla durumunu sıfırla
    is_occupied = false
    current_plant_data = null
    current_growth_progress = 0.0
    
    # 3. Görseli sıfırla (Toprağı göster)
    if plant_visual:
        plant_visual.visible = false
        plant_visual.texture = null
        plant_visual.modulate = Color.WHITE

    growth_timer.stop()


# ====================================================================
# SU VE SICAKLIK AYARLARI (HUD'dan Çağrılır)
# ====================================================================

func set_water_level(level: float):
    current_water_level = clamp(level, 0.0, 1.0)

func set_temperature(temp: float):
    current_temp = temp
