extends StaticBody3D

func interact():
	var oyuncu = get_tree().get_first_node_in_group("Oyuncu")

	if oyuncu:
		if oyuncu.keycard_var == true:
			print("Scanner: Kart onaylandı! MBOSS ve kapı tetikleniyor...")

			get_tree().call_group("LabKapisi", "scanner_etkilesimi")


			var spawner = get_tree().root.find_child("MBOSSSpawner", true, false)
			if spawner:
				spawner.tetikle()
			else:
				print("HATA: MBOSSSpawner bulunamadı!")
		else:
			get_tree().call_group("AnaHarita", "diyalog_goster", "Bir yerden keycard bulmam lazım...", 3.0)
			print("Scanner: KEYCARD BULUNAMADI! Önce kartı bulmalısın.")
	else:
		print("Hata: Oyuncu grubu bulunamadı.")
