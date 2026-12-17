extends VBoxContainer
const ArmyBuilderWorkshop = preload("res://scripts/ui/army_builder_workshop.gd")
const ArmyBuilderVisualGallery = preload("res://scripts/ui/army_builder_visual_gallery.gd")
const LocalVisualVariants = preload("res://scripts/ui/local_visual_variants.gd")
const ArmyBuilderEquipmentControls = preload("res://scripts/ui/army_builder_equipment_controls.gd")
const SavedEquipment = preload("res://scripts/edition_11/saved_equipment_profiles.gd")
const FactionRegistry = preload("res://scripts/edition_11/faction_registry.gd")
const WorkspaceTheme = preload("res://scripts/ui/workspace_theme.gd")
const Roster = preload("res://scripts/army_roster.gd")
const DetachmentCatalog = preload("res://scripts/edition_11/detachment_catalog.gd")
const Profiles = preload("res://scripts/army_profiles.gd")
const Catalog = preload("res://scripts/implemented_army_catalog.gd")
const ClassicFormations = preload("res://scripts/edition_11/classic_formations.gd")
const Training = preload("res://scripts/edition_11/training_roster.gd")
const CurrentMarines = preload("res://scripts/edition_11/current_reference_marine_profiles.gd")
const CurrentNecrons = preload("res://scripts/edition_11/current_reference_necron_profiles.gd")
const CanoptekMacrocytes = preload("res://scripts/edition_11/canoptek_macrocytes.gd")
const CanoptekSpyders = preload("res://scripts/edition_11/canoptek_spyders.gd")
const CanoptekTombCrawlers = preload("res://scripts/edition_11/canoptek_tomb_crawlers.gd")
const NecronVehicleLoadouts = preload("res://scripts/edition_11/necron_vehicle_loadouts.gd")
const ForceOrgMatcher = preload("res://scripts/forceorg_matcher.gd")
const ArmyLegalityPresenter = preload("res://scripts/ui/army_legality_presenter.gd")
const AllyRules = preload("res://scripts/edition_11/ally_rules.gd")
const RosterExchangeDialog = preload("res://scripts/ui/roster_exchange_dialog.gd")
const UiTokens = preload("res://scripts/ui/theme/ui_tokens.gd")
const UiTheme = preload("res://scripts/ui/theme/ui_theme.gd")
signal library_changed
signal import_requested
signal new_match_requested
signal formation_templates_requested(faction: String)
var workspace_columns: HBoxContainer
var catalog_region: VBoxContainer
var roster_region: VBoxContainer
var inspector_region: VBoxContainer
var compact_navigation: OptionButton
var compact_nav_bar: HBoxContainer
var compact_nav_buttons: Array[Button] = []
var left_pane_bar: HBoxContainer
var left_roster_tab: Button
var left_catalog_tab: Button
var left_pane_mode := 0
var profile_create_row: HBoxContainer
var unit_preview_column: VBoxContainer
var unit_details_scroll: ScrollContainer
var unit_details_column: VBoxContainer
var points_meter: ProgressBar
var roster_empty: Label
var library_workspace: HBoxContainer
var library_preview: VBoxContainer
var unit_size_controls: VBoxContainer
var resume_draft_button: Button
var unsaved_dialog: ConfirmationDialog
var pending_editor_action: Callable
var candidate_preview := false
var preview_generation := 0
var preview_busy := false
var appearance_generation := 0
var reveal_appearance_when_ready := false
var preview_entry: Dictionary = {}
var miniature_preview
var saved_roster: ItemList
var editor_tabs: TabContainer
var appearance_button: Button
var palette_button: Button
var palette_notice: Label
var palette_prepare_button: Button
var automatic_appearance_toggle: CheckBox
var is_auto_download_enabled: Callable
var pending_appearance_units: Dictionary = {}
var pending_equipment_visual_request: Dictionary = {}
var prepared_equipment_visual_keys: Dictionary = {}
var preview_model_input: SpinBox
var preview_slot := 0
var save_status: Label
var legality_status: Label
var save_error := ""
var addition_summary: Label
var addition_panel: VBoxContainer
var import_button: Button
var formation_template_button: Button
var catalog_boundary: Label
var storage_path := "user://profiles/army-lists.json"
var cache_directory := "user://army-catalogs"
var store
var source
var draft: Dictionary
var drafts: Dictionary = {}
var updating := false
var dirty := false
var profile_picker: OptionButton
var profile_name: LineEdit
var saved_picker: OptionButton
var library: VBoxContainer
var edition_picker: OptionButton
var faction_picker: OptionButton
var category_picker: OptionButton
var points_limit: SpinBox
var allies: CheckBox
var detachment_choices: VBoxContainer
var detachment_dp_label: Label
var detachment_conflict_label: Label
var name_input: LineEdit
var summary_label: Label
var catalog_totals: Label
var notice: Label
var catalog_status: Label
var refresh_button: Button
var cancel_button: Button
var save_button: Button
var query: LineEdit
var role_picker: OptionButton
var unit_picker: ItemList
var chapter_status: Label
var choice_picker: OptionButton
var construction_scope_hint: Label
var composition_picker: OptionButton
var composition_hint: Label
var copies: SpinBox
var add_button: Button
var selected_unit: Dictionary = {}
var entries: ItemList
var notes: TextEdit
var delete_dialog: ConfirmationDialog
var deleting := ""
var build_parent: Node
var saved_lists_view: ItemList
var saved_list_detail: Label
var library_notice: Label
var editor: VBoxContainer
var appearance_workspace: HBoxContainer
var appearance_preview_column: VBoxContainer
var appearance_gallery_column: VBoxContainer
var selected_saved_id := ""
var overview: VBoxContainer
var model_imports
var selected_entry_index := -1
var entry_models_input: SpinBox
var entry_copies_input: SpinBox
var enhancement_picker: OptionButton
var visual_copy_picker: OptionButton
var visual_models: VBoxContainer
var visual_header: Label
var visual_notice: Label
var visual_download_button: Button
var visual_gallery_grid: GridContainer
var visual_gallery_scroll: ScrollContainer
var visual_gallery_search: LineEdit
var visual_gallery_ready_only: CheckBox
var visual_gallery_same_family: CheckBox
var visual_gallery_collection: OptionButton
var visual_gallery_converter_button: Button
var visual_gallery_detail: Label
var visual_gallery_unit_target: Button
var visual_gallery_model_target: Button
var visual_gallery_apply_similar_button: Button
var visual_gallery_buttons: Array[Button] = []
var visual_gallery_variants: Array = []
var visual_gallery_context: Dictionary = {}
var visual_gallery_target := 0
var visual_gallery_ready_only_preference := false
var visual_gallery_same_family_preference := true
var visual_gallery_collection_preference := ""
var sergeant_loadout_copy_picker: OptionButton
var sergeant_rifle_picker: OptionButton
var sergeant_melee_picker: OptionButton
var sergeant_loadout_heading: Label
var per_model_equipment_controls: VBoxContainer
var warlord_picker: OptionButton
var warlord_status: Label
var leader_source_picker: OptionButton
var leader_target_picker: OptionButton
var leader_assignment_button: Button
var leader_assignment_view: ItemList
var leader_remove_button: Button
var leader_assignment_status: Label
const INTERCESSOR_RIFLE_OPTIONS := [
	{"id": "bolt-rifle", "label": "Bolt Rifle"},
	{"id": "chainsword", "label": "Chainsword"},
	{"id": "hand-flamer", "label": "Hand Flamer"},
	{"id": "plasma-pistol", "label": "Plasma Pistol"},
	{"id": "power-weapon", "label": "Power Weapon"}
]
const INTERCESSOR_MELEE_OPTIONS := [
	{"id": "knives-and-fists", "label": "Knives and Fists"},
	{"id": "chainsword", "label": "Chainsword"},
	{"id": "power-fist", "label": "Power Fist"},
	{"id": "power-weapon", "label": "Power Weapon"},
	{"id": "thunder-hammer", "label": "Thunder Hammer"}
]
const ELIMINATOR_SERGEANT_OPTIONS := [
	{"id": "sniper", "label": "Bolt Sniper Rifle"},
	{"id": "las", "label": "Las Fusil"},
	{"id": "carbine", "label": "Instigator Bolt Carbine"}
]
const ELIMINATOR_TROOPER_OPTIONS := [
	{"id": "sniper", "label": "Bolt Sniper Rifle"},
	{"id": "las", "label": "Las Fusil"}
]
const NECRON_WARRIOR_OPTIONS := [
	{"id": "gauss-flayer", "label": "Gauss flayer"},
	{"id": "gauss-reaper", "label": "Gauss reaper"}
]
const IMMORTAL_OPTIONS := [
	{"id": "gauss-blaster", "label": "Gauss blaster"},
	{"id": "tesla-carbine", "label": "Tesla carbine"}
]
const CANOPTEK_MACROCYTE_OPTIONS := [
	{"id": "gauss-scalpel", "label": "Gauss scalpel"},
	{"id": "tesla-caster", "label": "Tesla caster"},
	{"id": "atomiser-beam-projector", "label": "Atomiser beam + Nanoscarab Projector"},
	{"id": "accelerator-mandible", "label": "Accelerator Mandible"}
]
const CANOPTEK_TOMB_CRAWLER_OPTIONS := [
	{"id": "twin-gauss-reaper", "label": "Twin gauss reaper"},
	{"id": "transdimensional-isolator", "label": "Transdimensional isolator"}
]
const NECRON_ANNIHILATION_BARGE_OPTIONS := [
	{"id": "gauss-cannon", "label": "Gauss cannon"},
	{"id": "tesla-cannon", "label": "Tesla cannon"}
]
const NECRON_MONOLITH_OPTIONS := [
	{"id": "gauss-flux-arcs", "label": "Four Gauss Flux Arcs"},
	{"id": "death-rays", "label": "Four Death Rays"}
]
const BAAL_PREDATOR_PRIMARY_OPTIONS := [
	{"id": "twin-assault-cannon", "label": "Twin Assault Cannon"},
	{"id": "baal-flamestorm-cannon", "label": "Baal Flamestorm Cannon"}
]
const BAAL_PREDATOR_SPONSON_OPTIONS := [
	{"id": "none", "label": "No sponson weapons"},
	{"id": "heavy-bolters", "label": "Two Heavy Bolters"},
	{"id": "heavy-flamers", "label": "Two Heavy Flamers"}
]

func label(text: String, parent: Node = null) -> Label:
	if parent == null: parent = build_parent if build_parent != null else self
	var control := Label.new()
	control.text = text
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(control)
	return control

func button(text: String, action: Callable, parent: Node = null) -> Button:
	if parent == null: parent = build_parent if build_parent != null else self
	var control := Button.new()
	control.text = text
	control.custom_minimum_size.y = 40
	control.pressed.connect(action)
	parent.add_child(control)
	return control

func row() -> HBoxContainer:
	var control := HBoxContainer.new()
	(build_parent if build_parent != null else self).add_child(control)
	return control

