# Main.gd
extends Node2D

# LÜTFEN INSPECTOR'DA DOLDURUN:
@export var all_plant_data: Array[Resource]

# YENİ: Toplam skoru/parayı tutar
@export var score: int = 0

const SEED_ITEM_SCENE = preload("res://scenes/SeedItem.tscn")

@onready var plot_control_panel: PlotControl = $UI_Layer/Root_UI/HUD_Panel/PlotControl

@onready var offer_panels: Array[PanelContainer] = [
	$UI_Layer/Root_UI/H_Main_Content/Right_Sidebar/VBox_Offers/PanelContainer,
	$UI_Layer/Root_UI/H_Main_Content/Right_Sidebar/VBox_Offers/PanelContainer2,
	$UI_Layer/Root_UI/H_Main_Content/Right_Sidebar/VBox_Offers/PanelContainer3,
]

func _ready():
	randomize()
	spawn_initial_offers()
	connect_plot_signals()

# ====================================================================
# TEKLİF MANTIĞI
# ====================================================================

func spawn_initial_offers():
	for panel in offer_panels:
		if panel.get_child_count() == 0:
			spawn_random_seed(panel)

func spawn_new_offer(empty_panel: PanelContainer):
	spawn_random_seed(empty_panel)

func spawn_random_seed(parent_panel: PanelContainer):
	if all_plant_data.is_empty():
		return
		
	var random_index = randi_range(0, all_plant_data.size() - 1)
	var selected_data: PlantData = all_plant_data[random_index] as PlantData
	
	var new_seed_item = SEED_ITEM_SCENE.instantiate() as SeedItem
	
	if new_seed_item.has_method("initialize_seed"):
		new_seed_item.initialize_seed(selected_data)
	
	parent_panel.add_child(new_seed_item)
	new_seed_item.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

# ====================================================================
# SİNYAL YÖNETİMİ
# ====================================================================

func connect_plot_signals():
	var grid_container = $UI_Layer/Root_UI/H_Main_Content/Growing_Area_Panel/GridContainer
	
	for i in range(grid_container.get_child_count()):
		var plot_node = grid_container.get_child(i)
		
		if plot_node is GrowingPlot:
			plot_node.plot_clicked.connect(on_plot_clicked)
			# YENİ HASAT SİNYALİ BAĞLANTISI
			if plot_node.has_signal("harvested"):
				plot_node.harvested.connect(on_plot_harvested)

func on_plot_clicked(plot_node: GrowingPlot):
	if plot_control_panel:
		plot_control_panel.setup(plot_node)

# YENİ: HASAT SİNYALİ İŞLEMCİSİ
func on_plot_harvested(value: int):
	score += value
	print("SKOR GÜNCELLENDİ: Kazanılan: " + str(value) + ". Toplam Skor: " + str(score))
