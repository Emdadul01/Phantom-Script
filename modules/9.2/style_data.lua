--PHANTOM_MODULE style_data 9.2
PhSkin.Order = { "Classic", "Folio", "Ember" }
PhSkin.Registry = {
    Classic = { File = "Phantom_UI_1.lua", Next = "Folio" },
    Folio   = { File = "Phantom_UI_2.lua", Next = "Ember" },
    Ember   = { File = "Phantom_UI_3.lua", Next = "Classic" },
}
PhSkin.Required = {
    "MakeTheme", "Mount", "createLayout", "createSectionHeader", "createToggleSwitch",
    "createSlider", "createButton", "createTextBox", "createConfirmation", "SendNotification",
}