func _ready() -> void:
	store = Profiles.new(storage_path)
	source = Catalog.new()
	source.cache_directory = cache_directory
	add_child(source)
	draft = Roster.new_list("11e", "")
	overview = VBoxContainer.new()
	overview.add_theme_constant_override("separation", 8)
	add_child(overview)
	build_parent = overview
	var library_top_row := row()
	library_top_row.add_theme_constant_override("separation", 8)
	var page_heading := label("ARMY LIBRARY", library_top_row)
	page_heading.add_theme_font_size_override("font_size", 20)
	page_heading.add_theme_color_override("font_color", Color("e8bc62"))
	page_heading.tooltip_text = "Saved lists and local miniature appearances. List checks do not establish full army legality."
	var profile_label := Label.new()
	profile_label.text = "Profile:"
	profile_label.add_theme_font_size_override("font_size", 14)
	profile_label.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	library_top_row.add_child(profile_label)
	profile_picker = OptionButton.new()
	profile_picker.custom_minimum_size.x = 180
	profile_picker.tooltip_text = "Switch local player profile."
	library_top_row.add_child(profile_picker)
	profile_picker.item_selected.connect(_select_profile)
	var toggle_profile_btn := button("+ Profile", func():
		profile_create_row.visible = not profile_create_row.visible
		if profile_create_row.visible: profile_name.grab_focus()
	, library_top_row)
	toggle_profile_btn.tooltip_text = "Create a new local profile."
	library_notice = label("")
	library_notice.visible = false
	profile_create_row = row()
	profile_create_row.visible = false
	profile_name = LineEdit.new()
	profile_name.placeholder_text = "New profile name"
	profile_name.max_length = 80
	profile_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile_name.custom_minimum_size.x = 180
	profile_create_row.add_child(profile_name)
	button("Create profile", _create_profile, profile_create_row)
	var library_actions := row()
	var new_army_btn := button("New army", func(): _request_editor_action(_new_empty), library_actions)
	WorkspaceTheme.apply_primary(new_army_btn)
	formation_template_button = button("From Formation…", Callable(self, "_emit_formation_templates_requested"), library_actions)
	formation_template_button.name = "FromFormationButton"
	formation_template_button.tooltip_text = "Clone a built-in starter or classic formation as an editable draft."
	button("Edit selected", _edit_saved_list, library_actions)
	button("Duplicate", _duplicate_saved_list, library_actions)
	button("Delete…", _ask_delete, library_actions)
	var exchange_actions := row()
	button("Export .otlist", func(): RosterExchangeDialog.export_selected_otlist(self), exchange_actions)
	button("Copy text", func(): RosterExchangeDialog.copy_selected_text(self), exchange_actions)
	button("Import…", func(): RosterExchangeDialog.open_import_dialog(self), exchange_actions)
	button("Capabilities…", func(): RosterExchangeDialog.open_capability_inspector_dialog(self), exchange_actions)
	resume_draft_button = button("Resume unsaved draft", _resume_draft, overview)
	resume_draft_button.visible = false
	saved_lists_view = ItemList.new()
	saved_lists_view.custom_minimum_size.y = 140
	saved_lists_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	saved_lists_view.item_selected.connect(_select_saved_list)
	overview.add_child(saved_lists_view)
	saved_list_detail = Label.new()
	saved_list_detail.text = "Select an army to inspect its roster and saved points."
	saved_list_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	saved_list_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	saved_list_detail.add_theme_font_size_override("font_size", 14)
	saved_list_detail.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	overview.add_child(saved_list_detail)
	saved_roster = ItemList.new()
	saved_roster.custom_minimum_size.y = 160
	saved_roster.size_flags_vertical = Control.SIZE_EXPAND_FILL
	overview.add_child(saved_roster)
	saved_roster.item_selected.connect(func(index: int):
		var list := _find_saved_list(selected_saved_id)
		if not list.is_empty() and index < list.entries.size(): _preview_entry(list.entries[index])
	)
	library_notice.text = ""
	editor = VBoxContainer.new()
	editor.add_theme_constant_override("separation", 8)
	add_child(editor)
	build_parent = editor
	catalog_status = label("")
	var editor_header := row()
	button("← Armies", _close_editor, editor_header)
	label("EDIT ARMY", editor_header)
	var updates := row()
	refresh_button = button("Reload local catalog", source.refresh, updates)
	cancel_button = button("Cancel", source.cancel, updates)
	library = VBoxContainer.new()
	editor.add_child(library)
	library.visible = false
	saved_picker = OptionButton.new()
	library.add_child(saved_picker)
	button("Load selected list", _load_list, library)
	button("Delete selected list…", _ask_delete, library)
	delete_dialog = ConfirmationDialog.new()
	delete_dialog.title = "Delete profile list"
	delete_dialog.confirmed.connect(_delete_list)
	add_child(delete_dialog)
	unsaved_dialog = ConfirmationDialog.new()
	unsaved_dialog.title = "Unsaved army"
	unsaved_dialog.dialog_text = "This army has unsaved changes. Save the draft, keep editing, or discard changes before continuing."
	unsaved_dialog.get_ok_button().text = "Discard changes"
	unsaved_dialog.get_cancel_button().text = "Keep editing"
	unsaved_dialog.add_button("Save draft", false, "save")
	unsaved_dialog.confirmed.connect(_continue_editor_action)
	unsaved_dialog.canceled.connect(func():
		unsaved_dialog.hide()
		pending_editor_action = Callable()
		_resume_draft()
	)
	unsaved_dialog.custom_action.connect(func(action: StringName):
		if action != &"save": return
		if _save(): _continue_editor_action()
		else: unsaved_dialog.dialog_text = "The draft could not be saved.\n" + save_status.text + "\nKeep editing to resolve it, or explicitly discard changes."
	)
	add_child(unsaved_dialog)
	if not store.error.is_empty(): label("Profile was not changed: " + store.error)
	notice = label("")
	name_input = LineEdit.new()
	name_input.placeholder_text = "Army name"
	name_input.max_length = 120
	editor.add_child(name_input)
	name_input.text_changed.connect(func(_text: String): _changed())
	var selectors := row()
	edition_picker = OptionButton.new()
	for edition in Roster.EDITIONS: edition_picker.add_item(edition)
	for index in edition_picker.item_count: edition_picker.set_item_disabled(index, edition_picker.get_item_text(index) != "11e")
	selectors.add_child(edition_picker)
	edition_picker.item_selected.connect(_edition_selected)
	category_picker = OptionButton.new()
	for item in [["Training • 500", "training"], ["Incursion • 1,000", "incursion"], ["Strike Force • 2,000", "strike_force"], ["Onslaught • 3,000", "onslaught"], ["Custom", "custom"]]:
		category_picker.add_item(item[0])
		category_picker.set_item_metadata(category_picker.item_count - 1, item[1])
	selectors.add_child(category_picker)
	category_picker.item_selected.connect(_category_selected)
	points_limit = SpinBox.new()
	points_limit.min_value = 100
	points_limit.max_value = 100000
	points_limit.step = 1
	selectors.add_child(points_limit)
	points_limit.value_changed.connect(func(_value: float): _changed())
	label("Army / faction")
	faction_picker = OptionButton.new()
	editor.add_child(faction_picker)
	faction_picker.item_selected.connect(_faction_selected)
	# Multi-detachment selection (11e): checklist up to the battle-size DP
	# budget with live DP counter and exclusivity-tag conflict warnings.
	label("Detachments (multi-select)")
	detachment_choices = VBoxContainer.new()
	editor.add_child(detachment_choices)
	detachment_dp_label = label("")
	detachment_conflict_label = label("")
	detachment_conflict_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detachment_conflict_label.max_lines_visible = -1
	allies = CheckBox.new()
	allies.text = "Allow 11e allies (Freeblades / Dreadblades / custom)"
	allies.tooltip_text = "Enable verified 11e allied detachments (Imperial Knights Freeblades for IMPERIUM, Chaos Knights Dreadblades for CHAOS) or 10e custom mixing."
	editor.add_child(allies)
	allies.toggled.connect(func(_value: bool): _changed(); _filter_units())
	summary_label = label("")
	catalog_boundary = label("")
	var saves := row()
	save_button = button("Save list", _save, saves)
	button("Save a copy", _save_copy, saves)
	save_status = label("")
	legality_status = label("")
	legality_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button("New empty list", func(): _request_editor_action(_new_empty))
	button("New editable standard base", func(): _request_editor_action(_new_standard))
	button("Check training compatibility", _check_training)
	button("Find / add units ↓", func(): _scroll_to(add_button))
	label("List units")
	entries = ItemList.new()
	entries.custom_minimum_size.y = 125
	editor.add_child(entries)
	entries.item_selected.connect(_select_entry)
	var entry_edits := row()
	entry_models_input = SpinBox.new()
	entry_models_input.min_value = 0
	entry_models_input.max_value = 1000
	entry_models_input.step = 1
	entry_models_input.prefix = "Squad size "
	entry_models_input.tooltip_text = "Number of models in each unit copy. Click Apply to update roster size and points."
	entry_models_input.custom_minimum_size.x = 150
	entry_edits.add_child(entry_models_input)
	entry_copies_input = SpinBox.new()
	entry_copies_input.min_value = 1
	entry_copies_input.max_value = 20
	entry_copies_input.step = 1
	entry_copies_input.prefix = "Copies "
	entry_copies_input.tooltip_text = "Number of unit copies in the roster. Click Apply to update."
	entry_copies_input.custom_minimum_size.x = 120
	entry_edits.add_child(entry_copies_input)
	button("Apply unit size", _apply_entry_size, entry_edits)
	enhancement_picker = OptionButton.new()
	enhancement_picker.fit_to_longest_item = false
	enhancement_picker.tooltip_text = "Detachment enhancements from the local Wahapedia e11 export. Costs and eligible datasheets come from the local catalog; each selection applies to one unit. For model-only enhancements, the first model in that roster entry is the bearer."
	editor.add_child(enhancement_picker)
	enhancement_picker.item_selected.connect(_enhancement_selected)
	button("Remove selected entry", _remove)
	button("Recalculate costs from current catalog", _reprice)
	sergeant_loadout_heading = label("MODEL EQUIPMENT")
	sergeant_loadout_heading.visible = false
	var sergeant_copy_row := row()
	sergeant_loadout_copy_picker = OptionButton.new()
	sergeant_loadout_copy_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sergeant_loadout_copy_picker.tooltip_text = "Set saved equipment for one unit copy. Saved-list matches use these choices for the whole match; edit the list before starting another match."
	sergeant_copy_row.add_child(sergeant_loadout_copy_picker)
	sergeant_loadout_copy_picker.item_selected.connect(_sergeant_loadout_copy_selected)
	var sergeant_rifle_row := row()
	sergeant_rifle_picker = OptionButton.new()
	sergeant_rifle_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sergeant_rifle_picker.tooltip_text = "The Sergeant retains a Bolt Pistol. This selects the source-listed weapon replacing the Bolt Rifle."
	sergeant_rifle_row.add_child(sergeant_rifle_picker)
	var sergeant_melee_row := row()
	sergeant_melee_picker = OptionButton.new()
	sergeant_melee_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sergeant_melee_picker.tooltip_text = "Select the Sergeant's source-listed melee weapon."
	sergeant_melee_row.add_child(sergeant_melee_picker)
	per_model_equipment_controls = VBoxContainer.new()
	per_model_equipment_controls.visible = false
	editor.add_child(per_model_equipment_controls)
	for option: Dictionary in INTERCESSOR_RIFLE_OPTIONS:
		sergeant_rifle_picker.add_item(str(option.label))
		sergeant_rifle_picker.set_item_metadata(sergeant_rifle_picker.item_count - 1, str(option.id))
	for option: Dictionary in INTERCESSOR_MELEE_OPTIONS:
		sergeant_melee_picker.add_item(str(option.label))
		sergeant_melee_picker.set_item_metadata(sergeant_melee_picker.item_count - 1, str(option.id))
	sergeant_rifle_picker.item_selected.connect(func(_index: int): _set_sergeant_loadout_from_controls())
	sergeant_melee_picker.item_selected.connect(func(_index: int): _set_sergeant_loadout_from_controls())
	notes = TextEdit.new()
	notes.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	notes.placeholder_text = "Notes / planned equipment"
	notes.custom_minimum_size.y = 70
	editor.add_child(notes)
	notes.text_changed.connect(_changed)
	label("CHOOSE UNITS")
	chapter_status = label("")
	chapter_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chapter_status.add_theme_font_size_override("font_size", 12)
	chapter_status.tooltip_text = "This preview uses current profiles in the consolidated local catalog. Final match admission remains authoritative and does not certify general army legality."
	query = LineEdit.new()
	query.placeholder_text = "Search units by name"
	editor.add_child(query)
	query.text_changed.connect(func(_text: String): _filter_units())
	role_picker = OptionButton.new()
	for text in ["All categories", "Character", "Battleline", "Dedicated transport", "Other units"]: role_picker.add_item(text)
	editor.add_child(role_picker)
	role_picker.item_selected.connect(func(_index: int): _filter_units())
	unit_picker = ItemList.new()
	unit_picker.custom_minimum_size.y = 190
	editor.add_child(unit_picker)
	unit_picker.item_selected.connect(_select_unit)
	choice_picker = OptionButton.new()
	editor.add_child(choice_picker)
	choice_picker.item_selected.connect(func(_index: int): _refresh_composition_options())
	construction_scope_hint = label("")
	construction_scope_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	construction_scope_hint.add_theme_font_size_override("font_size", 12)
	construction_scope_hint.add_theme_color_override("font_color", Color("f0b46a"))
	construction_scope_hint.visible = false
	composition_hint = label("Source-listed roles. The Chapter Ancient's Banner of Macragge adds 15 pts.")
	composition_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	composition_hint.add_theme_font_size_override("font_size", 12)
	composition_hint.visible = false
	composition_picker = OptionButton.new()
	composition_picker.tooltip_text = "Choose which source-listed roles make up this Victrix Honour Guard unit. Selecting the Chapter Ancient includes its 15-point Banner of Macragge."
	composition_picker.visible = false
	editor.add_child(composition_picker)
	composition_picker.item_selected.connect(func(_index: int): _refresh_addition_summary())
	addition_summary = label("Select a unit to preview the addition.")
	var additions := row()
	copies = SpinBox.new()
	copies.min_value = 1
	copies.max_value = 20
	copies.step = 1
	copies.prefix = "Units "
	copies.custom_minimum_size.x = 130
	copies.value_changed.connect(func(_value: float): _refresh_addition_summary())
	additions.add_child(copies)
	add_button = button("Add unit(s)", _add, additions)
	catalog_totals = label("")
	button("Back to roster", func(): _scroll_to(summary_label))
	label("Construction uses reconciled local e11 profiles. Pending and historical profiles are excluded. Complete army legality and final network validation remain pending.")
	visual_header = label("MINIATURE APPEARANCE")
	visual_header.add_theme_font_size_override("font_size", 15)
	visual_header.add_theme_color_override("font_color", Color("d7b96d"))
	visual_notice = label("Each unit shares one appearance by default. Use a model override only for a distinct role or loadout sculpt.")
	var visual_controls := row()
	visual_copy_picker = OptionButton.new()
	visual_copy_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	visual_controls.add_child(visual_copy_picker)
	visual_copy_picker.item_selected.connect(func(_index: int):
		if selected_entry_index >= 0 and selected_entry_index < draft.entries.size():
			var item: Dictionary = draft.entries[selected_entry_index]
			var models := maxi(1, int(item.get("models", 1)))
			var copy_index := int(visual_copy_picker.get_item_metadata(visual_copy_picker.selected))
			var model_index := posmod(preview_slot, models)
			_preview_entry(item, copy_index * models + model_index)
		_render_visual_slots()
	)
	visual_download_button = button("Prepare appearances", _download_unit_variants, visual_controls)
	automatic_appearance_toggle = CheckBox.new()
	automatic_appearance_toggle.text = "Automatically prepare added units"
	automatic_appearance_toggle.tooltip_text = "Prepare appearances for up to four unit copies when a unit entry is added. Every model inherits the unit appearance unless it has an explicit sculpt override. Existing army paint choices take priority."
	editor.add_child(automatic_appearance_toggle)
	if model_imports != null:
		model_imports.automatic_finished.connect(func(_ready: int, _total: int, _summary: String):
			call_deferred("_prepare_added_units")
			call_deferred("_flush_pending_equipment_visual_preparation")
		)
		model_imports.variants_changed.connect(func(_definition: String):
			call_deferred("_prepare_added_units")
			call_deferred("_flush_pending_equipment_visual_preparation")
		)
		model_imports.downloader.finished.connect(func(_result: Dictionary):
			call_deferred("_prepare_added_units")
			call_deferred("_flush_pending_equipment_visual_preparation")
		)
	palette_button = button("Add selected paint to army palette", _toggle_palette_choice)
	palette_button.tooltip_text = "Choose and preview a ForceOrg variant, then add it to the palette for this unit type. Unit copies may cycle through palette choices. Models inherit their unit choice unless one has an explicit sculpt override. Manual unit choices take priority."
	palette_notice = label("Army palette · No unit types configured.")
	palette_prepare_button = button("Prepare army palette", _prepare_army_palette)
	palette_prepare_button.disabled = true
	visual_models = VBoxContainer.new()
	visual_models.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	editor.add_child(visual_models)
	editor.visible = false
	build_parent = self
	source.changed.connect(_catalog_changed)
	_render_profiles()
	_render_draft()
	_organize_workshop()
	source.select_edition("11e")

