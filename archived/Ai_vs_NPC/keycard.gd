extends Area3D

func interact():

	var oyuncu = get_tree().get_first_node_in_group("Oyuncu")
	if oyuncu:
		oyuncu.keycard_var = true
		print("SİSTEM: Kart oyuncunun cebine girdi!")


	get_tree().call_group("AnaHarita", "diyalog_goster", "Keycard'ı buldum, artık laba gidip bu işi çözebilirim.", 3.5)

	get_tree().call_group("LabKapisi", "kart_alindi")


	get_tree().call_group("LOGO_GRUBU", "show")


	get_tree().call_group("NormalSpawnGrubu", "tetikle", 3)
	get_tree().call_group("ZirhliGrubu", "tetikle", 0)
	get_tree().call_group("UzakciGrubu", "tetikle", 0)
	print("SİSTEM: Tüm spawn grupları tetiklendi! SAVAŞ!!!")

	queue_free()
