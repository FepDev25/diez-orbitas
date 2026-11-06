extends RefCounted

# Las pruebas históricas nombran las teclas anteriores. Emiten eventos reales
# con el mapa vigente; el visor de galería conserva L para abrir S1.
static func actual(code: int, gallery: bool = false) -> int:
	if gallery: return code
	match code:
		KEY_A: return KEY_LEFT
		KEY_D: return KEY_RIGHT
		KEY_J: return KEY_W
		KEY_K: return KEY_A
		KEY_L: return KEY_S
		KEY_SHIFT: return KEY_D
	return code