func _organize_workshop() -> void:
	# Reuse every existing control and callback. Only presentation ownership changes.
	var workshop_theme := UiTheme.build()
	workshop_theme.set_constant("separation", "VBoxContainer", 8)
	workshop_theme.set_constant("separation", "HBoxContainer", 8)
	var compact_btn := UiTheme.make_box(UiTokens.SURFACE_RAISED, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 10, 6)
	var compact_btn_hover := UiTheme.make_box(UiTokens.SURFACE_ACTIVE, UiTokens.GOLD_BRIGHT, UiTokens.RADIUS_MD, 1, 10, 6)
	var compact_btn_pressed := UiTheme.make_box(UiTokens.SURFACE_ACTIVE.darkened(0.08), UiTokens.GOLD, UiTokens.RADIUS_MD, 2, 10, 6)
	var compact_btn_disabled := UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.BORDER_SUBTLE, UiTokens.RADIUS_MD, 1, 10, 6)
	for control_type in ["Button", "OptionButton", "MenuButton"]:
		workshop_theme.set_stylebox("normal", control_type, compact_btn)
		workshop_theme.set_stylebox("hover", control_type, compact_btn_hover)
		workshop_theme.set_stylebox("pressed", control_type, compact_btn_pressed)
		workshop_theme.set_stylebox("disabled", control_type, compact_btn_disabled)
	workshop_theme.set_stylebox("panel", "PanelContainer", UiTheme.make_box(UiTokens.SURFACE_BASE, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 12, 8))
	workshop_theme.set_stylebox("panel", "TabContainer", UiTheme.make_box(UiTokens.SURFACE_BASE, UiTokens.border_default(), UiTokens.RADIUS_MD, 1, 12, 8))
	theme = workshop_theme
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	editor.add_theme_constant_override("separation", 6)
	library_workspace = HBoxContainer.new()
	library_workspace.size_flags_vertical = Control.SIZE_EXPAND_FILL
	library_workspace.add_theme_constant_override("separation", 12)
	add_child(library_workspace)
	overview.reparent(library_workspace)
	overview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	overview.size_flags_stretch_ratio = 1.45
	library_preview = VBoxContainer.new()
	library_preview.custom_minimum_size.x = 340
	library_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	library_preview.size_flags_stretch_ratio = 1.0
	library_workspace.add_child(library_preview)
	saved_lists_view.custom_minimum_size.y = 180
	saved_lists_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var original := editor.get_children()
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	editor.add_child(header)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.size_flags_stretch_ratio = 0.9
	header.add_child(identity)
	name_input.reparent(identity)
	var budget := VBoxContainer.new()
	budget.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	budget.size_flags_stretch_ratio = 1.2
	budget.add_theme_constant_override("separation", 4)
	header.add_child(budget)
	summary_label.reparent(budget)
	summary_label.add_theme_font_size_override("font_size", 14)
	points_meter = ProgressBar.new()
	points_meter.custom_minimum_size.y = 6
	points_meter.show_percentage = false
	points_meter.add_theme_stylebox_override("background", UiTheme.make_box(UiTokens.SURFACE_WELL, UiTokens.border_default(), UiTokens.RADIUS_PILL, 1, 0, 0))
	points_meter.add_theme_stylebox_override("fill", UiTheme.make_box(UiTokens.GOLD, Color.TRANSPARENT, UiTokens.RADIUS_PILL, 0, 0, 0))
	budget.add_child(points_meter)
	var setup_bar := HBoxContainer.new()
	setup_bar.add_theme_constant_override("separation", 8)
	editor.add_child(setup_bar)
	var faction_badge := label("Faction:", setup_bar)
	faction_badge.add_theme_color_override("font_color", UiTokens.INK_SECONDARY)
	faction_picker.reparent(setup_bar)
	faction_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	faction_picker.custom_minimum_size.x = 180
	var size_badge := label("Points:", setup_bar)
	size_badge.add_theme_color_override("font_color", UiTokens.INK_SECONDARY)
	category_picker.reparent(setup_bar)
	category_picker.custom_minimum_size.x = 155
	points_limit.reparent(setup_bar)
	points_limit.custom_minimum_size.x = 90
	var footer := HBoxContainer.new()
	compact_navigation = OptionButton.new()
	for title in ["Unit catalog", "Current roster", "Unit inspector"]: compact_navigation.add_item(title)
	compact_navigation.visible = false
	editor.add_child(compact_navigation)
	compact_navigation.item_selected.connect(func(_index: int): _layout_workspace())
	compact_nav_bar = HBoxContainer.new()
	compact_nav_bar.visible = false
	editor.add_child(compact_nav_bar)
	compact_nav_buttons.clear()
	var compact_titles := ["Catalog", "Roster", "Inspector"]
	for nav_index in range(compact_titles.size()):
		var nav_btn := Button.new()
		nav_btn.text = compact_titles[nav_index]
		nav_btn.toggle_mode = true
		nav_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav_btn.custom_minimum_size.y = 32
		nav_btn.pressed.connect(func():
			compact_navigation.select(nav_index)
			_layout_workspace()
		)
		compact_nav_bar.add_child(nav_btn)
		compact_nav_buttons.append(nav_btn)
	left_pane_bar = HBoxContainer.new()
	left_pane_bar.visible = false
	left_roster_tab = Button.new()
	left_roster_tab.text = "Current roster"
	left_roster_tab.toggle_mode = true
	left_roster_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_roster_tab.custom_minimum_size.y = 32
	left_roster_tab.pressed.connect(func(): _set_left_pane_mode(1))
	left_pane_bar.add_child(left_roster_tab)
	left_catalog_tab = Button.new()
	left_catalog_tab.text = "+ Add units"
	left_catalog_tab.toggle_mode = true
	left_catalog_tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_catalog_tab.custom_minimum_size.y = 32
	left_catalog_tab.pressed.connect(func(): _set_left_pane_mode(0))
	left_pane_bar.add_child(left_catalog_tab)
	workspace_columns = HBoxContainer.new()
	workspace_columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	workspace_columns.add_theme_constant_override("separation", 10)
	editor.add_child(workspace_columns)
	catalog_region = _workspace_region("UNIT CATALOG", 0.9)
	roster_region = _workspace_region("CURRENT ROSTER", 0.9)
	inspector_region = _workspace_region("UNIT INSPECTOR", 1.45)
	miniature_preview = preload("res://scripts/ui/miniature_preview.gd").new()
	inspector_region.add_child(miniature_preview)
	miniature_preview.custom_minimum_size.x = 236
	miniature_preview.surface.custom_minimum_size = Vector2(236, 188)
	miniature_preview.caption.add_theme_font_size_override("font_size", 12)
	preview_model_input = SpinBox.new()
	preview_model_input.prefix = "Inspect #"
	preview_model_input.min_value = 1
	preview_model_input.max_value = 1
	preview_model_input.step = 1
	preview_model_input.tooltip_text = "Choose which miniature in this unit copy to preview (1 = Sergeant/leader). Preview only; does not change squad size, equipment or points."
	preview_model_input.visible = false
	inspector_region.add_child(preview_model_input)
	preview_model_input.value_changed.connect(func(value: float):
		if preview_entry.is_empty(): return
		var models := maxi(1, int(preview_entry.get("models", 1)))
		var copy_index := 0
		if visual_copy_picker != null and visual_copy_picker.selected >= 0:
			copy_index = int(visual_copy_picker.get_item_metadata(visual_copy_picker.selected))
		_preview_entry(preview_entry, copy_index * models + int(value) - 1)
		if editor_tabs.current_tab == 2:
			ArmyBuilderVisualGallery.refresh_for_inspected_model(self, copy_index, int(value) - 1)
	)
	editor_tabs = TabContainer.new()
	editor_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inspector_region.add_child(editor_tabs)
	var pages := {}
	# Unit tab: pinned 3D preview on the left, scrollable size & equipment on the right.
	var unit_workspace := HBoxContainer.new()
	unit_workspace.name = "Unit"
	unit_workspace.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_workspace.size_flags_vertical = Control.SIZE_EXPAND_FILL
	unit_workspace.add_theme_constant_override("separation", 12)
	editor_tabs.add_child(unit_workspace)
	unit_preview_column = VBoxContainer.new()
	unit_preview_column.custom_minimum_size.x = 242
	unit_preview_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	unit_workspace.add_child(unit_preview_column)
	unit_details_scroll = ScrollContainer.new()
	unit_details_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	unit_details_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_details_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	unit_workspace.add_child(unit_details_scroll)
	unit_details_column = VBoxContainer.new()
	unit_details_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_details_scroll.add_child(unit_details_column)
	pages["Unit"] = unit_details_column
	# Add tab: scrollable candidate preview + options.
	var add_scroll := ScrollContainer.new()
	add_scroll.name = "Add"
	add_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_scroll.custom_minimum_size.y = 120
	editor_tabs.add_child(add_scroll)
	var add_page := VBoxContainer.new()
	add_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_scroll.add_child(add_page)
	pages["Add"] = add_page
	# Appearance tab: direct split container (no outer ScrollContainer!) so 3D preview stays pinned.
	appearance_workspace = HBoxContainer.new()
	appearance_workspace.name = "Appearance"
	appearance_workspace.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	appearance_workspace.size_flags_vertical = Control.SIZE_EXPAND_FILL
	appearance_workspace.add_theme_constant_override("separation", 12)
	editor_tabs.add_child(appearance_workspace)
	pages["Appearance"] = appearance_workspace
	# Army settings tab: scrollable.
	var army_scroll := ScrollContainer.new()
	army_scroll.name = "Army"
	army_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	army_scroll.custom_minimum_size.y = 120
	editor_tabs.add_child(army_scroll)
	var army_page := VBoxContainer.new()
	army_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	army_scroll.add_child(army_page)
	pages["Army"] = army_page
	var formation_heading := label("BATTLE FORMATION", pages["Army"])
	formation_heading.add_theme_font_size_override("font_size", 14)
	formation_heading.add_theme_color_override("font_color", Color("d7b96d"))
	label("Warlord candidate", pages["Army"])
	warlord_picker = OptionButton.new()
	warlord_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	warlord_picker.tooltip_text = "Save a Warlord choice with this army. Match preparation rechecks it against the selected rules and any mandatory Warlord requirements."
	pages["Army"].add_child(warlord_picker)
	warlord_picker.item_selected.connect(_set_saved_warlord)
	warlord_status = label("No saved choice · choose during Battle Readiness.", pages["Army"])
	warlord_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label("LEADER / SUPPORT ASSIGNMENTS", pages["Army"])
	leader_source_picker = OptionButton.new()
	leader_source_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	leader_source_picker.tooltip_text = "Choose a Character or Support miniature from this saved army. Match rules recheck the assignment before launch."
	pages["Army"].add_child(leader_source_picker)
	leader_source_picker.item_selected.connect(func(_index: int): _render_saved_leader_controls())
	leader_target_picker = OptionButton.new()
	leader_target_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	leader_target_picker.tooltip_text = "Choose a bodyguard unit copy. Eligibility is checked by the active match rules before launch."
	pages["Army"].add_child(leader_target_picker)
	leader_assignment_button = Button.new()
	leader_assignment_button.text = "Save attachment candidate"
	leader_assignment_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages["Army"].add_child(leader_assignment_button)
	leader_assignment_button.pressed.connect(_save_leader_assignment)
	leader_assignment_view = ItemList.new()
	leader_assignment_view.custom_minimum_size.y = 70
	leader_assignment_view.select_mode = ItemList.SELECT_SINGLE
	leader_assignment_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages["Army"].add_child(leader_assignment_view)
	leader_remove_button = Button.new()
	leader_remove_button.text = "Remove selected assignment"
	leader_remove_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages["Army"].add_child(leader_remove_button)
	leader_remove_button.pressed.connect(_remove_leader_assignment)
	leader_assignment_status = label("Match rules verify each assignment.", pages["Army"])
	leader_assignment_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	appearance_preview_column = VBoxContainer.new()
	appearance_preview_column.custom_minimum_size.x = 242
	appearance_preview_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	appearance_workspace.add_child(appearance_preview_column)
	appearance_gallery_column = VBoxContainer.new()
	appearance_gallery_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	appearance_gallery_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	appearance_workspace.add_child(appearance_gallery_column)
	miniature_preview.reparent(appearance_preview_column)
	preview_model_input.reparent(appearance_preview_column)
	addition_panel = pages["Add"]
	var destination := "Army"
	var roster_actions_row := HBoxContainer.new()
	roster_actions_row.add_theme_constant_override("separation", 6)
	for control in original:
		if control in [name_input, summary_label, faction_picker]: continue
		if control is Label and control.text == "Army / faction":
			control.hide()
			continue
		if control == save_status:
			control.reparent(footer)
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			continue
		if control is HBoxContainer and control.get_child_count() > 0 and control.get_child(0) is Button:
			if control.get_child(0).text == "← Armies":
				control.reparent(header)
				header.move_child(control, 0)
				control.get_child(1).hide()
				continue
			if control.get_child(0).text == "Save list":
				control.reparent(footer)
				continue
		if control == notice:
			control.reparent(editor)
			control.max_lines_visible = 2
			control.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			control.add_theme_font_size_override("font_size", 13)
			control.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
			continue
		if control == catalog_boundary:
			control.reparent(editor)
			control.add_theme_font_size_override("font_size", 13)
			continue
		if control == notes:
			control.reparent(pages["Army"])
			continue
		if control is Label:
			if control.text == "List units": destination = "Unit"
			elif control.text == "CHOOSE UNITS": destination = "Add"
			elif control.text == "MINIATURE APPEARANCE": destination = "Appearance"
		if control in [chapter_status, query, role_picker, unit_picker]:
			control.reparent(catalog_region)
		elif control == entries:
			control.reparent(roster_region)
		elif control is Button and control.text in ["Remove selected entry", "Recalculate costs from current catalog"]:
			if control.text == "Remove selected entry": control.text = "Remove unit"
			elif control.text == "Recalculate costs from current catalog": control.text = "Recalculate costs"
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			control.custom_minimum_size.y = 34
			control.reparent(roster_actions_row)
		elif control is Button and control.text in ["Find / add units ↓", "Back to roster"]:
			control.hide()
			control.reparent(pages["Army"])
		elif control is Label and control.text in ["List units", "CHOOSE UNITS", "MINIATURE APPEARANCE"]:
			control.hide()
			control.reparent(pages[destination])
		else:
			control.reparent(pages[destination])
	roster_region.add_child(roster_actions_row)
	# Organize Appearance tab cleanly: copy picker in preview column; gallery expands; secondary actions compact in one footer row.
	if visual_copy_picker != null:
		visual_copy_picker.reparent(appearance_preview_column)
	if visual_header != null:
		visual_header.hide()
		visual_header.reparent(appearance_gallery_column)
	if visual_notice != null:
		visual_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		visual_notice.visible = true
		visual_notice.reparent(appearance_gallery_column)
	if visual_models != null:
		visual_models.size_flags_vertical = Control.SIZE_EXPAND_FILL
		visual_models.reparent(appearance_gallery_column)
	var appearance_footer := HBoxContainer.new()
	appearance_footer.add_theme_constant_override("separation", 6)
	appearance_gallery_column.add_child(appearance_footer)
	if visual_download_button != null:
		visual_download_button.text = "Prepare"
		visual_download_button.custom_minimum_size.y = 32
		visual_download_button.reparent(appearance_footer)
	if palette_button != null:
		palette_button.text = "Palette +"
		palette_button.custom_minimum_size.y = 32
		palette_button.reparent(appearance_footer)
	if palette_prepare_button != null:
		palette_prepare_button.hide()
		palette_prepare_button.reparent(pages["Army"])
	if palette_notice != null:
		palette_notice.hide()
		palette_notice.reparent(pages["Army"])
	if automatic_appearance_toggle != null:
		automatic_appearance_toggle.reparent(pages["Army"])
	# Size controls are contextual and remain separate from add-copy controls.
	var size_row := entry_models_input.get_parent()
	unit_size_controls = VBoxContainer.new()
	pages["Unit"].add_child(unit_size_controls)
	var sizes := HBoxContainer.new()
	sizes.add_theme_constant_override("separation", 6)
	unit_size_controls.add_child(sizes)
	for control in [entry_models_input, entry_copies_input]:
		control.custom_minimum_size.x = 100
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		control.reparent(sizes)
	for control in size_row.get_children():
		if control is Button:
			control.text = "Apply"
			control.custom_minimum_size.y = 32
		control.reparent(sizes)
	size_row.queue_free()
	appearance_button = button("Choose appearance", _open_entry_appearance, pages["Unit"])
	appearance_button.custom_minimum_size.y = 32
	import_button = button("Import…", func(): import_requested.emit(), appearance_footer)
	import_button.custom_minimum_size.y = 32
	import_button.tooltip_text = "Open advanced miniature import and local model catalog."
	roster_empty = label("Your roster is empty.
Click + Add units to search the catalog and add units.", roster_region)
	roster_empty.add_theme_font_size_override("font_size", 14)
	roster_empty.add_theme_color_override("font_color", WorkspaceTheme.MUTED)
	roster_region.move_child(roster_empty, 1)
	entries.custom_minimum_size = Vector2(0, 130)
	entries.size_flags_vertical = Control.SIZE_EXPAND_FILL
	unit_picker.custom_minimum_size = Vector2(0, 80)
	unit_picker.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chapter_status.max_lines_visible = 1
	chapter_status.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	copies.get_parent().reparent(catalog_region)
	unit_picker.allow_reselect = true
	entries.allow_reselect = true
	unit_picker.item_selected.connect(func(_index: int):
		candidate_preview = true
		editor_tabs.current_tab = 1
		_show_catalog_preview()
		compact_navigation.select(2)
		_layout_workspace()
	)
	entries.item_selected.connect(func(_index: int):
		candidate_preview = false
		editor_tabs.current_tab = 0
		compact_navigation.select(2)
		_layout_workspace()
	)
	editor.add_child(footer)
	var next := button("New match →", func(): _request_editor_action(func(): new_match_requested.emit()), footer)
	next.tooltip_text = "Save this army, then choose saved armies in match setup."
	WorkspaceTheme.decorate_button(save_button, "save", true)
	WorkspaceTheme.decorate_button(add_button, "confirm", true)
	WorkspaceTheme.decorate_button(refresh_button, "reload")
	WorkspaceTheme.decorate_button(cancel_button, "close")
	if import_button != null:
		WorkspaceTheme.decorate_button(import_button, "miniatures")
	WorkspaceTheme.decorate_button(next, "new_match", true)
	for control in [choice_picker, composition_picker, enhancement_picker, faction_picker, role_picker]:
		control.fit_to_longest_item = false
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	editor.visibility_changed.connect(_update_inspector_mode)
	editor_tabs.tab_changed.connect(_inspector_tab_changed)
	resized.connect(_layout_workspace)
	_render_saved_warlord_control()
	_render_saved_leader_controls()
	_render_summary()
	_update_inspector_mode()
	_layout_workspace()

func _set_left_pane_mode(mode_index: int) -> void:
	left_pane_mode = clampi(mode_index, 0, 1)
	if left_roster_tab != null: left_roster_tab.button_pressed = left_pane_mode == 1
	if left_catalog_tab != null: left_catalog_tab.button_pressed = left_pane_mode == 0
	_layout_workspace()

func _workspace_region(title: String, ratio: float) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = ratio
	workspace_columns.add_child(panel)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 6)
	panel.add_child(column)
	WorkspaceTheme.heading(column, title)
	return column

