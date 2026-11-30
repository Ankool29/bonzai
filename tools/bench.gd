extends SceneTree
## Banc d'essai sans écran (audit du moteur, phase 1), lancé par GitHub Actions à chaque PR :
## chaque espèce pousse 8 ans sans taille ; temps de simulation et de dessin, entre-nœuds, sommets.
## Les temps sont ceux d'un serveur, pas du téléphone : ils servent à comparer les versions entre elles.


func _init() -> void:
	# compile tous les scripts : une erreur de syntaxe apparaît dans le journal (« Parse Error »)
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd"):
			var sc: GDScript = load("res://scripts/" + f)
			if sc == null or not sc.can_instantiate():
				print("ERREUR DE SCRIPT : ", f)
	var out := "| espèce | an | entre-nœuds | simulation (ms/an) | dessin (ms) | sommets |\n|---|---|---|---|---|---|\n"
	var total := 0
	for sp in Species.ALL:
		var sim := TreeSim.new()
		sim.reset(1, sp)
		for y in 8:
			# dessin en été (semaine 30), avec les feuilles ; la simulation compte l'année entière
			var t0 := Time.get_ticks_usec()
			for w in 20:
				sim.step_week()
			var t1 := Time.get_ticks_usec()
			var m := TreeMesh.build(sim, PackedInt32Array(), sim.week, sim.week, true)
			var t2 := Time.get_ticks_usec()
			for w in 32:
				sim.step_week()
			var t3 := Time.get_ticks_usec()
			var sim_us := (t1 - t0) + (t3 - t2)
			total += t3 - t0
			if y % 2 == 1:
				out += "| %s | %d | %d | %d | %d | %d |\n" % [sp["name"], y + 1, sim.segs.size(), sim_us / 1000, (t2 - t1) / 1000, TreeMesh.vertex_count(m)]
	out += "\nTotal : %d ms\n" % (total / 1000)
	out += _techniques()
	out += _racines()
	out += _pause()
	out += _genevrier()
	out += _sous_bord()
	out += _cedre()
	out += _cones()
	out += _croissance()
	out += _etape38()
	out += _diag39()
	print("=== BANC ===")
	print(out)
	quit()


## Étape 28 : orme sur 5 ans, libre, pincé chaque printemps, effeuillé chaque été (à partir de la 2e année).
## Mesuré en été de la 5e année, sur les pousses de l'année.
func _techniques() -> String:
	var out := "\n| conduite (orme) | entre-nœuds | pointes | entre-nœud moyen (mm) | pousses : moyen / 9e décile (mm) | taille des feuilles | santé fin d'été / juin |\n|---|---|---|---|---|---|---|\n"
	for mode in ["libre", "pincé", "effeuillé", "libre (3 ans)", "pincé (3 ans)"]:
		var june := 0.0
		var sim := TreeSim.new()
		sim.reset(1, Species.ELM)
		var AGE := 3 if mode.ends_with("(3 ans)") else 5
		for y in AGE:
			for w in 52:
				sim.step_week()
				var wk := sim.week % 52
				if mode.begins_with("pincé") and y >= 1 and wk >= 16 and wk <= 20:
					_pinch_all(sim)
				if mode == "effeuillé" and y >= 1 and wk == 24:
					sim.defoliate()
				if y == AGE - 1 and wk == 23:
					june = sim.vigor_now()
				if y == AGE - 1 and wk == 37:  # après le remplissage des réserves de fin d'été
					out += _stats(sim, mode, june)
	return out


## Pince chaque pousse tendre de 3 entre-nœuds ou plus après son 2e entre-nœud.
func _pinch_all(sim: TreeSim) -> void:
	var y0 := floorf(sim.week / 52.0) * 52.0
	for i in range(sim.segs.size() - 1, 0, -1):
		if i >= sim.segs.size():
			continue
		var s := sim.segs[i]
		if s.born >= y0 and sim.segs[s.parent].born < y0 and sim.subtree(i).size() >= 3 and s.main_child >= 0:
			var m := sim.segs[s.main_child].main_child
			if m >= 0:
				sim.pinch(m)


