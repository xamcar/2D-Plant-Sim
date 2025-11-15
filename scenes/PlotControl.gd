# PlotControl.gd
extends PanelContainer
class_name PlotControl

var current_plot: GrowingPlot # Ayarları yapılan GrowingPlot düğümünü tutar

# Düğüm referanslarınıza göre güncellediğinizden emin olun
@onready var plant_name_label = $MarginContainer/HBoxContainer/PlantLabel 
@onready var water_slider = $MarginContainer/HBoxContainer/HBoxContainer_Water/VBoxContainer_Water/WaterSlider
@onready var water_label = $MarginContainer/HBoxContainer/HBoxContainer_Water/VBoxContainer_Water/WaterLabel
@onready var water_icon = $MarginContainer/HBoxContainer/HBoxContainer_Water/IconWater
@onready var temp_slider = $MarginContainer/HBoxContainer/HBoxContainer_Temp/VBoxContainer_Temp/TempSlider
@onready var temp_label = $MarginContainer/HBoxContainer/HBoxContainer_Temp/VBoxContainer_Temp/TempLabel
@onready var temp_icon = $MarginContainer/HBoxContainer/HBoxContainer_Temp/IconTemp
# @onready var close_button (Buton kaldırıldığı için silinmiştir)

func _ready():
    # Sinyal bağlantıları
    water_slider.value_changed.connect(_on_water_slider_value_changed)
    temp_slider.value_changed.connect(_on_temp_slider_value_changed)
    
    # Input handling: Panel görünürken altındaki elemanların input'unu engeller
    mouse_filter = Control.MOUSE_FILTER_STOP
    
    # Başlangıçta gizli
    self.visible = false

# HUD panelini açmak ve verileri yüklemek için
func setup(plot: GrowingPlot):
    current_plot = plot
    
    # KRİTİK KONTROL: Eğer referanslar bulunamazsa, kod çöker.
    if plant_name_label == null or water_slider == null or temp_slider == null:
        print("KRİTİK HATA: HUD alt düğümleri (Slider/Label) bulunamadi.")
        return

    plant_name_label.text = "Bitki: " + plot.current_plant_data.plant_name

    # Slider'ları mevcut değerlere ayarla
    water_slider.value = plot.current_water_level
    temp_slider.value = plot.current_temp
    
    update_water_label(plot.current_water_level)
    update_temp_label(plot.current_temp)
    
    # HUD'ı görünür yap
    self.visible = true

func update_water_label(level: float):
    water_label.text = "Su: %d%%" % int(level * 100)

func update_temp_label(temp: float):
    temp_label.text = "Sıcaklık: %d°C" % int(temp)

# ====================================================================
# SLIDER OLAYLARI: Ayarları GrowingPlot'a geri gönderir
# ====================================================================

func _on_water_slider_value_changed(value):
    if current_plot:
        current_plot.set_water_level(value)
        update_water_label(value)

func _on_temp_slider_value_changed(value):
    if current_plot:
        current_plot.set_temperature(value)
        update_temp_label(value)

# Mouse click'leri tüket - panel görünürken altındaki elemanlara ulaşmasını engelle
func _gui_input(event):
    # Bu fonksiyonun override edilmesi mouse filter ile birlikte çalışır.
    if visible and event is InputEventMouseButton:
        get_viewport().set_input_as_handled()

# ESC tuşu ile paneli kapat
func _unhandled_input(event):
    if visible and event is InputEventKey:
        if event.pressed and event.keycode == KEY_ESCAPE:
            self.visible = false # Doğrudan visibility'yi false yapıyoruz
            get_viewport().set_input_as_handled()