func _layout_workspace() -> void:
	if workspace_columns == null: return
	# Three responsive tiers:
	#   >= 1560px: 3 columns (Catalog + Roster + Inspector)
	#   1040..1559px (incl. 1280x800): 2 columns (Roster/Catalog switcher + Inspector always visible)
	#   < 1040px: 1 column with segmented navigation bar
	var wide := size.x >= 1560
	var two_column := size.x >= 1040 and not wide
	var narrow := size.x < 1040
	compact_navigation.visible = narrow
	if compact_nav_bar != null:
		compact_nav_bar.visible = narrow
		for index in range(compact_nav_buttons.size()):
			compact_nav_buttons[index].button_pressed = compact_navigation.selected == index
	if left_pane_bar != null:
		left_pane_bar.visible = two_column
		if two_column:
			var target_region := roster_region if left_pane_mode == 1 else catalog_region
			if left_pane_bar.get_parent() != target_region:
				if left_pane_bar.get_parent() != null: left_pane_bar.reparent(target_region)
				else: target_region.add_child(left_pane_bar)
			target_region.move_child(left_pane_bar, 0)
			left_roster_tab.button_pressed = left_pane_mode == 1
			left_catalog_tab.button_pressed = left_pane_mode == 0
	if wide:
		for index in 3: workspace_columns.get_child(index).visible = true
	elif two_column:
		workspace_columns.get_child(0).visible = left_pane_mode == 0
		workspace_columns.get_child(1).visible = left_pane_mode == 1
		workspace_columns.get_child(2).visible = true
	else:
		for index in 3:
			workspace_columns.get_child(index).visible = compact_navigation.selected == index