func _stats(sim: TreeSim, mode: String, june: float) -> String:
	var y0 := floorf(sim.week / 52.0) * 52.0
	var tips := 0
	var len_sum := 0.0
	var leaf_sum := 0.0
	var n := 0
	var shoot := PackedFloat32Array()  # entre-nœuds des vraies pousses (pas des rameaux courts)
	for s in sim.segs:
		if s.dry:
			continue
		if s.term_bud:
			tips += 1
		if s.born >= y0:
			len_sum += (s.end - s.start).length()
			leaf_sum += s.size_k
			n += 1
			if s.grow_time < TreeSim.GROW_WEEKS * 0.75:  # pousse d'au moins 2 entre-nœuds
				shoot.append((s.end - s.start).length())
	shoot.sort()
	var mean := 0.0
	for x in shoot:
		mean += x
	mean /= maxi(shoot.size(), 1)
	var p90 := shoot[int(shoot.size() * 0.9)] if shoot.size() > 0 else 0.0
	var nmax := 0
	var nsum := 0.0
	var nn := 0
	for q in sim.segs:
		if q.born >= y0 and not q.dry:
			var k := roundi(TreeSim.GROW_WEEKS / q.grow_time)
			nmax = maxi(nmax, k)
			nsum += k
			nn += 1
	mode += " (entre-nœuds par pousse : moy. %.1f, max %d)" % [nsum / maxi(nn, 1), nmax]
	return "| %s | %d | %d | %.1f | %.1f / %.1f | %.2f | %.2f / %.2f |\n" % [mode, sim.segs.size(), tips, 1000.0 * len_sum / maxi(n, 1),
			1000.0 * mean, 1000.0 * p90, leaf_sum / maxi(n, 1), sim.health(), june]


## Étape 29a : orme sur 6 ans ; terre baissée d'1 cm chaque printemps à partir de la 4e année (témoin : terre
## d'origine). Racines exportées (lignes « RACINE ») pour la vérification dessinée (check/racines_nu.py).
func _racines() -> String:
	var out := "\n| racines (orme, 6 ans) | segments | à nu | à nu épaisses (> 2 mm) | rayon moyen à nu (mm) | santé |\n|---|---|---|---|---|---|\n"
	for mode in ["terre d'origine", "terre baissée", "pierre"]:
		var sim := TreeSim.new()
		sim.reset(1, Species.ELM)
		for y in 6:
			for w in 52:
				sim.step_week()
				if mode == "pierre" and y == 1 and sim.week % 52 == 8:
					sim.root.place_rock(1)
				if mode != "terre d'origine" and y >= 3 and sim.week % 52 == 8:
					sim.root.set_soil(sim.root.soil_y - (0.01 if mode == "terre baissée" else 0.015))
		var rs := sim.root
		var nu := 0
		var thick := 0
		var rsum := 0.0
		for i in rs.size():
			if not rs.in_soil(rs.p1[i]):
				nu += 1
				rsum += rs.rad[i]
				if rs.rad[i] > 0.001:
					thick += 1
		out += "| %s (terre %+.0f cm) | %d | %d | %d | %.2f | %.2f |\n" % [mode, rs.soil_y * 100.0, rs.size(), nu, thick, 1000.0 * rsum / maxi(nu, 1), sim.health()]
		if mode != "terre d'origine":
			var lines := "SOL %s %f %f %f %f\n" % [mode.replace(" ", "_"), rs.soil_y, rs.hx, rs.hz, sim.segs[0].radius]
			if rs.rock:
				lines += "ROCHE %f %f %f %f %f %f %f %f %f %f %f\n" % [rs.rock_c.x, rs.rock_c.y, rs.rock_c.z, rs.rock_r.x, rs.rock_r.y, rs.rock_r.z, rs.rock_s.x, rs.rock_s.y, rs.rock_s.z, rs.rim_y, rs.depth]
			for i in rs.size():
				lines += "RACINE %f %f %f %f %f %f %f\n" % [rs.p0[i].x, rs.p0[i].y, rs.p0[i].z, rs.p1[i].x, rs.p1[i].y, rs.p1[i].z, rs.rad[i]]
			print(lines)
	return out


