extends RefCounted

const BG_LIGHT := Color(0.992, 0.976, 0.937, 0.93)
const BG_DARK := Color(0.055, 0.115, 0.095, 1.0)
const BORDER_LIGHT := Color("88b798")
const BORDER_DARK := Color("58b88a")

const INK_TITLE := Color("184d3b")
const INK_BODY := Color("24433a")
const INK_MUTED := Color("496b60")
const INK_DARK_MODE := Color("f2faf5")
const INK_DARK_TITLE := Color("8ef0be")

static func _box(bg: Color, border: Color, radius: int = 12, border_w: int = 2, pad_h: int = 14, pad_v: int = 8, shadow_alpha: float = 0.12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	if shadow_alpha > 0.0:
		sb.shadow_color = Color(0.08, 0.19, 0.15, shadow_alpha)
		sb.shadow_size = 6
		sb.shadow_offset = Vector2(0, 3)
	return sb

static func build_theme(dark_contrast: bool = false) -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 16

	var panel_bg := BG_DARK if dark_contrast else BG_LIGHT
	var panel_border := BORDER_DARK if dark_contrast else BORDER_LIGHT
	var panel_sb := _box(panel_bg, panel_border, 18, 2, 18, 14, 0.20)
	panel_sb.shadow_size = 14
	panel_sb.shadow_offset = Vector2(0, 6)
	theme.set_stylebox("panel", "PanelContainer", panel_sb)

	var text_color := INK_DARK_MODE if dark_contrast else INK_BODY
	theme.set_color("font_color", "Label", text_color)

	if dark_contrast:
		theme.set_stylebox("normal", "Button", _box(Color("163027"), Color("4ca67c"), 11, 2, 14, 7, 0.18))
		theme.set_stylebox("hover", "Button", _box(Color("214a3b"), Color("7ce0ad"), 11, 2, 14, 7, 0.22))
		theme.set_stylebox("pressed", "Button", _box(Color("295e4b"), Color("9ef5c8"), 11, 2, 14, 7, 0.08))
		theme.set_stylebox("focus", "Button", _box(Color("1d4335"), Color("f5c04a"), 11, 3, 14, 7, 0.20))
		theme.set_stylebox("disabled", "Button", _box(Color("14201c"), Color("32453e"), 11, 1, 14, 7, 0.0))
		theme.set_color("font_color", "Button", INK_DARK_MODE)
		theme.set_color("font_hover_color", "Button", Color.WHITE)
		theme.set_color("font_pressed_color", "Button", Color.WHITE)
		theme.set_color("font_focus_color", "Button", Color.WHITE)
		theme.set_color("font_disabled_color", "Button", Color("7a948a"))
	else:
		theme.set_stylebox("normal", "Button", _box(Color("f4f9f2"), Color("9ec4aa"), 11, 2, 14, 7, 0.08))
		theme.set_stylebox("hover", "Button", _box(Color("dff2e5"), Color("3c966a"), 11, 2, 14, 7, 0.14))
		theme.set_stylebox("pressed", "Button", _box(Color("c4e6d0"), Color("2a7a53"), 11, 2, 14, 7, 0.04))
		theme.set_stylebox("focus", "Button", _box(Color("e6f6ec"), Color("e8a32c"), 11, 3, 14, 7, 0.14))
		theme.set_stylebox("disabled", "Button", _box(Color("eaece8"), Color("c8d0c8"), 11, 1, 14, 7, 0.0))
		theme.set_color("font_color", "Button", Color("1c3d33"))
		theme.set_color("font_hover_color", "Button", Color("113328"))
		theme.set_color("font_pressed_color", "Button", Color("0d2820"))
		theme.set_color("font_focus_color", "Button", Color("113328"))
		theme.set_color("font_disabled_color", "Button", Color("7d8d86"))

	# Slider styling
	var slider_bg := _box(Color("224036") if dark_contrast else Color("d8e8dc"), Color("4f8a6e") if dark_contrast else Color("98bda4"), 6, 1, 0, 5, 0.0)
	var slider_fill := _box(Color("45b382"), Color("2f8b63"), 6, 1, 0, 5, 0.0)
	theme.set_stylebox("slider", "HSlider", slider_bg)
	theme.set_stylebox("grabber_area", "HSlider", slider_fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", slider_fill)

	# Dialog styling
	var dialog_sb := _box(BG_DARK if dark_contrast else Color("fffaf0"), panel_border, 16, 2, 18, 16, 0.24)
	theme.set_stylebox("panel", "AcceptDialog", dialog_sb)
	theme.set_stylebox("panel", "ConfirmationDialog", dialog_sb)
	theme.set_color("title_color", "Window", INK_DARK_TITLE if dark_contrast else INK_TITLE)
	theme.set_color("font_color", "AcceptDialog", text_color)
	theme.set_color("font_color", "ConfirmationDialog", text_color)

	return theme

static func style_primary_button(button: Button, dark_contrast: bool = false) -> void:
	var base := Color("288762") if not dark_contrast else Color("2c966d")
	var hover := Color("339e74")
	var pressed := Color("1f6f50")
	button.add_theme_stylebox_override("normal", _box(base, Color("1d6b4d"), 12, 2, 14, 8, 0.18))
	button.add_theme_stylebox_override("hover", _box(hover, Color("1f7554"), 12, 2, 14, 8, 0.22))
	button.add_theme_stylebox_override("pressed", _box(pressed, Color("16523b"), 12, 2, 14, 8, 0.06))
	button.add_theme_stylebox_override("focus", _box(hover, Color("f5be41"), 12, 3, 14, 8, 0.22))
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_focus_color", Color.WHITE)

static func style_secondary_button(button: Button, dark_contrast: bool = false) -> void:
	if dark_contrast:
		button.add_theme_stylebox_override("normal", _box(Color("1e2c28"), Color("5a7a6e"), 11, 1, 14, 7, 0.10))
		button.add_theme_stylebox_override("hover", _box(Color("293d37"), Color("82ad9c"), 11, 2, 14, 7, 0.14))
		return
	button.add_theme_stylebox_override("normal", _box(Color("f7f0e2"), Color("cbb997"), 11, 1, 14, 7, 0.06))
	button.add_theme_stylebox_override("hover", _box(Color("efe3cd"), Color("a89068"), 11, 2, 14, 7, 0.10))
	button.add_theme_stylebox_override("pressed", _box(Color("e3d3b4"), Color("8f7750"), 11, 2, 14, 7, 0.04))
	button.add_theme_stylebox_override("focus", _box(Color("f3e9d6"), Color("e8a32c"), 11, 3, 14, 7, 0.12))
	button.add_theme_color_override("font_color", Color("4a3d2b"))
	button.add_theme_color_override("font_hover_color", Color("33291c"))

static func style_accent_button(button: Button, accent: Color) -> void:
	var border := accent.darkened(0.24)
	var hover := accent.lightened(0.08)
	var pressed := accent.darkened(0.14)
	button.add_theme_stylebox_override("normal", _box(accent, border, 12, 2, 14, 8, 0.16))
	button.add_theme_stylebox_override("hover", _box(hover, border, 12, 2, 14, 8, 0.20))
	button.add_theme_stylebox_override("pressed", _box(pressed, border, 12, 2, 14, 8, 0.06))
	button.add_theme_stylebox_override("focus", _box(hover, Color("f5be41"), 12, 3, 14, 8, 0.20))
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_focus_color", Color.WHITE)

static func style_map_badge(button: Button, fill: Color) -> void:
	button.flat = false
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var border := Color(1.0, 0.99, 0.95, 0.95)
	var normal := _box(Color(fill.r, fill.g, fill.b, 0.93), border, 16, 2, 10, 5, 0.28)
	normal.shadow_size = 8
	normal.shadow_offset = Vector2(0, 3)
	var hover := _box(fill.lightened(0.10), Color.WHITE, 16, 2, 10, 5, 0.34)
	hover.shadow_size = 10
	hover.shadow_offset = Vector2(0, 4)
	var pressed := _box(fill.darkened(0.12), Color.WHITE, 16, 2, 10, 5, 0.12)
	var focus := _box(fill.lightened(0.08), Color("ffd156"), 16, 3, 10, 5, 0.32)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_color_override("font_focus_color", Color.WHITE)
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_constant_override("outline_size", 0)

static func style_notice_panel(panel_box: PanelContainer, tint: Color = Color("fff3d4"), border: Color = Color("d8a23e")) -> void:
	var sb := _box(tint, border, 14, 2, 14, 10, 0.22)
	panel_box.add_theme_stylebox_override("panel", sb)

static func style_title_label(label: Label, dark_contrast: bool = false) -> void:
	label.add_theme_color_override("font_color", INK_DARK_TITLE if dark_contrast else INK_TITLE)

static func style_muted_label(label: Label, dark_contrast: bool = false) -> void:
	label.add_theme_color_override("font_color", Color("b9d8c9") if dark_contrast else INK_MUTED)