func _preview_request_current(ticket: int) -> bool:
	return ArmyBuilderWorkshop.preview_request_current(self, ticket)

func _exit_tree() -> void:
	preview_generation += 1
	appearance_generation += 1
	preview_busy = false

func _show_catalog_preview() -> void:
	if selected_unit.is_empty() or miniature_preview == null: return
	preview_generation += 1
	var ticket := preview_generation
	var item := selected_unit.duplicate(true)
	var current := _preview_request_current.bind(ticket)
	preview_busy = true
	miniature_preview.show_model(item, null, false)
	miniature_preview.title.text = "Catalog · " + str(item.name)
	miniature_preview.caption.text = "Loading local miniature…"
	miniature_preview.surface.visible = false
	miniature_preview.camera_controls.visible = false
	preview_model_input.hide()
	var visual: Node3D = null
	if model_imports != null:
		var definition := str(item.id)
		var prefer_user_default := bool(model_imports.has_user_linked_mapping(definition)) if model_imports.has_method("has_user_linked_mapping") else false
		var suppress_automatic := bool(model_imports.prefers_builtin(definition)) if model_imports.has_method("prefers_builtin") else false
		if prefer_user_default:
			visual = await model_imports.preview_visual_for_async(definition, current)
		if visual == null and not suppress_automatic and model_imports.has_method("automatic_variants_for"):
			for automatic_choice: String in model_imports.automatic_variants_for(definition, 0):
				visual = await model_imports.preview_variant_for_async(automatic_choice, current)
				if visual != null: break
		if visual == null and not prefer_user_default and not suppress_automatic:
			visual = await model_imports.preview_visual_for_async(definition, current)
	if not current.call():
		if visual != null: visual.free()
		return
	preview_busy = false
	miniature_preview.show_model(ArmyBuilderVisualGallery._enrich_preview_item(self, item), visual, visual != null)
	miniature_preview.title.text = "Catalog · " + str(item.name)

func _inspector_tab_changed(index: int) -> void:
	_update_inspector_mode()
	if index == 1 and not selected_unit.is_empty():
		candidate_preview = true
		_show_catalog_preview()
	elif candidate_preview:
		_preview_entry(preview_entry, preview_slot)
	if index == 2: _render_visual_slots()

func _equipment_variant_for_preview(role_unit: Dictionary, source_family: String) -> String:
	return ArmyBuilderVisualGallery.equipment_variant_for_preview(self, role_unit, source_family)
func _preview_entry(item: Dictionary, slot: int = 0) -> void:
	await ArmyBuilderVisualGallery.preview_entry(self, item, slot)
func _necron_visual_weapon(source: String, weapon_id: String) -> Dictionary:
	return ArmyBuilderVisualGallery.necron_visual_weapon(self, source, weapon_id)
func _update_palette_status(item: Dictionary, slot: int) -> void:
	ArmyBuilderVisualGallery.update_palette_status(self, item, slot)
func _prepare_added_units() -> void:
	if pending_appearance_units.is_empty() or model_imports == null: return
	if not automatic_appearance_toggle.button_pressed:
		pending_appearance_units.clear()
		return
	if model_imports.automatic_running or model_imports.variant_download_active or model_imports.downloader.busy: return
	var requests := {}
	var definitions: Array[String] = []
	var palette: Dictionary = draft.get("visual_palette", {})
	var seen_equipped := {}
	for item: Dictionary in draft.entries:
		var definition := str(item.unit_id)
		if definition not in pending_appearance_units: continue
		if definition not in definitions:
			definitions.append(definition)
			requests[definition] = {"count": 0, "manual": palette.get(definition, []).duplicate(), "all_role_variants": true, "role_families": [], "equipped_units": []}
		var request: Dictionary = requests[definition]
		var copies := maxi(1, int(item.get("copies", 1)))
		var models := maxi(1, int(item.get("models", 1)))
		for copy_index in range(copies):
			var shared_variant: String = Roster.unit_visual_variant(item, copy_index)
			var palette_variant: String = Roster.palette_variant(draft, definition, _appearance_index_for(item, copy_index))
			var family_id: String = shared_variant if not shared_variant.is_empty() else palette_variant
			var family: String = model_imports.visual_family_for(family_id, definition, copy_index)
			if not family.is_empty() and family not in request.role_families:
				request.role_families.append(family)
			for model_index in range(models):
				if not Roster.model_visual_override(item, copy_index, model_index).is_empty(): continue
				var role_unit := LocalVisualVariants.build_roster_model_role_unit(item, copy_index, model_index, definition)
				if not role_unit.is_empty():
					var sig := LocalVisualVariants.visual_loadout_signature(role_unit)
					if not seen_equipped.has(sig):
						seen_equipped[sig] = true
						request.equipped_units.append(role_unit)
		if not palette.has(definition): requests[definition].count = mini(int(requests[definition].count) + int(item.copies), 4)
	pending_appearance_units.clear()
	if not definitions.is_empty(): model_imports.prepare_armies(definitions, false, false, requests)

func _auto_equipment_download_enabled() -> bool:
	if automatic_appearance_toggle != null and automatic_appearance_toggle.button_pressed:
		return true
	return is_auto_download_enabled.is_valid() and bool(is_auto_download_enabled.call())

func _queue_equipment_visual_preparation(role_unit: Dictionary, source_family: String) -> void:
	if model_imports == null or role_unit.is_empty() or not _auto_equipment_download_enabled(): return
	if model_imports.catalog.is_empty() and model_imports.source_path.text.strip_edges().is_empty(): return
	var key := LocalVisualVariants.visual_loadout_signature(role_unit) + "|" + source_family.strip_edges().to_lower()
	if prepared_equipment_visual_keys.has(key): return
	if model_imports.automatic_running or model_imports.variant_download_active or (model_imports.downloader != null and model_imports.downloader.busy):
		pending_equipment_visual_request = {"role_unit": role_unit.duplicate(true), "source_family": source_family, "key": key}
		return
	prepared_equipment_visual_keys[key] = true
	if model_imports.has_method("prepare_equipment_variant_for"):
		model_imports.prepare_equipment_variant_for(role_unit, source_family)

func _flush_pending_equipment_visual_preparation() -> void:
	if pending_equipment_visual_request.is_empty() or model_imports == null: return
	if model_imports.automatic_running or model_imports.variant_download_active or (model_imports.downloader != null and model_imports.downloader.busy): return
	var req := pending_equipment_visual_request.duplicate(true)
	pending_equipment_visual_request.clear()
	var key := str(req.get("key", ""))
	if not key.is_empty(): prepared_equipment_visual_keys[key] = true
	if model_imports.has_method("prepare_equipment_variant_for"):
		model_imports.prepare_equipment_variant_for(req.get("role_unit", {}), str(req.get("source_family", "")))

func _prepare_army_palette() -> void:
	if model_imports == null: return
	var palette: Dictionary = draft.get("visual_palette", {})
	var requests := {}
	for item: Dictionary in draft.get("entries", []):
		var definition := str(item.get("unit_id", ""))
		if palette.has(definition):
			requests[definition] = {"count": 0, "manual": palette[definition]}
	if not requests.is_empty():
		var definitions: Array[String] = []
		model_imports.prepare_armies(definitions, false, false, requests)

func _toggle_palette_choice() -> void:
	if selected_entry_index < 0 or selected_entry_index >= draft.entries.size(): return
	var item: Dictionary = draft.entries[selected_entry_index]
	var models := maxi(1, int(item.get("models", 1)))
	var copy_index := floori(float(preview_slot) / float(models))
	var chosen := Roster.unit_visual_variant(item, copy_index)
	if chosen.is_empty(): return
	var palette: Dictionary = draft.get("visual_palette", {})
	var definition := str(item.unit_id)
	var choices: Array = palette.get(definition, [])
	if chosen in choices: choices.erase(chosen)
	elif choices.size() < 16: choices.append(chosen)
	if choices.is_empty(): palette.erase(definition)
	else: palette[definition] = choices
	draft.visual_palette = palette
	dirty = true
	_preview_entry(item, preview_slot)
	_render_summary()

func _update_inspector_mode() -> void:
	if addition_panel == null: return
	resume_draft_button.visible = dirty
	library_workspace.visible = not editor.visible
	appearance_button.visible = editor.visible and not preview_entry.is_empty()
	if roster_empty != null: roster_empty.visible = draft.entries.is_empty()
	if notice != null: notice.visible = not notice.text.strip_edges().is_empty()
	if library_notice != null: library_notice.visible = not library_notice.text.strip_edges().is_empty()
	if unit_size_controls != null: unit_size_controls.visible = selected_entry_index >= 0 and selected_entry_index < draft.entries.size()
	enhancement_picker.visible = selected_entry_index >= 0 and selected_entry_index < draft.entries.size()
	var preview_host: Node = library_preview
	if editor.visible:
		if editor_tabs.current_tab == 0 and unit_preview_column != null:
			preview_host = unit_preview_column
		elif editor_tabs.current_tab == 2 and appearance_preview_column != null:
			preview_host = appearance_preview_column
		else:
			var tab_root := editor_tabs.get_child(editor_tabs.current_tab)
			preview_host = tab_root.get_child(0) if tab_root is ScrollContainer and tab_root.get_child_count() > 0 else tab_root
	if miniature_preview.get_parent() != preview_host: miniature_preview.reparent(preview_host)
	preview_host.move_child(miniature_preview, 0)
	if preview_model_input.get_parent() != preview_host: preview_model_input.reparent(preview_host)
	preview_host.move_child(preview_model_input, 1)
	if editor.visible and editor_tabs.current_tab == 0 and unit_size_controls != null and unit_details_column != null:
		unit_details_column.move_child(unit_size_controls, 0)

func _open_entry_appearance() -> void:
	if not editor.visible or selected_entry_index < 0 or selected_entry_index >= draft.entries.size(): return
	reveal_appearance_when_ready = true
	if size.x >= 1040:
		_set_left_pane_mode(1)
	if size.x < 1040:
		compact_navigation.select(2)
		_layout_workspace()
	var count := maxi(1, int(draft.entries[selected_entry_index].models))
	visual_copy_picker.select(clampi(preview_slot / count, 0, maxi(0, visual_copy_picker.item_count - 1)))
	if editor_tabs.current_tab != 2: editor_tabs.current_tab = 2
	else: _render_visual_slots()

func _sync() -> void:
	if updating: return
	draft.name = name_input.text.strip_edges()
	draft.category = category_picker.get_selected_metadata()
	draft.points_limit = int(points_limit.value)
	draft.allow_allies = allies.button_pressed
	draft.notes = notes.text
	for item: Dictionary in draft.entries: _ensure_visual_slots(item)
	Roster.normalize_formation_assignments(draft)

func _changed() -> void:
	if updating: return
	_sync()
	dirty = true
	save_error = ""
	_render_summary()

func _render_summary() -> void:
	ArmyBuilderWorkshop.render_summary(self)

func _refresh_addition_summary() -> void:
	if addition_summary == null or copies == null: return
	if selected_unit.is_empty() or choice_picker.selected < 0 or choice_picker.selected >= selected_unit.get("options", []).size():
		addition_summary.text = "Select a unit to preview the addition."
		return
	var option: Dictionary = selected_unit.options[choice_picker.selected]
	var selected_composition: Dictionary = composition_picker.get_item_metadata(composition_picker.selected) if composition_picker.visible and composition_picker.selected >= 0 else {}
	var amount := int(copies.value)
	var totals := Roster.summary(draft)
	var count := int(option.get("models", 0))
	var unknown: bool = option.get("cost") == null
	var wargear_cost := int(selected_composition.get("wargear_cost", 0))
	var tiered_addition: Variant = Roster.addition_cost(draft, str(selected_unit.id), option, amount, wargear_cost)
	var added := 0 if unknown else int(tiered_addition)
	var partial: bool = unknown or int(totals.unknown) > 0
	var role_summary := "\nRoles · " + str(selected_composition.get("label", "")) if not selected_composition.is_empty() else ""
	var banner_summary := " (+15 pts per unit for Banner of Macragge)" if wargear_cost > 0 else ""
	addition_summary.text = "To add · %s\n%d units · %s · %s%s%s\nAfter adding: %d / %d pts%s" % [str(selected_unit.name), amount, _model_count_label(count * amount) if count > 0 else "composition pending", "cost unconfirmed" if unknown else "%d pts added" % added, role_summary, banner_summary, int(totals.points) + added, int(draft.points_limit), " · partial" if partial else (" · over budget" if int(totals.points) + added > int(draft.points_limit) else "")]