## Étape 30b : coût de la copie d'état (à chaque paquet) et du retour en arrière (à la pause), sur un arbre de
## 8 ans ; puis même arbre au bout d'un an, joué d'un coup ou avec un retour en arrière au milieu.
func _pause() -> String:
	var out := "\n| pause (8 ans, semaine 20) | entre-nœuds | copie (ms) | retour (ms) | identique après retour |\n|---|---|---|---|---|\n"
	for sp in Species.ALL:
		var sim := TreeSim.new()
		sim.reset(3, sp)
		for w in 52 * 7 + 20:
			sim.step_week()
		var t0 := Time.get_ticks_usec()
		var snap := sim.to_data().duplicate(true)
		var t1 := Time.get_ticks_usec()
		var ref := TreeSim.new()
		ref.reset(3, sp)
		ref.from_data(snap.duplicate(true))
		for w in 6:
			sim.step_week()
		var t1b := Time.get_ticks_usec()
		sim.from_data(snap.duplicate(true))
		var t2 := Time.get_ticks_usec()
		for w in 26:
			sim.step_week()
			ref.step_week()
		var same := sim.segs.size() == ref.segs.size() and is_equal_approx(sim.segs[0].radius, ref.segs[0].radius) and sim.root.size() == ref.root.size()
		out += "| %s | %d | %d | %d | %s |\n" % [sp["name"], sim.segs.size(), (t1 - t0) / 1000, (t2 - t1b) / 1000, "oui" if same else "NON"]
	return out


## Étape 31 : genévrier sur 4 ans, libre, fortement taillé ou pincé au début du 4e printemps (semaine 10).
## Mesuré en été (semaine 30) de la 4e année ; export des segments pour le dessin de vérification.
func _genevrier() -> String:
	var out := "\n| genévrier (4 ans, été) | entre-nœuds | hauteur (cm) | pousses de l'année | dont juvéniles | bois nu (> 4 ans) | santé |\n|---|---|---|---|---|---|---|\n"
	for mode in ["libre", "forte taille", "pincé"]:
		var sim := TreeSim.new()
		sim.reset(1, Species.JUNIPER)
		for w in 52 * 3 + 10:
			sim.step_week()
		if mode == "forte taille":
			while sim.cut_year < 0.45:
				var best := -1
				for i in range(1, sim.segs.size()):
					var sg := sim.segs[i]
					if sim.segs[sg.parent].lat_child == i and not sg.dry and (best < 0 or sg.light > sim.segs[best].light):
						best = i
				if best < 0 or not sim.prune(best):
					break
		if mode == "pincé":
			_pinch_all(sim)
		for w in 20:
			sim.step_week()
		var y0 := floorf(sim.week / 52.0) * 52.0
		var young := 0
		var juv := 0
		var bare := 0
		for sg in sim.segs:
			if sg.born >= y0:
				young += 1
				if sg.juv:
					juv += 1
			elif not sg.dry and sim.week - sg.born >= 52 * 4:
				bare += 1
		out += "| %s | %d | %d | %d | %d | %d | %.2f |\n" % [mode, sim.segs.size(), roundi(sim.height() * 100.0), young, juv, bare, sim.health()]
		var lines := "GENEVRIER %s %d\n" % [mode.replace(" ", "_"), sim.week]
		for sg in sim.segs:
			lines += "JSEG %f %f %f %f %f %f %f %f %d %d %f\n" % [sg.start.x, sg.start.y, sg.start.z, sg.end.x, sg.end.y, sg.end.z, sg.radius, sg.born, int(sg.juv), int(sg.dry), sg.phase]
		print(lines)
	return out




## Lumière sous le niveau du bord du pot : noir seulement dans la terre du pot ; sur la terre et à côté du pot,
## en cascade, la lumière vient d'au-dessus (orme de 3 ans).
func _sous_bord() -> String:
	var sim := TreeSim.new()
	sim.reset(1, Species.ELM)
	for w in 52 * 3:
		sim.step_week()
	sim._compute_shadow()
	var out := "\n| lumière (orme 3 ans) | valeur |\n|---|---|\n"
	var pts := {"dans la terre du pot (-2 cm)": Vector3(0.05, -0.02, 0.0), "posé sur la terre (-1 mm)": Vector3(0.05, -0.001, 0.0),
			"en cascade à côté du pot (-3 cm)": Vector3(sim.root.hx + 0.02, -0.03, 0.0), "à l'air, 1 cm au-dessus": Vector3(0.05, 0.01, 0.0)}
	for k in pts:
		out += "| %s | %.2f |\n" % [k, sim._light(pts[k])]
	return out


