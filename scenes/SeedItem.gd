# SeedItem.gd
extends PanelContainer # Sahne kök düğümü tipine göre miras alınır
class_name SeedItem     # Main.gd'deki tip kontrolü için zorunludur

# Bitki verisini tutacak değişken (Inspector'da atanan .tres dosyası)
var plant_data: PlantData
var is_dragging: bool = false

# Sürükleme sırasında görünmesi için geçici görsel nesnesi
var drag_texture: TextureRect

# Alt düğümlere manuel erişim değişkenleri
var plant_visual: TextureRect
var plant_label: Label

# ====================================================================
# BAŞLATMA FONKSİYONU (Main.gd'den çağrılır)
# ====================================================================

func initialize_seed(data: PlantData):
	# Düğümleri Manuel Olarak Bulma (En güvenli yöntem)
	# Bu, @onready hatalarını önler.
	plant_visual = find_child("TextureRect")
	plant_label = find_child("Label")

	# Güvenlik kontrolü (Eğer düğüm adı yanlışsa hatayı önler)
	if plant_label == null or plant_visual == null:
		print("KRİTİK HATA: SeedItem sahnesinde 'Label' veya 'TextureRect' düğümleri bulunamadı.")
		return

	# Gelen veriyi kaydedin
	plant_data = data
	
	# 1. Görsel ve Etiket Güncelleme
	plant_label.text = plant_data.plant_name
	plant_visual.texture = plant_data.texture_seed
	
	# 2. Sürükleme Önizlemesi için görseli hazırlama
	drag_texture = TextureRect.new()
	drag_texture.texture = plant_data.texture_seed
	# Boyut ayarları
	drag_texture.custom_minimum_size = Vector2(50, 50)
	drag_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Sürükleme görseli olduğu için mouse olaylarını görmezden gelmeli
	drag_texture.mouse_filter = MOUSE_FILTER_IGNORE

# ====================================================================
# SÜRÜKLEME (DRAG) MEKANİĞİ
# ====================================================================

# Oyuncu bu düğümü sürüklemeye başladığında (Mouse tıklaması ile) çağrılır
func _get_drag_data(_at_position: Vector2):
	# Eğer bitki verisi yoksa sürüklemeyi engelle
	if plant_data == null:
		return null
		
	is_dragging = true
	
	# Sürüklenen veriyi (DATA) ayarlama. Bu veri, Bırakma (Drop) alanına gidecek.
	var data = { 
		"type": "plant_seed", 
		"data": plant_data,         # Hangi PlantData olduğunu bildirir
		"source_node": self         # Başarılı bırakma sonrası bu düğümü silmek için referans
	}
	
	# Sürükleme sırasında imlecin altında görünen görseli ayarla
	var preview = drag_texture.duplicate()
	set_drag_preview(preview)
	
	return data

# Sürükleme işlemi bittiğinde (Mouse bırakıldığında) çağrılır
func _notification(what):
	# NOTIFICATION_DRAG_END, sürükleme bittiğinde çağrılır.
	if what == NOTIFICATION_DRAG_END:
		is_dragging = false

# Başarılı bir şekilde ekildiğinde çağrılıp kendini silmesi için
func remove_from_parent():
	if is_instance_valid(self):
		queue_free()