func _refresh_composition_options() -> void:
	if composition_picker == null: return
	composition_picker.clear()
	composition_picker.visible = false
	composition_hint.visible = false
	if selected_unit.is_empty() or choice_picker.selected < 0 or choice_picker.selected >= selected_unit.get("options", []).size():
		_refresh_addition_summary()
		return
	var models := int(selected_unit.options[choice_picker.selected].get("models", 0))
	for option: Dictionary in selected_unit.get("composition_options", []):
		if int(option.get("models", -1)) != models: continue
		var price := " • +%d pts" % int(option.get("wargear_cost", 0)) if int(option.get("wargear_cost", 0)) > 0 else ""
		composition_picker.add_item(str(option.get("label", "Source-defined roles")) + price)
		composition_picker.set_item_metadata(composition_picker.item_count - 1, option)
		if str(option.get("id", "")) == "ancient-champion": composition_picker.select(composition_picker.item_count - 1)
	composition_picker.visible = composition_picker.item_count > 0
	composition_hint.visible = composition_picker.visible
	if composition_picker.visible and composition_picker.selected < 0: composition_picker.select(0)
	_refresh_addition_summary()

func _scroll_to(control: Control) -> void:
	if editor_tabs != null:
		if control == summary_label: editor_tabs.current_tab = 0
		for index in editor_tabs.get_tab_count():
			if editor_tabs.get_child(index).is_ancestor_of(control): editor_tabs.current_tab = index
	call_deferred("_reveal_control", control)

func _reveal_control(control) -> void:
	if not is_instance_valid(control) or not control is Control or not control.is_inside_tree(): return
	var ancestor: Node = control.get_parent()
	while ancestor != null:
		if ancestor is ScrollContainer:
			ancestor.ensure_control_visible(control)
		ancestor = ancestor.get_parent()
	if control.focus_mode == Control.FOCUS_ALL and control.is_visible_in_tree():
		if not (control is BaseButton and control.disabled): control.grab_focus()

func _render_draft() -> void:
	ArmyBuilderWorkshop.render_draft(self)

func _render_saved_warlord_control() -> void:
	ArmyBuilderWorkshop.render_saved_warlord_control(self)

func _set_saved_warlord(index: int) -> void:
	if updating or warlord_picker == null or index < 0 or index >= warlord_picker.item_count: return
	var model_id := str(warlord_picker.get_item_metadata(index))
	if str(draft.get("warlord_model_id", "")) == model_id: return
	draft.warlord_model_id = model_id
	dirty = true
	save_error = ""
	_render_saved_warlord_control()
	_render_summary()

func _entry_can_be_attached(item: Dictionary) -> bool:
	var role := str(item.get("role", "")).to_lower()
	return "character" in role or "personagem" in role or "support" in role or "suporte" in role

func _render_saved_leader_controls() -> void:
	ArmyBuilderWorkshop.render_saved_leader_controls(self)

func _formation_model_label(model_id: String) -> String:
	for item: Dictionary in draft.get("entries", []):
		var copy_ids := Roster.normalize_copy_instance_ids(item)
		for copy_index in range(int(item.get("copies", 0))):
			for model_index in range(int(item.get("models", 0))):
				if Roster.model_instance_id(item, copy_index, model_index) == model_id:
					return "%s · Unit %d · Model %d" % [str(item.get("name", "Character")), copy_index + 1, model_index + 1]
	return "Unavailable miniature"

func _formation_copy_label(copy_id: String) -> String:
	for item: Dictionary in draft.get("entries", []):
		var copy_ids := Roster.normalize_copy_instance_ids(item)
		for copy_index in range(int(item.get("copies", 0))):
			if str(copy_ids[copy_index]) == copy_id:
				return "%s · Unit %d" % [str(item.get("name", "Unit")), copy_index + 1]
	return "Unavailable unit"

func _save_leader_assignment() -> void:
	if updating or leader_source_picker == null or leader_target_picker == null: return
	if leader_source_picker.selected <= 0 or leader_target_picker.selected <= 0: return
	var leader_model_id := str(leader_source_picker.get_item_metadata(leader_source_picker.selected))
	var target_copy_id := str(leader_target_picker.get_item_metadata(leader_target_picker.selected))
	if leader_model_id.is_empty() or target_copy_id.is_empty(): return
	var assignments: Array = draft.get("leader_assignments", []).duplicate(true)
	var replacement := {"leader_model_id": leader_model_id, "target_copy_id": target_copy_id}
	var replaced := false
	for index in range(assignments.size()):
		var assignment: Variant = assignments[index]
		if assignment is Dictionary and str(assignment.get("leader_model_id", "")) == leader_model_id:
			assignments[index] = replacement
			replaced = true
			break
	if not replaced: assignments.append(replacement)
	draft.leader_assignments = assignments
	_sync()
	var validation := Roster.validate(draft)
	if not validation.is_empty():
		leader_assignment_status.text = validation
		return
	dirty = true
	save_error = ""
	_render_saved_leader_controls()
	_render_summary()

func _remove_leader_assignment() -> void:
	if updating or leader_assignment_view == null: return
	var selected_rows := leader_assignment_view.get_selected_items()
	if selected_rows.is_empty(): return
	var assignments: Array = draft.get("leader_assignments", []).duplicate(true)
	var row: int = int(selected_rows[0])
	if row < 0 or row >= assignments.size(): return
	assignments.remove_at(row)
	draft.leader_assignments = assignments
	_sync()
	dirty = true
	save_error = ""
	_render_saved_leader_controls()
	_render_summary()

func _render_profiles() -> void:
	ArmyBuilderWorkshop.render_profiles(self)

func _find_saved_list(id: String) -> Dictionary:
	for list: Dictionary in store.active().get("lists", []):
		if list.id == id: return list
	return {}

func _select_saved_list(index: int) -> void:
	if index < 0 or index >= saved_lists_view.item_count: return
	selected_saved_id = str(saved_lists_view.get_item_metadata(index))
	_show_saved_detail(selected_saved_id)

func _show_saved_detail(id: String) -> void:
	saved_roster.clear()
	var list := _find_saved_list(id)
	if list.is_empty():
		saved_list_detail.text = "Select an army to inspect its roster and saved points."
		_preview_entry({})
		return
	var totals := Roster.summary(list)
	var lines: Array[String] = ["%s  ·  %s  ·  %s  ·  %d / %d pts  ·  %d units" % [list.name, list.faction, list.edition, totals.points, list.points_limit, totals.units]]
	for index in range(list.entries.size()):
		var entry: Dictionary = list.entries[index]
		var entry_points: Variant = Roster.entry_cost(list.entries, index)
		var composition_label := _composition_label(entry)
		var composition_suffix := " · " + composition_label if not composition_label.is_empty() else ""
		var source_suffix := " · " + str(entry.source_scope) if str(entry.get("source_scope", "")) != "" else ""
		var equipment_suffix := _sergeant_loadout_summary(entry)
		saved_roster.add_item("%d× %s%s · %s%s%s · %s" % [entry.copies, entry.name, source_suffix, _model_count_label(int(entry.models)), composition_suffix, equipment_suffix, "%d pts" % int(entry_points) if entry_points != null else "cost pending"])
	if totals.unknown > 0: lines.append("Some costs are unconfirmed; total is partial.")
	saved_list_detail.text = "\n".join(lines)
	if not list.entries.is_empty():
		saved_roster.select(0)
		if not editor.visible: _preview_entry(list.entries[0])

func _composition_label(entry: Dictionary) -> String:
	var identity := str(entry.get("unit_id", "")).get_slice(":", 3)
	var profile := CurrentMarines.profile(identity)
	var choices: Array = profile.get("composition_options", [])
	if choices.is_empty(): return ""
	var choice_id := str(entry.get("composition_choice_id", "ancient-champion"))
	for option: Dictionary in choices:
		if int(option.get("models", -1)) == int(entry.get("models", 0)) and str(option.get("id", "")) == choice_id:
			return str(option.get("label", "")) + (" · +%d Banner" % int(option.get("wargear_cost", 0)) if int(option.get("wargear_cost", 0)) > 0 else "")
	return ""

func _model_count_label(count: int) -> String:
	return "%d model%s" % [count, "" if count == 1 else "s"]