## Étape 32 : cèdre sur 6 ans, 4 graines (robustesse) ; export de la graine 1 en été pour le dessin.
func _cedre() -> String:
	var out := "\n| cèdre (6 ans, été) | graine | entre-nœuds | hauteur (cm) | largeur (cm) | rameaux courts | santé |\n|---|---|---|---|---|---|---|\n"
	for seed in [1, 2, 3, 4]:
		var sim := TreeSim.new()
		sim.reset(seed, Species.CEDAR)
		for w in 52 * 5 + 30:
			sim.step_week()
		var spurs := 0
		var wmax := 0.0
		for sg in sim.segs:
			wmax = maxf(wmax, Vector2(sg.end.x, sg.end.z).length())
			if sg.lat_bud and sg.lat_child < 0 and not sg.dry and sim.week - sg.born > 30:
				spurs += 1
		out += "| cèdre | %d | %d | %d | %d | %d | %.2f |\n" % [seed, sim.segs.size(), roundi(sim.height() * 100.0), roundi(wmax * 200.0), spurs, sim.health()]
		if seed == 1:
			var lines := "CEDRE %d\n" % sim.week
			for sg in sim.segs:
				lines += "CSEG %f %f %f %f %f %f %f %f %d %d %f %f %f\n" % [sg.start.x, sg.start.y, sg.start.z, sg.end.x, sg.end.y, sg.end.z, sg.radius, sg.born, int(sg.lat_bud and sg.lat_child < 0), int(sg.dry), sg.lat_dir.x, sg.lat_dir.y, sg.lat_dir.z]
			print(lines)
	return out


## Étape 33 : cèdre de 24 ans (graine 1) : cônes par an à partir de 20 ans, réserves avant / après leur
## formation ; sommets du dessin ; export en semaine 40 de la 25e année pour le dessin de vérification.
func _cones() -> String:
	var out := "\n| cèdre | an | entre-nœuds | cônes mâles | cônes femelles | réserves avant / après |\n|---|---|---|---|---|---|\n"
	var sim := TreeSim.new()
	sim.reset(1, Species.CEDAR)
	var t0 := Time.get_ticks_msec()
	for y in 24:
		for w in 52:
			var before := sim.reserve
			sim.step_week()
			if sim.week % 52 == TreeSim.CONE_WEEK and y >= 19:
				var nm := 0
				var nf := 0
				for sg in sim.segs:
					if sg.cone_m == sim.week:
						nm += 1
					if sg.cone_f == sim.week:
						nf += 1
				out += "| | %d | %d | %d | %d | %.2f / %.2f |\n" % [y + 1, sim.segs.size(), nm, nf, before, sim.reserve]
	var ms := Time.get_ticks_msec() - t0
	while sim.week % 52 != 40:  # semaine 40 : chatons mâles et cônes femelles de 1re et 2e année
		sim.step_week()
	var m := TreeMesh.build(sim, PackedInt32Array(), sim.week, sim.week, true)
	out += "\n24 ans : %d cm, santé %.2f, %d k sommets, simulation %d ms en tout\n" % [roundi(sim.height() * 100.0), sim.health(), TreeMesh.vertex_count(m) / 1000, ms]
	var lines := "CONES %d %f\n" % [sim.week, sim.height()]
	for sg in sim.segs:
		lines += "KSEG %f %f %f %f %f %f %f %d %f %f %f %f %f %f\n" % [sg.start.x, sg.start.y, sg.start.z, sg.end.x, sg.end.y, sg.end.z, sg.radius, int(sg.dry), sg.born, sg.cone_m, sg.cone_f, sg.lat_dir.x, sg.lat_dir.y, sg.lat_dir.z]
	print(lines)
	return out


