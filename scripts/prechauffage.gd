class_name Prechauffage
extends Node3D
## Préchauffage au chargement (comme dans X Damage) : derrière un écran « Chargement », on affiche
## une fois, pendant quelques images, tout ce qui n'apparaît normalement qu'en pleine partie —
## effets (traçantes, impacts, explosion, fumée), butin, coffres et largages, tablettes, corps des
## bots, armes de chaque rareté et camouflage avec leurs viseurs, mur de la Brume, pluie, faisceau du
## phare, parachute — et les caractères de l'interface à toutes les tailles utilisées. Sans ça, la
## première apparition de chacun en partie (programme graphique à compiler, lettres à dessiner)
## peut figer le jeu un instant.

const IMAGES := 4
const CARACTERES := "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 ÉÈÀÂÊÎÔÛÇÙéèàâêîôûçùœ«»‹›°·×−—…€%/<>:;.,'!?+-=()[]"
const TAILLES := [13, 14, 15, 16, 17, 18, 19, 20, 22, 24, 26, 28, 30, 32, 34, 36, 48]


class Couverture:
	extends Control
	## Écran de chargement ; dessine aussi chaque caractère dans chaque police et taille (à peine
	## visible) pour que les lettres soient prêtes avant la partie.
	var polices: Array = []

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.12, 0.18))
		var f := ThemeDB.fallback_font
		draw_string(f, Vector2(0, size.y / 2), "Chargement…", HORIZONTAL_ALIGNMENT_CENTER, size.x, 32, Color(0.95, 0.8, 0.45))
		var y := 4.0
		for p in polices:
			for t in TAILLES:
				draw_string(p, Vector2(4, y + t), CARACTERES, HORIZONTAL_ALIGNMENT_LEFT, -1, t, Color(1, 1, 1, 0.02))
				y += 2.0


## Lance le préchauffage devant la caméra active, puis le retire. À attendre (await).
static func lancer(parent: Node, cam: Camera3D, joueur: Joueur = null) -> void:
	var p := Prechauffage.new()
	p._joueur = joueur
	parent.add_child(p)
	await p._run(cam)
	p.queue_free()


func _run(cam: Camera3D) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 120
	add_child(layer)
	var cover := Couverture.new()
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cover.polices = [ThemeDB.fallback_font]
	for f in ["titre", "gras", "texte"]:
		cover.polices.append(UIStyle.font(f))
	layer.add_child(cover)
	if cam:
		global_transform = cam.global_transform.translated_local(Vector3(0, 0, -4.0))
	_vitrine()
	for k in IMAGES:
		await get_tree().process_frame
	layer.queue_free()


## Une petite grille d'objets serrés devant la caméra.
var _n := 0
var _joueur: Joueur


func _place(n: Node3D, scale_k := 0.25) -> void:
	add_child(n)
	var col := _n % 8
	var row := _n / 8
	n.position = Vector3((col - 3.5) * 0.45, (row - 2.0) * 0.4, 0.0)
	n.scale = Vector3.ONE * scale_k
	_n += 1


func _sphere(m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radial_segments = 8
	sm.rings = 4
	mi.mesh = sm
	mi.material_override = m
	return mi


func _vitrine() -> void:
	# Traçante et impact.
	Fx.tracer(self, global_position + Vector3(-0.5, 0, 0), global_position + Vector3(0.5, 0, 0))
	Fx.impact(self, global_position, -global_basis.z)
	# Boule de feu (explosion) et fumée (fumigène, marques de largage).
	var fire := StandardMaterial3D.new()
	fire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fire.albedo_color = Color(1.0, 0.6, 0.2, 0.85)
	_place(_sphere(fire))
	var smoke := StandardMaterial3D.new()
	smoke.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke.albedo_color = Color(0.82, 0.83, 0.82, 0.5)
	smoke.roughness = 1.0
	smoke.cull_mode = BaseMaterial3D.CULL_DISABLED
	_place(_sphere(smoke))
	# Butin, de chaque rareté.
	for r in 4:
		_place(Butin.make_arme(Armes.nouvelle(["faucon", "vipere", "aiguille", "titan"][r], r, [])), 0.3)
	_place(Butin.make_munitions("fusil", 30), 0.3)
	_place(Butin.make_plaque(1), 0.3)
	_place(Butin.make_argent(500), 0.3)
	# Coffres : normal, largage de classe, ravitaillement aérien.
	for kind in ["", "largage", "aerien"]:
		var c := Coffre.new()
		if kind == "largage":
			c.largage = true
		elif kind == "aerien":
			c.aerien = true
		_place(c, 0.2)
	_place(Contrats.Tablette.new(), 0.3)
	# Corps d'un bot avec son arme.
	var bc := BotCorps.new()
	_place(bc, 0.2)
	bc._body.mesh = BotCorps._make(0, 0)
	bc._gun.mesh = BotCorps.gun_mesh("faucon")
	# Armes en main : chaque rareté, chaque camouflage, viseurs (verre, point rouge).
	var acc := ["point_rouge", "silencieux", "chargeur_etendu"]
	for r in 4:
		_place(GunShapes.build_model("faucon", Armes.materiaux(r), 1.0, acc), 0.5)
	for camo in ["sable", "foret", "marine", "tigre", "or"]:
		_place(GunShapes.build_model("vipere", Armes.materiaux(0, camo), 1.0, ["holo"]), 0.5)
	# Mur de la Brume.
	var wall := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.radial_segments = 8
	cm.rings = 1
	wall.mesh = cm
	var bm := ShaderMaterial.new()
	bm.shader = load("res://shaders/brume.gdshader")
	wall.material_override = bm
	_place(wall)
	# Pluie (gouttes face caméra) et faisceau du phare (lumière ajoutée).
	var rain := StandardMaterial3D.new()
	rain.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	rain.billboard_keep_scale = true
	rain.albedo_color = Color(0.8, 0.85, 0.95, 0.35)
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.material = rain
	q.mesh = qm
	_place(q)
	var beam := StandardMaterial3D.new()
	beam.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beam.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	beam.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.albedo_color = Color(1.0, 0.9, 0.6, 0.1)
	_place(_sphere(beam))
	# Parachute et avion : copies de ceux du joueur et de la partie, s'ils existent.
	if _joueur and _joueur.canopy:
		var cp := _joueur.canopy.duplicate() as Node3D
		cp.visible = true
		_place(cp, 0.1)
	var av := Avion.new()
	av.set_physics_process(false)
	_place(av, 0.02)
	av._build()