func _visual_model_role_label(item: Dictionary, model_index: int, copy_index: int = 0) -> String:
	var definition := str(item.get("unit_id", ""))
	if definition.ends_with(":intercessor-squad") and model_index == 0:
		return "Intercessor Sergeant"
	if definition.ends_with(":intercessor-squad"):
		if not item.has("models") or model_index >= int(item.get("models", 0)): return "Model %d" % (model_index + 1)
		return "Intercessor Grenadier" if bool(Roster.model_equipment(item, copy_index, model_index).get("intercessor_grenade_launcher", false)) else "Intercessor Trooper"
	if definition.ends_with(":sanguinary-guard"):
		var inferno := bool(Roster.model_equipment(item, copy_index, model_index).get("sanguinary_guard_inferno_pistol", false))
		return "Sanguinary Guard %d · %s" % [model_index + 1, "Inferno Pistol" if inferno else "Angelus Boltgun"]
	if definition.ends_with(":aggressor-squad"):
		var model_name := "Aggressor Sergeant" if model_index == 0 else "Aggressor %d" % (model_index + 1)
		if not item.has("models") or model_index >= int(item.get("models", 0)): return model_name
		var boltstorm := bool(Roster.model_equipment(item, copy_index, model_index).get("aggressor_boltstorm", false))
		return "%s · %s" % [model_name, "Boltstorm / Fragstorm" if boltstorm else "Flamestorm"]
	if definition.ends_with(":eliminator-squad"):
		return "Eliminator Sergeant" if model_index == 0 else "Eliminator Trooper %d" % model_index
	if definition.ends_with(":hellblaster-squad") and model_index == 0:
		var pistol_choice := str(Roster.model_equipment(item, copy_index, model_index).get("hellblaster_sergeant_pistol", "bolt-pistol"))
		return "Hellblaster Sergeant · %s" % ("Plasma Pistol" if pistol_choice == "plasma-pistol" else "Bolt Pistol")
	if definition.ends_with(":assault-intercessor-squad") and model_index == 0:
		var equipment := Roster.model_equipment(item, copy_index, model_index)
		var pistol_name: String = str({"heavy-bolt-pistol": "Heavy Bolt Pistol", "hand-flamer": "Hand Flamer", "plasma-pistol": "Plasma Pistol"}.get(str(equipment.get("assault_intercessor_sergeant_pistol", "heavy-bolt-pistol")), "Unresolved pistol"))
		var melee_name: String = str({"chainsword": "Chainsword", "power-fist": "Power Fist", "power-weapon": "Power Weapon", "thunder-hammer": "Thunder Hammer"}.get(str(equipment.get("assault_intercessor_sergeant_melee", "chainsword")), "Unresolved melee weapon"))
		return "Assault Intercessor Sergeant · %s · %s" % [pistol_name, melee_name]
	if definition.ends_with(":heavy-intercessor-squad") and model_index > 0:
		return "Heavy Intercessor %d%s" % [model_index + 1, " · Heavy Bolter" if bool(Roster.model_equipment(item, copy_index, model_index).get("heavy_intercessor_bolter", false)) else ""]
	if definition.ends_with(":outrider-squad"):
		var equipment := Roster.model_equipment(item, copy_index, model_index)
		var role_name := "Outrider Sergeant" if model_index == 0 else "Outrider %d" % (model_index + 1)
		if bool(equipment.get("outrider_plasma_pistol", false)): role_name += " · Plasma Pistol"
		return role_name
	if definition.ends_with(":ravenwing-darkshroud"):
		var choice_id := str(Roster.model_equipment(item, copy_index, model_index).get("ravenwing_darkshroud_cannon", "heavy-bolter"))
		return "Ravenwing Darkshroud · %s" % str({"heavy-bolter": "Heavy Bolter", "assault-cannon": "Assault Cannon"}.get(choice_id, "Unresolved weapon"))
	if definition.ends_with(":land-speeder"):
		var choice_id := str(Roster.model_equipment(item, copy_index, model_index).get("land_speeder_cannon", "onslaught"))
		return "Land Speeder · %s" % str({"onslaught": "Onslaught Gatling Cannon", "pyrecannon": "Pyrecannon"}.get(choice_id, "Unresolved weapon"))
	if SavedEquipment.supports(definition):
		var equipment := Roster.model_equipment(item, copy_index, model_index)
		return str(item.get("name", "Model")) + " · " + SavedEquipment.summary(definition, equipment, int(item.get("models", 0)), model_index)
	if definition.ends_with(":land-speeder-vengeance"):
		var choice_id := str(Roster.model_equipment(item, copy_index, model_index).get("land_speeder_vengeance_cannon", "heavy-bolter"))
		return "Land Speeder Vengeance · %s" % str({"heavy-bolter": "Heavy Bolter", "assault-cannon": "Assault Cannon"}.get(choice_id, "Unresolved weapon"))
	if definition.ends_with(":baal-predator"):
		var equipment := Roster.model_equipment(item, copy_index, model_index)
		var primary := str({"twin-assault-cannon": "Twin Assault Cannon", "baal-flamestorm-cannon": "Baal Flamestorm Cannon"}.get(str(equipment.get("baal_predator_primary_cannon", "twin-assault-cannon")), "Unresolved cannon"))
		var sponsons := str({"none": "no sponsons", "heavy-bolters": "two Heavy Bolters", "heavy-flamers": "two Heavy Flamers"}.get(str(equipment.get("baal_predator_sponson_package", "none")), "unresolved sponsons"))
		return "Baal Predator · %s · %s%s%s" % [primary, sponsons, " · Storm Bolter" if bool(equipment.get("baal_predator_storm_bolter", false)) else "", " · Hunter-killer Missile" if bool(equipment.get("baal_predator_hunter_killer_missile", false)) else ""]
	if definition.ends_with(":predator-destructor"):
		var equipment := Roster.model_equipment(item, copy_index, model_index)
		var sponsons := "two Heavy Bolters" if bool(equipment.get("predator_destructor_heavy_bolters", false)) else "two Lascannons"
		return "Predator Destructor · %s%s%s" % [sponsons, " · Storm Bolter" if bool(equipment.get("predator_destructor_storm_bolter", false)) else "", " · Hunter-killer Missile" if bool(equipment.get("predator_destructor_hunter_killer_missile", false)) else ""]
	if definition.ends_with(":predator-annihilator"):
		var equipment := Roster.model_equipment(item, copy_index, model_index)
		var sponsons := "two Heavy Bolters" if bool(equipment.get("predator_annihilator_heavy_bolters", false)) else "two Lascannons"
		return "Predator Annihilator · %s%s%s" % [sponsons, " · Storm Bolter" if bool(equipment.get("predator_annihilator_storm_bolter", false)) else "", " · Hunter-killer Missile" if bool(equipment.get("predator_annihilator_hunter_killer_missile", false)) else ""]
	if definition.ends_with(":inceptor-squad"):
		var choice_id := str(Roster.model_equipment(item, copy_index, model_index).get("inceptor_weapon", "assault-bolters"))
		return "Inceptor %d%s · %s" % [model_index + 1, " · Sergeant" if model_index == 0 else "", str({"assault-bolters": "Assault Bolters", "plasma-exterminators": "Plasma Exterminators"}.get(choice_id, "Unresolved weapon"))]
	if definition.ends_with(":invader-atvs"):
		var multi_melta := bool(Roster.model_equipment(item, copy_index, model_index).get("invader_atv_multi_melta", false))
		return "Invader ATV %d · %s" % [model_index + 1, "Multi-melta" if multi_melta else "Onslaught Gatling Cannon"]
	if definition.ends_with(":scout-squad"):
		var equipment := Roster.model_equipment(item, copy_index, model_index)
		var gun_label := str({"boltgun": "Boltgun", "shotgun": "Shotgun", "sniper-rifle": "Sniper Rifle", "heavy-bolter": "Heavy Bolter", "missile-launcher": "Missile Launcher"}.get(str(equipment.get("scout_gun", "boltgun")), "Unresolved weapon"))
		if model_index == 0:
			var blade_label := "Chainsword" if str(equipment.get("scout_sergeant_blade", "combat-knife")) == "chainsword" else "Combat Knife"
			return "Scout Sergeant · %s · %s" % [gun_label, blade_label]
		return "Scout %d · %s" % [model_index + 1, gun_label]
	if definition.ends_with(":necron-warriors"):
		return "Necron Warrior %d" % (model_index + 1)
	if definition.ends_with(":immortals"):
		return "Immortal %d" % (model_index + 1)
	if definition.ends_with(":canoptek-macrocytes"):
		return "Canoptek Macrocyte %d" % (model_index + 1)
	if definition.ends_with(":canoptek-spyders"):
		return "Canoptek Spyder %d" % (model_index + 1)
	if definition.ends_with(":canoptek-tomb-crawlers"):
		return "Canoptek Tomb Crawler %d" % (model_index + 1)
	return "Model %d" % (model_index + 1)

func _edit_saved_list() -> void:
	if selected_saved_id.is_empty():
		library_notice.text = "Select a saved army first."
		return
	if dirty and selected_saved_id == str(draft.id): _resume_draft()
	else: _request_editor_action(_load_list_by_id.bind(selected_saved_id))

func _resume_draft() -> void:
	editor.visible = true
	overview.visible = false
	_set_left_pane_mode(0 if draft.entries.is_empty() else 1)
	_render_draft()
	name_input.grab_focus()

func _request_editor_action(action: Callable) -> void:
	_sync()
	if not dirty:
		action.call()
		return
	pending_editor_action = action
	unsaved_dialog.dialog_text = "This army has unsaved changes. Save the draft, keep editing, or discard changes before continuing."
	unsaved_dialog.popup_centered(Vector2i(530, 170))
	unsaved_dialog.get_cancel_button().grab_focus()

func _continue_editor_action() -> void:
	var action := pending_editor_action
	pending_editor_action = Callable()
	unsaved_dialog.hide()
	if action.is_valid(): action.call()

func _duplicate_saved_list() -> void:
	if selected_saved_id.is_empty():
		library_notice.text = "Select a saved army first."
		return
	var identity := selected_saved_id
	_request_editor_action(func():
		if source.busy:
			library_notice.text = "Wait for the catalog before duplicating this army."
			return
		_load_list_by_id(identity)
		_save_copy()
	)

func _close_editor() -> void:
	_sync()
	drafts[store.data.active] = draft.duplicate(true)
	editor.visible = false
	overview.visible = true
	_show_saved_detail(selected_saved_id)
	library_notice.text = "Unsaved changes are kept in this session." if dirty else ""

func _ensure_visual_slots(item: Dictionary) -> void:
	Roster.normalize_copy_instance_ids(item)
	Roster.normalize_visual_variants(item)
	Roster.normalize_model_visual_overrides(item)
	Roster.normalize_model_visual_selection_modes(item)
	Roster.normalize_model_equipment(item)

func _select_entry(index: int) -> void:
	selected_entry_index = index
	visual_copy_picker.clear()
	if index < 0 or index >= draft.entries.size():
		_render_sergeant_loadout_controls(0)
		_render_visual_slots()
		return
	var item: Dictionary = draft.entries[index]
	_preview_entry(item)
	entry_models_input.value = int(item.models)
	entry_copies_input.value = int(item.copies)
	_refresh_enhancement_picker(item)
	for copy in range(int(item.copies)):
		visual_copy_picker.add_item("Unit %d appearance" % (copy + 1))
		visual_copy_picker.set_item_metadata(copy, copy)
	visual_copy_picker.select(0)
	visual_notice.text = "Choose a local paint appearance per unit copy. A Sergeant's supported loadout sculpt follows its saved equipment choice. Visual files and mapping IDs remain local."
	_render_sergeant_loadout_controls(0)
	_render_visual_slots()

func _sergeant_loadout_copy_selected(index: int) -> void:
	ArmyBuilderWorkshop.sergeant_loadout_copy_selected(self, index)

func _set_necron_model_weapon_from_controls(_selected_option: int, model_index: int, picker: OptionButton, is_warrior: bool) -> void:
	ArmyBuilderEquipmentControls.set_necron_model_weapon_from_controls(self, _selected_option, model_index, picker, is_warrior)
func _set_canoptek_macrocyte_loadout(_selected_option: int, model_index: int, picker: OptionButton) -> void:
	ArmyBuilderEquipmentControls.set_canoptek_macrocyte_loadout(self, _selected_option, model_index, picker)
func _set_canoptek_spyder_equipment(toggled: bool, model_index: int, field: String, checkbox: CheckBox) -> void:
	ArmyBuilderEquipmentControls.set_canoptek_spyder_equipment(self, toggled, model_index, field, checkbox)
func _set_canoptek_tomb_crawler_loadout(_selected_option: int, model_index: int, picker: OptionButton) -> void:
	ArmyBuilderEquipmentControls.set_canoptek_tomb_crawler_loadout(self, _selected_option, model_index, picker)
func _set_necron_vehicle_loadout(_selected_option: int, model_index: int, picker: OptionButton) -> void:
	ArmyBuilderEquipmentControls.set_necron_vehicle_loadout(self, _selected_option, model_index, picker)
func _sergeant_loadout_summary(item: Dictionary) -> String:
	return ArmyBuilderWorkshop.sergeant_loadout_summary(self, item)

func _render_sergeant_loadout_controls(preferred_copy: int = -1) -> void:
	ArmyBuilderWorkshop.render_sergeant_loadout_controls(self, preferred_copy)

func _set_intercessor_grenade_launcher_from_controls(equipped: bool, model_index: int) -> void:
	ArmyBuilderEquipmentControls.set_intercessor_grenade_launcher_from_controls(self, equipped, model_index)
func _set_heavy_intercessor_bolter_from_controls(equipped: bool, model_index: int) -> void:
	ArmyBuilderEquipmentControls.set_heavy_intercessor_bolter_from_controls(self, equipped, model_index)
func _set_invader_atv_multi_melta_from_controls(equipped: bool, model_index: int) -> void:
	ArmyBuilderEquipmentControls.set_invader_atv_multi_melta_from_controls(self, equipped, model_index)
func _set_reiver_equipment_from_controls(equipped: bool, field: String) -> void:
	ArmyBuilderEquipmentControls.set_reiver_equipment_from_controls(self, equipped, field)
func _set_aggressor_boltstorm_from_controls(equipped: bool, model_index: int) -> void:
	ArmyBuilderEquipmentControls.set_aggressor_boltstorm_from_controls(self, equipped, model_index)
func _set_scout_gun_from_controls(_selected_option: int, model_index: int, picker: OptionButton) -> void:
	ArmyBuilderEquipmentControls.set_scout_gun_from_controls(self, _selected_option, model_index, picker)
func _set_scout_blade_from_controls(_selected_option: int, picker: OptionButton) -> void:
	ArmyBuilderEquipmentControls.set_scout_blade_from_controls(self, _selected_option, picker)
func _select_equipment_choice(picker: OptionButton, choice_id: String) -> void:
	ArmyBuilderEquipmentControls.select_equipment_choice(self, picker, choice_id)
func _set_baal_predator_picker(_selected_option: int, field: String, picker: OptionButton) -> void:
	ArmyBuilderEquipmentControls.set_baal_predator_picker(self, _selected_option, field, picker)
func _set_baal_predator_optional_weapon(equipped: bool, field: String) -> void:
	ArmyBuilderEquipmentControls.set_baal_predator_optional_weapon(self, equipped, field)
func _save_baal_predator_equipment(field: String, value: Variant, copy_index: int) -> void:
	ArmyBuilderEquipmentControls.save_baal_predator_equipment(self, field, value, copy_index)
func _render_predator_equipment(item: Dictionary, copy_index: int, identity: String) -> void:
	ArmyBuilderWorkshop.render_predator_equipment(self, item, copy_index, identity)

func _set_predator_equipment(equipped: bool, identity: String, field: String, copy_index: int) -> void:
	ArmyBuilderEquipmentControls.set_predator_equipment(self, equipped, identity, field, copy_index)
func _set_sergeant_loadout_from_controls() -> void:
	ArmyBuilderEquipmentControls.set_sergeant_loadout_from_controls(self)
func _set_outrider_plasma_pistol_from_controls(equipped: bool, model_index: int) -> void:
	ArmyBuilderEquipmentControls.set_outrider_plasma_pistol_from_controls(self, equipped, model_index)
func _set_eliminator_trooper_from_controls(_selected_option: int, model_index: int, picker: OptionButton) -> void:
	ArmyBuilderEquipmentControls.set_eliminator_trooper_from_controls(self, _selected_option, model_index, picker)