## Rapport (30/11) : croissance annuelle par espèce, à comparer à la littérature. Pot de 8 L, sans taille.
## Mesuré en fin d'été (semaine 36) : hauteur, diamètre au pied, pousses de l'année (longueur moyenne et
## 9e décile, en cm), entre-nœud moyen de l'année (mm), santé.
func _croissance() -> String:
	var out := "\n| croissance | an | hauteur (cm) | Ø pied (mm) | pousses de l'année | longueur moy. / 9e déc. (cm) | entre-nœud (mm) | santé |\n|---|---|---|---|---|---|---|---|\n"
	for sp in Species.ALL:
		var sim := TreeSim.new()
		sim.reset(1, sp)
		for y in 10:
			while sim.week % 52 != 36:
				sim.step_week()
			if y in [0, 1, 2, 4, 6, 9]:
				var y0 := floorf(sim.week / 52.0) * 52.0
				var lens := []
				var nodes := 0
				var tot := 0.0
				for i in sim.segs.size():
					var s := sim.segs[i]
					if s.born < y0 or s.dry:
						continue
					nodes += 1
					tot += (s.end - s.start).length()
					var p := sim.segs[s.parent] if s.parent >= 0 else null
					if p == null or p.born < y0 or p.main_child != i:  # début d'une pousse de l'année
						var l := 0.0
						var k := i
						while k >= 0 and sim.segs[k].born >= y0:
							l += (sim.segs[k].end - sim.segs[k].start).length()
							k = sim.segs[k].main_child
						lens.append(l)
				lens.sort()
				var mean := 0.0
				for l in lens:
					mean += l
				mean /= maxf(lens.size(), 1)
				var d9: float = lens[int(lens.size() * 0.9)] if lens.size() > 0 else 0.0
				out += "| %s | %d | %d | %.1f | %d | %.1f / %.1f | %.1f | %.2f |\n" % [sp["name"], y + 1, roundi(sim.height() * 100.0),
						sim.segs[0].radius * 2000.0, lens.size(), mean * 100.0, d9 * 100.0, tot / maxf(nodes, 1) * 1000.0, sim.health()]
			sim.step_week()
	return out


## Étape 38 : (1) coupe de la flèche en automne (sem. 45) ou en fin d'hiver (sem. 8) : au printemps suivant,
## réveil encore actif sur les nœuds sous la coupe, et pousses parties de ces nœuds ; (2) taille des feuilles de la
## repousse après effeuillage (feuilles nées pendant les 6 semaines qui suivent) comparée au printemps.
func _etape38() -> String:
	var out := "\n| coupe de la flèche (orme, 4e année) | nœuds sous la coupe encore réveillés en sem. 13 | pousses parties de ces nœuds au printemps |\n|---|---|---|\n"
	for mode in ["sans coupe", "automne (sem. 45)", "fin d'hiver (sem. 8)"]:
		var sim := TreeSim.new()
		sim.reset(1, Species.ELM)
		var cut_w := 52 * 4 + 45 if mode.begins_with("automne") else 52 * 5 + 8
		while sim.week < cut_w:
			sim.step_week()
		var k := 0  # flèche : axe principal, coupé 6 entre-nœuds sous la pointe
		var axis := [0]
		while sim.segs[k].main_child >= 0:
			k = sim.segs[k].main_child
			axis.append(k)
		var i: int = axis[maxi(axis.size() - 7, 1)]
		var nodes: Array[Vector3] = []
		var j := sim.segs[i].parent
		for q in TreeSim.new().release_nodes:
			if j < 0:
				break
			nodes.append(sim.segs[j].end)
			j = sim.segs[j].parent
		if mode != "sans coupe":
			sim.prune(i)
		while sim.week < 52 * 5 + 13:
			sim.step_week()
		var awake := 0
		for s in sim.segs:
			for p in nodes:
				if s.end.distance_to(p) < 0.0001 and s.release > 1.0:
					awake += 1
		while sim.week < 52 * 5 + 30:
			sim.step_week()
		var n := 0
		for s in sim.segs:
			if s.born >= 52 * 5 and s.parent >= 0 and sim.segs[s.parent].born < 52 * 5:
				for p in nodes:
					if sim.segs[s.parent].end.distance_to(p) < 0.0001:
						n += 1
		out += "| %s | %d / %d | %d |\n" % [mode, awake, nodes.size(), n]
	out += "\n| effeuillage (orme, 4e année, sem. 23) | feuilles du printemps | feuilles de la repousse | réduction |\n|---|---|---|---|\n"
	var sim := TreeSim.new()
	sim.reset(1, Species.ELM)
	while sim.week < 52 * 4 + 23:
		sim.step_week()
	var defol := sim.week
	sim.defoliate()
	while sim.week < 52 * 4 + 34:
		sim.step_week()
	var a := 0.0
	var na := 0
	var b := 0.0
	var nb := 0
	for s in sim.segs:
		if s.born >= 52 * 4 + 14 and s.born < 52 * 4 + 21:
			a += s.size_k
			na += 1
		elif s.born >= defol and s.born < defol + 6:
			b += s.size_k
			nb += 1
	a /= maxi(na, 1)
	b /= maxi(nb, 1)
	out += "| orme | %.2f (%d) | %.2f (%d) | %d %% |\n" % [a, na, b, nb, roundi((1.0 - b / maxf(a, 0.001)) * 100.0)]
	return out




## Diagnostic temporaire (étape 39) : forme et pousses par espèce et par réglage de dominance apicale.
func _diag39() -> String:
	var out := "\n| diag 39 | ad / syl | entre-nœuds 8 ans | haut. / larg. 8 ans (cm) | pointes | pousses an 5 : moy. / 9e déc. / max (cm), nœuds max | sylleptiques an 5 | sommets 8 ans | santé |\n|---|---|---|---|---|---|---|---|---|\n"
	var runs := []
	for sp in Species.ALL:
		runs.append([sp, -1.0, 1.0])
	for r in runs:
		var sim := TreeSim.new()
		sim.reset(r[3] if r.size() > 3 else 1, r[0])
		if r[1] >= 0.0:
			sim.ad = r[1]
		sim.alpha *= r[2]
		var stats := ""
		var sylc := 0
		for y in 8:
			while sim.week % 52 != 36:
				sim.step_week()
			if y == 4:
				var y0 := floorf(sim.week / 52.0) * 52.0
				var lens := []
				var nmax := 0
				for i in sim.segs.size():
					var s := sim.segs[i]
					if s.born < y0 or s.dry:
						continue
					var p := sim.segs[s.parent] if s.parent >= 0 else null
					if p == null or p.born < y0 or p.main_child != i:
						if p != null and p.born >= y0:
							sylc += 1  # rameau né sur une pousse de l'année
						var l := 0.0
						var k := i
						var nk := 0
						while k >= 0 and sim.segs[k].born >= y0:
							l += (sim.segs[k].end - sim.segs[k].start).length()
							k = sim.segs[k].main_child
							nk += 1
						nmax = maxi(nmax, nk)
						lens.append(l)
				lens.sort()
				var mean := 0.0
				for l in lens:
					mean += l
				mean /= maxf(lens.size(), 1)
				stats = "%.1f / %.1f / %.1f, %d" % [mean * 100.0, lens[int(lens.size() * 0.9)] * 100.0, lens[-1] * 100.0, nmax]
			sim.step_week()
		var w := 0.0
		var tips := 0
		for s in sim.segs:
			w = maxf(w, Vector2(s.end.x, s.end.z).length())
			if s.term_bud and not s.dry:
				tips += 1
		var sil := "SIL %s\n" % r[0]["name"]
		for sg in sim.segs:
			if not sg.dry:
				sil += "SSEG %f %f %f %f %f %f %f\n" % [sg.start.x, sg.start.y, sg.start.z, sg.end.x, sg.end.y, sg.end.z, sg.radius]
		print(sil)
		var m := TreeMesh.build(sim, PackedInt32Array(), sim.week, sim.week, true)
		out += "| %s (α ×%.2f) | %.2f / %.1f | %d | %d / %d | %d | %s | %d | %d k | %.2f |\n" % [r[0]["name"], r[2], sim.ad, sim.syl, sim.segs.size(), roundi(sim.height() * 100.0),
				roundi(w * 200.0), tips, stats, sylc, TreeMesh.vertex_count(m) / 1000, sim.health()]
	return out