func _set_inceptor_weapon_from_controls(_selected_option: int, model_index: int, picker: OptionButton) -> void:
	ArmyBuilderEquipmentControls.set_inceptor_weapon_from_controls(self, _selected_option, model_index, picker)
func _enhancement_name(identity: String) -> String:
	return ArmyBuilderEquipmentControls.enhancement_name(self, identity)
func _refresh_enhancement_picker(item: Dictionary) -> void:
	ArmyBuilderEquipmentControls.refresh_enhancement_picker(self, item)
func _enhancement_selected(index: int) -> void:
	ArmyBuilderEquipmentControls.enhancement_selected(self, index)
func _apply_entry_size() -> void:
	ArmyBuilderEquipmentControls.apply_entry_size(self)
func _render_visual_slots() -> void:
	ArmyBuilderVisualGallery.render_visual_slots(self)
func _build_visual_gallery(entry_index: int, copy_index: int, model_index: int) -> void:
	ArmyBuilderVisualGallery.build_visual_gallery(self, entry_index, copy_index, model_index)
func _visual_gallery_option_ready(option: Dictionary) -> bool:
	return ArmyBuilderVisualGallery.visual_gallery_option_ready(self, option)
func _visual_gallery_ready_only_active() -> bool:
	return ArmyBuilderVisualGallery.visual_gallery_ready_only_active(self)
func _toggle_visual_gallery_ready_only(pressed: bool, entry_index: int, copy_index: int, model_index: int) -> void:
	ArmyBuilderVisualGallery.toggle_visual_gallery_ready_only(self, pressed, entry_index, copy_index, model_index)
func _visual_gallery_matches_search(option: Dictionary) -> bool:
	return ArmyBuilderVisualGallery.visual_gallery_matches_search(self, option)
func _visual_gallery_card(title: String, status: String, identity: String, entry_index: int, copy_index: int, model_index: int, status_reason: String = "", confidence: String = "", confidence_reason: String = "") -> Button:
	return ArmyBuilderVisualGallery.visual_gallery_card(self, title, status, identity, entry_index, copy_index, model_index, status_reason, confidence, confidence_reason)
func _set_visual_gallery_target(target: int) -> void:
	ArmyBuilderVisualGallery.set_visual_gallery_target(self, target)
func _visual_gallery_variant_ready(identity: String) -> bool:
	return ArmyBuilderVisualGallery.visual_gallery_variant_ready(self, identity)
func _apply_visual_gallery_choice(identity: String, entry_index: int, copy_index: int, model_index: int) -> void:
	ArmyBuilderVisualGallery.apply_visual_gallery_choice(self, identity, entry_index, copy_index, model_index)
func _update_visual_gallery_selection() -> void:
	ArmyBuilderVisualGallery.update_visual_gallery_selection(self)
func _model_visual_mode_summary(item: Dictionary, copy_index: int, model_index: int) -> String:
	return ArmyBuilderVisualGallery.model_visual_mode_summary(self, item, copy_index, model_index)
func _update_visual_gallery_apply_button() -> void:
	ArmyBuilderVisualGallery.update_visual_gallery_apply_button(self)
func _similar_visual_model_indices(item: Dictionary, copy_index: int, model_index: int) -> Array[int]:
	return ArmyBuilderVisualGallery.similar_visual_model_indices(self, item, copy_index, model_index)
func _visual_similarity_key(item: Dictionary, copy_index: int, model_index: int) -> String:
	return ArmyBuilderVisualGallery.visual_similarity_key(self, item, copy_index, model_index)
func _apply_visual_override_to_similar_models() -> void:
	ArmyBuilderVisualGallery.apply_visual_override_to_similar_models(self)
func _appearance_detail_label() -> Label:
	return ArmyBuilderWorkshop.appearance_detail_label(self)

func _appearance_rationale(variants: Array, identity: String, model_override: bool, item: Dictionary = {}, copy_index: int = 0, model_index: int = 0) -> String:
	return ArmyBuilderWorkshop.appearance_rationale(self, variants, identity, model_override, item, copy_index, model_index)

func _appearance_model_match_rationale(option: Dictionary, item: Dictionary, copy_index: int, model_index: int) -> String:
	return ArmyBuilderWorkshop.appearance_model_match_rationale(self, option, item, copy_index, model_index)

func _appearance_model_match_assessment(option: Dictionary, item: Dictionary, copy_index: int, model_index: int) -> Dictionary:
	return ArmyBuilderVisualGallery.appearance_model_match_assessment(self, option, item, copy_index, model_index)
func _equipment_match_assessment(option: Dictionary, definition: String, unit: Dictionary, subject: String, loadout: String) -> Dictionary:
	return ArmyBuilderVisualGallery.equipment_match_assessment(self, option, definition, unit, subject, loadout)
func _visual_match_assessment(confidence: String, rationale: String) -> Dictionary:
	return ArmyBuilderVisualGallery.visual_match_assessment(self, confidence, rationale)
func _appearance_confidence_label(confidence: String) -> String:
	return ArmyBuilderWorkshop.appearance_confidence_label(self, confidence)

func _set_visual_slot(slot: int, variant_id: String) -> void:
	ArmyBuilderVisualGallery.set_visual_slot(self, slot, variant_id)
func _set_model_visual_override(slot: int, variant_id: String) -> void:
	ArmyBuilderVisualGallery.set_model_visual_override(self, slot, variant_id)
func _download_unit_variants() -> void:
	ArmyBuilderVisualGallery.download_unit_variants(self)
func _appearance_index_for(item: Dictionary, copy_index: int) -> int:
	return ArmyBuilderWorkshop.appearance_index_for(self, item, copy_index)

func set_visual_status(message: String) -> void:
	if visual_notice != null:
		visual_notice.text = message
		visual_notice.visible = not message.strip_edges().is_empty()

func _select_profile(index: int) -> void:
	ArmyBuilderEquipmentControls.select_profile(self, index)
func _create_profile() -> void:
	ArmyBuilderEquipmentControls.create_profile(self)
func _load_list() -> void:
	ArmyBuilderEquipmentControls.load_list(self)
func _emit_formation_templates_requested() -> void:
	formation_templates_requested.emit(str(draft.get("faction", "")))

func _load_list_by_id(id: String) -> void:
	ArmyBuilderEquipmentControls.load_list_by_id(self, id)
	_refresh_detachment_choices()

## Clones a built-in classic formation into an editable draft (unsaved edits
## are guarded by _request_editor_action like every other editor switch).
func load_formation_template(formation_id: String) -> void:
	_request_editor_action(_apply_formation_template.bind(formation_id))

func _apply_formation_template(formation_id: String) -> void:
	if source != null and source.busy:
		library_notice.text = "Wait for the catalog before loading a formation template."
		library_notice.visible = true
		return
	var list: Dictionary = ClassicFormations.to_roster_list(formation_id, true)
	if not str(list.get("error", "")).is_empty():
		library_notice.text = str(list.get("error", ""))
		library_notice.visible = true
		return
	draft = list
	selected_saved_id = ""
	dirty = true
	selected_entry_index = -1
	editor.visible = true
	overview.visible = false
	if editor_tabs != null: editor_tabs.current_tab = 0
	_set_left_pane_mode(0 if draft.entries.is_empty() else 1)
	_render_draft()
	_refresh_detachment_choices()
	notice.text = "Formation cloned as an editable draft. Customize it, then save it to your profile."
func _save() -> bool:
	return ArmyBuilderEquipmentControls.save(self)
func _save_copy() -> void:
	ArmyBuilderEquipmentControls.save_copy(self)
func _ask_delete() -> void:
	ArmyBuilderEquipmentControls.ask_delete(self)
func _delete_list() -> void:
	ArmyBuilderEquipmentControls.delete_list(self)
func _category_selected(_index: int) -> void:
	ArmyBuilderEquipmentControls.category_selected(self, _index)
	_refresh_detachment_choices()
func _edition_selected(index: int) -> void:
	ArmyBuilderEquipmentControls.edition_selected(self, index)
func _faction_selected(index: int) -> void:
	ArmyBuilderEquipmentControls.faction_selected(self, index)
	_refresh_detachment_choices()


func _refresh_detachment_choices() -> void:
	if detachment_choices == null:
		return
	for child: Node in detachment_choices.get_children():
		child.queue_free()
	var faction := str(draft.get("faction", ""))
	var selected_ids: Array = draft.get("detachments", [])
	if faction.is_empty():
		detachment_dp_label.text = "Choose a faction to select detachments."
		detachment_conflict_label.text = ""
		return
	var records := DetachmentCatalog.all_for_faction(faction)
	for record: Dictionary in records:
		var det_id := str(record.get("id", ""))
		if det_id.is_empty():
			continue
		var tags := DetachmentCatalog.normalized_tags(record)
		var toggle := CheckBox.new()
		toggle.text = "%s · %d DP%s" % [str(record.get("name", det_id)), int(record.get("dp", 0)), (" · " + ", ".join(tags)) if not tags.is_empty() else ""]
		toggle.button_pressed = det_id in selected_ids
		toggle.toggled.connect(func(on: bool): _detachment_toggled(det_id, on))
		detachment_choices.add_child(toggle)
	_refresh_detachment_status()


func _detachment_toggled(det_id: String, on: bool) -> void:
	var selected_ids: Array = draft.get("detachments", [])
	if on:
		if det_id not in selected_ids:
			selected_ids.append(det_id)
	else:
		selected_ids.erase(det_id)
	draft["detachments"] = selected_ids
	_refresh_detachment_status()
	_changed()


func _refresh_detachment_status() -> void:
	if detachment_dp_label == null:
		return
	var faction := str(draft.get("faction", ""))
	var selected_ids: Array = draft.get("detachments", [])
	var records: Array = []
	for det_id_var: Variant in selected_ids:
		var record := DetachmentCatalog.detachment_for(faction, str(det_id_var))
		if not record.is_empty():
			records.append(record)
	var category := str(draft.get("category", "incursion"))
	var allowance := DetachmentCatalog.dp_allowance(category)
	detachment_dp_label.text = "Detachment DP: %d / %d" % [DetachmentCatalog.total_dp(records), allowance]
	var dp_err := DetachmentCatalog.dp_error(records, category) if not records.is_empty() else ""
	var excl_err := DetachmentCatalog.exclusivity_error(records)
	detachment_conflict_label.text = dp_err if not dp_err.is_empty() else excl_err
func _catalog_changed(message: String) -> void:
	ArmyBuilderEquipmentControls.catalog_changed(self, message)
func _fill_factions() -> void:
	ArmyBuilderEquipmentControls.fill_factions(self)
func _filter_units() -> void:
	ArmyBuilderEquipmentControls.filter_units(self)
func _draft_chapter_state() -> Dictionary:
	return ArmyBuilderEquipmentControls.draft_chapter_state(self)
func _refresh_chapter_status(chapter_state: Dictionary) -> void:
	ArmyBuilderEquipmentControls.refresh_chapter_status(self, chapter_state)
func _select_unit(index: int) -> void:
	ArmyBuilderEquipmentControls.select_unit(self, index)
func _refresh_construction_scope_hint() -> void:
	ArmyBuilderEquipmentControls.refresh_construction_scope_hint(self)
func _add() -> void:
	ArmyBuilderEquipmentControls.add(self)
func _remove() -> void:
	ArmyBuilderEquipmentControls.remove(self)
func _new_empty() -> void:
	ArmyBuilderEquipmentControls.new_empty(self)
	_refresh_detachment_choices()
func _new_standard() -> void:
	ArmyBuilderEquipmentControls.new_standard(self)
func _new_training() -> void:
	ArmyBuilderEquipmentControls.new_training(self)
func _check_training() -> void:
	ArmyBuilderEquipmentControls.check_training(self)
func _reprice() -> void:
	ArmyBuilderEquipmentControls.reprice(self)
func _new_reference() -> void:
	ArmyBuilderEquipmentControls.new_reference(self)
func _set_registered_equipment(_index: int, definition: String, field: String, copy_index: int, picker: OptionButton, model_index: int = 0) -> void:
	ArmyBuilderEquipmentControls.set_registered_equipment(self, _index, definition, field, copy_index, picker, model_index)
func _set_registered_unit_equipment(equipped: bool, definition: String, field: String, copy_index: int) -> void:
	ArmyBuilderEquipmentControls.set_registered_unit_equipment(self, equipped, definition, field, copy_index)
